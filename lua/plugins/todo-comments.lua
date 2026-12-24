-- todo-comments: plugins and configs
return {
  "folke/todo-comments.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  event = { "BufReadPre", "BufNewFile" },
  keys = {
    { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find TODOs" },
  },
  opts = {
    -- Custom keywords (merged with the defaults: TODO, FIX, WARN, NOTE, etc.)
    keywords = {
      NOTE = { color = "#A78BFA", alt = {} }, -- lavender; INFO is its own category below
      INFO = { icon = " ", color = "hint" }, -- the theme's teal
      INTERESTING = { icon = " ", color = "#FFE600" }, -- bright yellow
      FfT = { icon = " ", color = "#22C55E", alt = { "FFT" } }, -- food for thought (green)
      -- Typed as "S' TESTS:"; the plugin can't use a name with a space or apostrophe directly
      STESTS = { icon = " ", color = "#FF7070", alt = { "S' TESTS" } }, -- soft red
    },
  },
}
