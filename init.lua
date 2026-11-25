--[[
Neovim 配置
1. 本配置使用 Neovim 0.12 内置 API（vim.pack）进行插件管理。
2. 实现了基本的编辑功能、LSP 支持、终端管理等功能。
3. 实现了类似lazyvim 的评估插件加载时间的功能。
--]]

require("stats")
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("plugins.snacks")
require("plugins.treesitter")
require("plugins.theme")
require("plugins.ui")
require("plugins.blink")
require("plugins.lsp")
require("plugins.editor")
require("plugins.snippet")
require("plugins.markdown")
-- require("plugins.avante")
require("plugins.ai")
require("plugins.sidekick")
require("plugins.git")
require("plugins.smart-splits")
require("plugins.which-key")
require("plugins.statusline")
require("misc")
