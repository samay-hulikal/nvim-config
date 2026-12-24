-- Rhino 8 integration: Pyright paths, running scripts, and per-project config
local M = {}

local runtime = vim.fn.expand("~/.rhinocode/py39-rh8")

-- Rhino's Python library folders, using the newest installed version of the stubs
function M.extra_paths()
  local newest, newest_version
  for _, dir in ipairs(vim.fn.glob(runtime .. "/site-stubs/rhino3d-*", false, true)) do
    local version = vim.version.parse(dir:match("rhino3d%-(%d+%.%d+%.%d+)") or "")
    if version and (not newest_version or vim.version.gt(version, newest_version)) then
      newest, newest_version = dir, version
    end
  end

  local paths = {}
  for _, dir in ipairs({
    newest or "",
    runtime .. "/site-rhinopython",
    runtime .. "/site-rhinoghpython",
    runtime .. "/site-interop",
  }) do
    if vim.fn.isdirectory(dir) == 1 then
      table.insert(paths, dir)
    end
  end
  return paths
end

local function notify(msg, level)
  vim.notify(msg, level, { title = "Rhino" })
end

local timeout_ms = 10 * 60 * 1000 -- how long to wait for a script to finish
local max_output_lines = 15 -- longer output is cut in Neovim; Rhino always shows all of it

local function shorten(output)
  local lines = vim.split(vim.trim(output), "\n")
  if #lines <= max_output_lines then
    return table.concat(lines, "\n")
  end
  local last = vim.list_slice(lines, #lines - max_output_lines + 1)
  return ("... %d earlier lines are in Rhino\n"):format(#lines - max_output_lines) .. table.concat(last, "\n")
end

-- Show what the script printed, and put any traceback in the quickfix list (:copen)
local function show_result(result)
  local output = shorten(result.output or "")
  local failed = type(result.error) == "string"
  local ours = vim.fn.getqflist({ title = 0 }).title == "Rhino"

  if not failed then
    if ours then
      vim.fn.setqflist({}, "r", { title = "Rhino", items = {} })
    end
    return notify(output ~= "" and output or "Rhino: finished", vim.log.levels.INFO)
  end

  -- The deepest line in your own code is the one worth pointing at
  local items, culprit = {}, nil
  for _, frame in ipairs(result.frames) do
    if vim.fn.filereadable(frame.file) == 1 then
      table.insert(items, { filename = frame.file, lnum = frame.line, text = "in " .. frame.name })
      if frame.user then
        culprit = #items
      end
    end
  end

  local message = result.error
  if culprit then
    local item = items[culprit]
    item.text, item.type = result.error, "E"
    message = ("%s line %d: %s"):format(vim.fn.fnamemodify(item.filename, ":t"), item.lnum, result.error)
  end
  vim.fn.setqflist({}, ours and "r" or " ", { title = "Rhino", items = items, idx = culprit })
  notify((output ~= "" and output .. "\n" or "") .. message, vim.log.levels.ERROR)
end

-- Rhino runs the script after rhinocode has returned, so wait for the wrapper's result file
local function wait_for_result(path, name)
  local timer, started = assert(vim.uv.new_timer()), vim.uv.now()
  timer:start(0, 100, vim.schedule_wrap(function()
    if timer:is_closing() then
      return
    end
    if vim.uv.fs_stat(path) then
      timer:close()
      local ok, result = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
      vim.fn.delete(path)
      if ok then
        show_result(result)
      else
        notify("Could not read the result from Rhino", vim.log.levels.ERROR)
      end
    elseif vim.uv.now() - started > timeout_ms then
      timer:close()
      notify("Stopped waiting for " .. name .. "; check Rhino", vim.log.levels.WARN)
    end
  end))
end

-- Build the temporary wrapper script. Returns nil for Python 2 scripts, which it doesn't support.
local function write_wrapper(file, result_path)
  local lines = {}
  -- Rhino reads settings such as "# r: numpy" from the script it is given, so copy them across
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    if line:find("^#!%s*python%s*2") then
      return nil
    end
    local key = line:match("^#%s*(%a+)%s*:")
    if line:find("^#!") or vim.tbl_contains({ "r", "requirements", "venv", "env", "flag", "async" }, key) then
      table.insert(lines, line)
    end
  end

  local job = vim.base64.encode(vim.json.encode({ target = file, result = result_path }))
  for _, line in ipairs(vim.fn.readfile(vim.fn.stdpath("config") .. "/rhino/wrapper.py")) do
    table.insert(lines, (line:gsub("@JOB@", job)))
  end
  local wrapper = vim.fn.tempname() .. ".py"
  vim.fn.writefile(lines, wrapper)
  return wrapper
end

-- Save the current file and run it in the open Rhino, then report its output and errors
function M.run()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return notify("Save this file with a name first", vim.log.levels.WARN)
  end
  if vim.fn.executable("rhinocode") == 0 then
    return notify("rhinocode was not found on your PATH", vim.log.levels.ERROR)
  end
  file = vim.fn.fnamemodify(file, ":p")
  vim.cmd("write")

  local result_path = vim.fn.tempname() .. ".json"
  local wrapper = write_wrapper(file, result_path)

  -- rhinocode refuses paths containing spaces, so send a file:// address (spaces become %20)
  local address = vim.uri_from_fname(wrapper or file)
  vim.system({ "rhinocode", "script", address }, { text = true }, vim.schedule_wrap(function(result)
    local output = vim.trim((result.stdout or "") .. "\n" .. (result.stderr or ""))

    -- When rhinocode can't run the script (e.g. Rhino is closed) it prints its usage text and still exits with 0
    if output:find("^Usage:%s+rhinocode") then
      vim.system({ "rhinocode", "list", "--json" }, { text = true }, vim.schedule_wrap(function(list)
        if vim.trim(list.stdout or "") == "[]" then
          notify("Rhino isn't open", vim.log.levels.WARN)
        else
          notify("rhinocode could not run " .. file, vim.log.levels.ERROR)
        end
      end))
    elseif result.code ~= 0 then
      notify(output ~= "" and output or ("rhinocode failed with exit code " .. result.code), vim.log.levels.ERROR)
    elseif wrapper then
      wait_for_result(result_path, vim.fn.fnamemodify(file, ":t"))
    else
      notify("Sent to Rhino (Python 2: prints and errors show in Rhino)", vim.log.levels.INFO)
    end
  end))
end

-- Create a pyrightconfig.json next to the current file (never overwrites an existing one).
-- Leave extraPaths out of it: it would override the paths Neovim gives Pyright.
function M.create_config()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return notify("Save this file with a name first", vim.log.levels.WARN)
  end
  local path = vim.fn.fnamemodify(file, ":p:h") .. "/pyrightconfig.json"
  if vim.uv.fs_stat(path) then
    return notify("Already exists: " .. vim.fn.fnamemodify(path, ":~"), vim.log.levels.WARN)
  end

  local fh, err = io.open(path, "w")
  if not fh then
    return notify("Could not create the file: " .. err, vim.log.levels.ERROR)
  end
  fh:write('{\n  "pythonVersion": "3.9",\n  "reportMissingModuleSource": false\n}\n')
  fh:close()
  notify("Created " .. vim.fn.fnamemodify(path, ":~") .. " (reopen Neovim to use it)", vim.log.levels.INFO)
end

return M
