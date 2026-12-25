-- Copies templates/style (colors and plot style for Python and LaTeX) into a project
local M = {}

-- Create ./style in the folder nvim was opened in. Never touches an existing one.
function M.create()
  local source = vim.fn.stdpath("config") .. "/templates/style"
  local target = vim.fn.getcwd() .. "/style"
  if vim.uv.fs_lstat(target) then
    return vim.notify("Already exists: " .. vim.fn.fnamemodify(target, ":~"), vim.log.levels.WARN)
  end

  local ok, err = vim.uv.fs_mkdir(target, 493) -- 0755
  if not ok then
    return vim.notify("Could not create style: " .. err, vim.log.levels.ERROR)
  end
  for name, kind in vim.fs.dir(source) do
    if kind == "file" then
      ok, err = vim.uv.fs_copyfile(source .. "/" .. name, target .. "/" .. name)
      if not ok then
        return vim.notify("Could not copy " .. name .. ": " .. err, vim.log.levels.ERROR)
      end
    end
  end
  vim.notify("Created " .. vim.fn.fnamemodify(target, ":~"), vim.log.levels.INFO)
end

return M
