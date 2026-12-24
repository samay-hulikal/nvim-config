-- Rhino 8 keymaps for Python files (see lua/config/rhino.lua)
local rhino = require("config.rhino")

vim.keymap.set("n", "<leader>rr", rhino.run, { buffer = true, desc = "Run in Rhino" })
vim.keymap.set("n", "<leader>rc", rhino.create_config, { buffer = true, desc = "Create Rhino pyrightconfig.json" })
