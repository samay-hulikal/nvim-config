-- flash.nvim: jump anywhere on screen with labels
-- Built-in s/S are left untouched; flash lives on <leader>s / <leader>S.
-- f/F/t/T are enhanced by flash (highlight matches, repeat with f).
--   To revert them to stock Vim: opts = { modes = { char = { enabled = false } } }
return {
  "folke/flash.nvim",
  event = "VeryLazy",
  opts = {},
  keys = {
    -- Type a few chars, then the label at the match you want
    { "<leader>s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash jump" },
    -- Select treesitter nodes (argument, block, function...) by label
    { "<leader>S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
    -- Operator on a distant spot without moving the cursor: e.g. yr<label>iw
    { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
    -- Search, then pick the treesitter node around a match
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Flash treesitter search" },
    -- While typing a / or ? search, toggle flash labels
    { "<c-s>", mode = "c", function() require("flash").toggle() end, desc = "Toggle flash search" },
  },
}
