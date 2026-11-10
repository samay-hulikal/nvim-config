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
      INTERESTING = { icon = " ", color = "#FFE600" }, -- bright yellow
      FfT = { icon = " ", color = "#22C55E", alt = { "FFT" } }, -- food for thought (green)
    },
  },
}
