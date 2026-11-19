-- UI
vim.pack.add({
    { src = "https://github.com/olimorris/onedarkpro.nvim" },
    { src = "https://github.com/craftzdog/solarized-osaka.nvim" },
    { src = "https://github.com/ellisonleao/gruvbox.nvim" },
    { src = "https://github.com/nvim-mini/mini.files" }, -- 文件浏览器
    { src = "https://github.com/nvim-mini/mini.icons" },
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
    { src = "https://github.com/MunifTanjim/nui.nvim" },
    { src = "https://github.com/folke/noice.nvim" },
    -- { src = 'https://github.com/akinsho/git-conflict.nvim',     tag = "*" },
})

----------------------
-- 颜色主题 --
----------------------
-- Default options:
require("gruvbox").setup({
    terminal_colors = true, -- add neovim terminal colors
    undercurl = true,
    underline = true,
    bold = true,
    italic = {
        strings = true,
        emphasis = true,
        comments = true,
        operators = false,
        folds = true,
    },
    strikethrough = true,
    invert_selection = false,
    invert_signs = false,
    invert_tabline = false,
    inverse = true, -- invert background for search, diffs, statuslines and errors
    contrast = "", -- can be "hard", "soft" or empty string
    palette_overrides = {},
    overrides = {
        Pmenu = { link = "Normal" },
        -- 虚化诊断前景色：inline 诊断文字(tiny-inline-diagnostic)和诊断浮窗标签
        -- 都用鲜亮的 DiagnosticXxx（link 到 GruvboxRed/Yellow/Blue/Aqua），跟正文
        -- (#ebdbb2) 亮色太近难区分。这里换成 gruvbox 暗色板 (neutral)。
        -- sign 图标 / 下划线走 GruvboxRedSign / GruvboxRedUnderline，不受影响。
        DiagnosticError = { fg = "#cc241d", italic = true },
        DiagnosticWarn = { fg = "#d79921", italic = true },
        DiagnosticInfo = { fg = "#458588" },
        DiagnosticHint = { fg = "#689d6a" },
    },
    dim_inactive = false,
    transparent_mode = true,
})
vim.cmd("colorscheme gruvbox")

-- require('solarized-osaka').setup({
--     priority = 1000,
--     options = {
--         transparent = true,
--     }
-- })
-- vim.cmd("colorscheme solarized-osaka")
--
-- require("onedarkpro").setup({
--     options = {
--         transparency = true,
--         highlight_inactive_windows = true,
--     },
--     highlights = {
--         Comment = { italic = true, extend = true },
--         Directory = { bold = true },
--         ErrorMsg = { italic = true, bold = true },
--     },
-- })
-- vim.cmd("colorscheme onedark")
--

local function noice_setup()
    require("noice").setup({
        lsp = {
            -- override markdown rendering so that **cmp** and other plugins use **Treesitter**
            override = {
                ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                ["vim.lsp.util.stylize_markdown"] = true,
                -- ["cmp.entry.get_documentation"] = true, -- requires hrsh7th/nvim-cmp
            },
        },
        -- you can enable a preset for easier configuration
        presets = {
            bottom_search = true, -- use a classic bottom cmdline for search
            command_palette = true, -- position the cmdline and popupmenu together
            long_message_to_split = true, -- long messages will be sent to a split
            inc_rename = false, -- enables an input dialog for inc-rename.nvim
            lsp_doc_border = true, -- add a border to hover docs and signature help
        },
        -- Position the command popup at the center of the screen
        -- See https://github.com/folke/noice.nvim/blob/0cbe3f88d038320bdbda3c4c5c95f43a13c3aa12/lua/noice/types/nui.lua#L6
        -- See https://github.com/folke/noice.nvim/wiki/Configuration-Recipes
        ---@type NoiceConfigViews
        views = {
            cmdline_popup = {
                backend = "popup",
                -- relative = "editor",
                -- zindex = 200,
                position = {
                    row = "45%", -- 40% from top of the screen. This will position it almost at the center.
                    col = "50%",
                },
                size = {
                    width = "auto",
                    height = "auto",
                },
            },
        },
        cmdline = {
            view = "cmdline_popup", -- cmdline_popup, cmdline
            -- view = "cmdline", -- cmdline_popup, cmdline
        },
    })
end

vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        local minifiles = require("mini.files")
        minifiles.setup({
            use_as_default_explorer = true,
            windows = {
                preview = true, -- 打开预览窗口
            },
        })
        vim.keymap.set("n", "<leader>ee", function()
            minifiles.open()
        end, { desc = "MiniFiles open" })
        vim.keymap.set("n", "<leader>ef", function()
            -- close 内部会检查是否有打开的explorer, 有则关闭
            minifiles.close()
            minifiles.open(vim.api.nvim_buf_get_name(0), false)
            minifiles.reveal_cwd()
        end, { desc = "Toggle into currently opened file" })
        noice_setup()
    end,
})

-- 彩虹缩进线与括号
vim.pack.add({
    { src = "https://github.com/HiPhish/rainbow-delimiters.nvim" },
    { src = "https://github.com/lukas-reineke/indent-blankline.nvim" },
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    once = true,
    callback = function()
        local highlight = {
            "RainbowRed",
            "RainbowYellow",
            "RainbowBlue",
            "RainbowOrange",
            "RainbowGreen",
            "RainbowViolet",
            "RainbowCyan",
        }
        local hooks = require("ibl.hooks")
        -- create the highlight groups in the highlight setup hook, so they are reset
        -- every time the colorscheme changes
        hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
            -- vim.api.nvim_set_hl(0, "RainbowRed", { link = "RainbowDelimiterRed" })
            -- vim.api.nvim_set_hl(0, "RainbowYellow", { link = "RainbowDelimiterYellow" })
            -- vim.api.nvim_set_hl(0, "RainbowBlue", { link = "RainbowDelimiterBlue" })
            -- vim.api.nvim_set_hl(0, "RainbowOrange", { link = "RainbowDelimiterOrange" })
            -- vim.api.nvim_set_hl(0, "RainbowGreen", { link = "RainbowDelimiterGreen" })
            -- vim.api.nvim_set_hl(0, "RainbowViolet", { link = "RainbowDelimiterViolet" })
            -- vim.api.nvim_set_hl(0, "RainbowCyan", { link = "RainbowDelimiterCyan" })

            vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#E06C75" })
            vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#E5C07B" })
            vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#61AFEF" })
            vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#D19A66" })
            vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#98C379" })
            vim.api.nvim_set_hl(0, "RainbowViolet", { fg = "#C678DD" })
            vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#56B6C2" })
        end)
        require("rainbow-delimiters.setup").setup({
            strategy = {
                [""] = "rainbow-delimiters.strategy.global",
                vim = "rainbow-delimiters.strategy.local",
            },
            query = {
                [""] = "rainbow-delimiters",
                lua = "rainbow-blocks",
            },
            priority = {
                [""] = 110,
                lua = 210,
            },
            highlight = highlight,
        })

        -- local indent_highlight = {
        --     "CursorColumn",
        --     "Whitespace",
        -- }
        require("ibl").setup({
            indent = {
                -- highlight = highlight,
                -- char = "|"
                char = "┊",
            },
            whitespace = {
                -- highlight = indent_highlight,
                remove_blankline_trail = false,
            },
            scope = {
                -- char = "┊",
                -- char = "|",
                enabled = false,
                highlight = highlight,
                show_start = true,
                show_end = true,
            },
        })

        hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
    end,
})

-- fold
vim.pack.add({
    { src = "https://github.com/kevinhwang91/promise-async" },
    { src = "https://github.com/kevinhwang91/nvim-ufo" },
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    once = true,
    callback = function()
        vim.defer_fn(function()
            vim.opt.foldcolumn = "1" -- '0' is not bad
            vim.opt.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
            vim.opt.foldlevelstart = 99
            vim.opt.foldenable = true

            local ftMap = {
                vim = "indent",
                python = { "indent" },
                git = "",
            }

            local handler = function(virtText, lnum, endLnum, width, truncate)
                local newVirtText = {}
                local suffix = (" 󰁂 %d "):format(endLnum - lnum)
                local sufWidth = vim.fn.strdisplaywidth(suffix)
                local targetWidth = width - sufWidth
                local curWidth = 0
                for _, chunk in ipairs(virtText) do
                    local chunkText = chunk[1]
                    local chunkWidth = vim.fn.strdisplaywidth(chunkText)
                    if targetWidth > curWidth + chunkWidth then
                        table.insert(newVirtText, chunk)
                    else
                        chunkText = truncate(chunkText, targetWidth - curWidth)
                        local hlGroup = chunk[2]
                        table.insert(newVirtText, { chunkText, hlGroup })
                        chunkWidth = vim.fn.strdisplaywidth(chunkText)
                        -- str width returned from truncate() may less than 2nd argument, need padding
                        if curWidth + chunkWidth < targetWidth then
                            suffix = suffix .. (" "):rep(targetWidth - curWidth - chunkWidth)
                        end
                        break
                    end
                    curWidth = curWidth + chunkWidth
                end
                table.insert(newVirtText, { suffix, "MoreMsg" })
                return newVirtText
            end

            -- global handler
            -- `handler` is the 2nd parameter of `setFoldVirtTextHandler`,
            -- check out `./lua/ufo.lua` and search `setFoldVirtTextHandler` for detail.
            -- buffer scope handler
            -- will override global handler if it is existed
            -- local bufnr = vim.api.nvim_get_current_buf()
            -- ufo.setFoldVirtTextHandler(bufnr, handler)

            local ufo = require("ufo")
            ufo.setup({
                open_fold_hl_timeout = 150,
                close_fold_kinds_for_ft = {
                    default = { "imports", "comment" },
                    -- json = { 'array' },
                    c = { "comment", "region" },
                },
                close_fold_current_line_for_ft = {
                    default = true,
                    c = false,
                },
                preview = {
                    win_config = {
                        border = { "", "─", "", "", "", "─", "", "" },
                        winhighlight = "Normal:Folded",
                        winblend = 0,
                    },
                    mappings = {
                        scrollU = "<C-u>",
                        scrollD = "<C-d>",
                        jumpTop = "[",
                        jumpBot = "]",
                    },
                },
                ---@diagnostic disable-next-line: unused-local
                provider_selector = function(bufnr, filetype, buftype)
                    -- if you prefer treesitter provider rather than lsp,
                    return ftMap[filetype] or { "treesitter", "indent" }
                    -- return ftMap[filetype]

                    -- refer to ./doc/example.lua for detail
                end,
                fold_virt_text_handler = handler,
            })
            vim.keymap.set("n", "zR", ufo.openAllFolds, { desc = "Open all folds" })
            vim.keymap.set("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" })
            vim.keymap.set("n", "zr", ufo.openFoldsExceptKinds, { desc = "Open folds except kinds" })
            vim.keymap.set("n", "zm", ufo.closeFoldsWith, { desc = "Close folds" })
            vim.keymap.set("n", "zk", function()
                ufo.peekFoldedLinesUnderCursor()
            end, { desc = "Peek fold" })
        end, 1000)
    end,
})

vim.pack.add({
    { src = "https://github.com/catgoose/nvim-colorizer.lua" },
})

vim.api.nvim_create_autocmd("BufFilePost", {
    once = true,
    callback = function()
        vim.defer_fn(function()
            require("colorizer").setup({
                filetypes = { "*" }, -- Filetype options.  Accepts table like `user_default_options`
                buftypes = {}, -- Buftype options.  Accepts table like `user_default_options`
                -- Boolean | List of usercommands to enable.  See User commands section.
                user_commands = true, -- Enable all or some usercommands
                lazy_load = false, -- Lazily schedule buffer highlighting setup function
                user_default_options = {
                    names = true, -- "Name" codes like Blue or red.  Added from `vim.api.nvim_get_color_map()`
                    names_opts = { -- options for mutating/filtering names.
                        lowercase = true, -- name:lower(), highlight `blue` and `red`
                        camelcase = true, -- name, highlight `Blue` and `Red`
                        uppercase = false, -- name:upper(), highlight `BLUE` and `RED`
                        strip_digits = false, -- ignore names with digits,
                        -- highlight `blue` and `red`, but not `blue3` and `red4`
                    },
                    -- Expects a table of color name to #RRGGBB value pairs.  # is optional
                    -- Example: { cool = "#107dac", ["notcool"] = "ee9240" }
                    -- Set to false to disable, for example when setting filetype options
                    names_custom = false, -- Custom names to be highlighted: table|function|false
                    RGB = true, -- #RGB hex codes
                    RGBA = true, -- #RGBA hex codes
                    RRGGBB = true, -- #RRGGBB hex codes
                    RRGGBBAA = false, -- #RRGGBBAA hex codes
                    AARRGGBB = true, -- 0xAARRGGBB hex codes 0xffff0000
                    rgb_fn = false, -- CSS rgb() and rgba() functions
                    hsl_fn = false, -- CSS hsl() and hsla() functions
                    oklch_fn = false, -- CSS oklch() function
                    css = false, -- Enable all CSS *features*:
                    -- names, RGB, RGBA, RRGGBB, RRGGBBAA, AARRGGBB, rgb_fn, hsl_fn, oklch_fn
                    css_fn = false, -- Enable all CSS *functions*: rgb_fn, hsl_fn, oklch_fn
                    -- Tailwind colors.  boolean|'normal'|'lsp'|'both'.  True sets to 'normal'
                    tailwind = false, -- Enable tailwind colors
                    tailwind_opts = { -- Options for highlighting tailwind names
                        update_names = false, -- When using tailwind = 'both', update tailwind names from LSP results.  See tailwind section
                    },
                    -- parsers can contain values used in `user_default_options`
                    sass = { enable = false, parsers = { "css" } }, -- Enable sass colors
                    xterm = false, -- Enable xterm 256-color codes (#xNN, \e[38;5;NNNm)
                    -- Highlighting mode.  'background'|'foreground'|'virtualtext'
                    mode = "background", -- Set the display mode
                    -- Virtualtext character to use
                    virtualtext = "■",
                    -- Display virtualtext inline with color.  boolean|'before'|'after'.  True sets to 'after'
                    virtualtext_inline = false,
                    -- Virtualtext highlight mode: 'background'|'foreground'
                    virtualtext_mode = "foreground",
                    -- update color values even if buffer is not focused
                    -- example use: cmp_menu, cmp_docs
                    always_update = false,
                    -- hooks to invert control of colorizer
                    hooks = {
                        -- called before line parsing.  Accepts boolean or function that returns boolean
                        -- see hooks section below
                        disable_line_highlight = false,
                    },
                },
            })
        end, 100)
    end,
})

vim.pack.add({
    { src = "https://github.com/rmagatti/auto-session" },
})

vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
-- sidekick CLI sessions live in a tmux/zellij session and are shown in a
-- Neovim terminal (`zellij attach` / `tmux attach`). Those terminals can't
-- be restored by `:mksession`, so we close them on save and re-attach the
-- underlying mux session after restore.
local sidekick_restore = {}
-- 最近一次看到的 CLI 窗口布局(宽度/是否在最右列),按 session id 缓存。
-- 用户经常先 `q` 关掉 CLI 窗口再退出 nvim,此时 pre_save 拿不到窗口
-- (s.win == nil),只能靠这里缓存的历史值来还原上次的宽度和位置。
local sidekick_layout = {}
-- 最近一次含 CLI 窗口的完整布局(所有窗口从左到右的宽度+是否 CLI)。
-- 多窗口场景下 open_win(split="right") 会把整行等分重排、冲掉文件窗口宽度,
-- 恢复后按这个布局重放所有窗口宽度即可还原文件窗口的原始比例。
local sidekick_full_layout = nil
-- 实际写进 session 文件的完整布局(保存时捕获)。
local sidekick_saved_layout = nil

-- 按屏幕列从左到右排序当前 tabpage 的窗口 id。
local function sorted_wins()
    local ws = {}
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local pos = vim.fn.win_screenpos(w)
        if pos[2] > 0 then
            ws[#ws + 1] = { w = w, col = pos[2] }
        end
    end
    table.sort(ws, function(a, b)
        return a.col < b.col
    end)
    local ids = {}
    for _, e in ipairs(ws) do
        ids[#ids + 1] = e.w
    end
    return ids
end

-- 捕获整个 tabpage 从左到右所有窗口的宽度,并标记是否为 CLI 窗口。
local function capture_full_layout()
    local layout = {}
    for _, w in ipairs(sorted_wins()) do
        layout[#layout + 1] = {
            width = vim.api.nvim_win_get_width(w),
            cli = vim.w[w].sidekick_cli ~= nil,
        }
    end
    return layout
end

-- 布局是否「干净」:至少有一个 CLI 窗口,且所有 CLI 窗口都在最右(中间不夹文件窗口)。
-- 用来过滤掉瞬时/残留窗口造成的脏布局,避免写进 session。
local function layout_is_clean(layout)
    local seen_cli = false
    for _, e in ipairs(layout) do
        if e.cli then
            seen_cli = true
        elseif seen_cli then
            return false
        end
    end
    return seen_cli
end

-- 用保存的完整布局重放所有窗口宽度。返回是否成功(窗口数量需匹配)。
local function replay_full_layout()
    if not sidekick_saved_layout or #sidekick_saved_layout == 0 then
        return false
    end
    local wins = sorted_wins()
    if #wins ~= #sidekick_saved_layout then
        return false
    end
    -- 校验窗口身份(CLI/文件)与保存布局一致,避免把宽度套到错误的窗口上。
    for i, w in ipairs(wins) do
        if (vim.w[w].sidekick_cli ~= nil) ~= sidekick_saved_layout[i].cli then
            return false
        end
    end
    -- 先全部解锁,再从右往左锁宽(最左窗口吃掉剩余),保证总宽守恒、精确还原。
    for _, w in ipairs(wins) do
        vim.wo[w].winfixwidth = false
    end
    for i = #wins, 2, -1 do
        vim.wo[wins[i]].winfixwidth = true
        pcall(vim.api.nvim_win_set_width, wins[i], sidekick_saved_layout[i].width)
    end
    -- 最终只让 CLI 窗口保持 winfixwidth,文件窗口保持可伸缩。
    for _, w in ipairs(wins) do
        vim.wo[w].winfixwidth = (vim.w[w].sidekick_cli ~= nil)
    end
    return true
end

local function cache_sidekick_layout()
    -- 只有 CLI 窗口在场时才刷新完整布局,这样 q 掉 CLI 后缓存仍保留最后一次含 CLI 的布局。
    local has_cli = false
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.w[w].sidekick_cli then
            has_cli = true
            break
        end
    end
    if has_cli then
        local layout = capture_full_layout()
        if layout_is_clean(layout) then
            sidekick_full_layout = layout
        end
    end
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local sid = vim.w[w].sidekick_session_id
        if sid and vim.w[w].sidekick_cli and vim.api.nvim_win_is_valid(w) then
            local pos = vim.fn.win_screenpos(w)
            -- 不在当前 tab 的窗口 screenpos 为 0,跳过
            if pos[2] > 0 then
                local width = vim.api.nvim_win_get_width(w)
                sidekick_layout[sid] = {
                    width = width,
                    rightmost = (pos[2] + width - 1) >= vim.o.columns - 1,
                }
            end
        end
    end
end

-- sidekick 在 nvim_open_win 返回后才写 w:sidekick_session_id,所以
-- WinNew 回调里先 vim.schedule 一次,等 w: 变量就绪后再记录。
-- BufWinLeave:CLI 窗口被关闭(q 隐藏)前一刻 CLI 窗口还在,能抓到隐藏前的
-- 完整布局;只在该 buffer 是 sidekick 终端时处理,避免普通切换无谓刷新。
vim.api.nvim_create_autocmd({ "WinNew", "WinEnter", "WinLeave", "WinResized", "TabEnter", "BufWinLeave" }, {
    group = vim.api.nvim_create_augroup("sidekick_layout_cache", { clear = true }),
    callback = function(args)
        if args.event == "BufWinLeave" and vim.bo[args.buf].filetype ~= "sidekick_terminal" then
            return
        end
        cache_sidekick_layout()
        vim.schedule(cache_sidekick_layout)
    end,
})

require("auto-session").setup({
    -- The following are already the default values, no need to provide them if these are already the settings you want.
    session_lens = {
        picker = "snacks", -- "telescope"|"snacks"|"fzf"|"select"|nil Pickers are detected automatically but you can also manually choose one. Falls back to vim.ui.select
        mappings = {
            -- Mode can be a string or a table, e.g. {"i", "n"} for both insert and normal mode
            delete_session = { "i", "<C-d>" },
            alternate_session = { "i", "<C-s>" },
            copy_session = { "i", "<C-y>" },
        },

        picker_opts = {
            -- For Snacks, you can set layout options here, see:
            -- https://github.com/folke/snacks.nvim/blob/main/docs/picker.md#%EF%B8%8F-layouts
            --
            preset = "dropdown",
            preview = false,
            layout = {
                width = 0.4,
                height = 0.4,
            },
        },

        -- Telescope only: If load_on_setup is false, make sure you use `:AutoSession search` to open the picker as it will initialize everything first
        load_on_setup = true,
    },
    auto_restore_last_session = true,
    suppressed_dirs = { "~/", "~/Dev", "~/Documents", "~/Desktop", "~/Projects", "~/Downloads", "/" },

    -- Record the attached sidekick CLI sessions, then close their
    -- terminal buffers so `:mksession` doesn't save them as dead terminals.
    pre_save_cmds = {
        function()
            sidekick_restore = {}
            sidekick_saved_layout = nil
            local ok, Session = pcall(require, "sidekick.cli.session")
            if ok then
                local entries = {}
                for _, s in pairs(Session.attached()) do
                    -- 优先用当前真实窗口;窗口已隐藏时退回缓存里的最后布局。
                    local win = s.win
                    local width, rightmost, col = nil, false, nil
                    if win and vim.api.nvim_win_is_valid(win) then
                        width = vim.api.nvim_win_get_width(win)
                        local pos = vim.fn.win_screenpos(win)
                        if pos[2] > 0 then
                            col = pos[2]
                            rightmost = (pos[2] + width - 1) >= vim.o.columns - 1
                        end
                        sidekick_layout[s.id] = { width = width, rightmost = rightmost }
                    else
                        local cached = sidekick_layout[s.id]
                        if cached then
                            width, rightmost = cached.width, cached.rightmost
                        end
                    end
                    entries[#entries + 1] = {
                        col = col,
                        info = {
                            tool = s.tool.name,
                            cwd = s.cwd,
                            backend = s.mux_backend,
                            width = width,
                            rightmost = rightmost,
                        },
                    }
                end
                -- 按屏幕列排序,让 attach 顺序与 layout 的左到右顺序一致
                -- (Session.attached() 用 pairs 遍历,顺序不确定)。
                table.sort(entries, function(a, b)
                    if a.col and b.col then
                        return a.col < b.col
                    end
                    if a.col then
                        return true
                    end
                    if b.col then
                        return false
                    end
                    return false
                end)
                for _, e in ipairs(entries) do
                    sidekick_restore[#sidekick_restore + 1] = e.info
                end
            end
            -- 记录完整布局(文件+CLI 从左到右的宽度),供恢复后重放。必须在关闭
            -- terminal buffer 之前捕获,否则文件窗口会被等分重排、丢失原始宽度。
            if #sidekick_restore > 0 then
                local live = capture_full_layout()
                if layout_is_clean(live) then
                    sidekick_saved_layout = live -- 保存时 CLI 仍开着,以实时布局为准
                elseif sidekick_full_layout then
                    sidekick_saved_layout = sidekick_full_layout -- 已 q 掉 CLI,回退缓存
                end
            end
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.bo[buf].filetype == "sidekick_terminal" then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
            end
        end,
    },
    -- Persist which sessions to re-attach, alongside the session itself.
    save_extra_data = function()
        if #sidekick_restore == 0 then
            return nil
        end
        -- Wrap in an object so the JSON ends with `}` instead of `]`.
        -- auto-session escapes this with a `[[...]]` long string, and a
        -- trailing `]` (from a bare JSON array) would collide with the
        -- closing `]]` and break the generated `:lua` line.
        return vim.json.encode({ sidekick = sidekick_restore, layout = sidekick_saved_layout })
    end,
    restore_extra_data = function(_, data)
        local ok, decoded = pcall(vim.json.decode, data)
        sidekick_restore = (ok and decoded and decoded.sidekick) or {}
        sidekick_saved_layout = (ok and decoded and decoded.layout) or nil
    end,
    -- Re-attach the CLI sessions after the session is fully restored.
    post_restore_cmds = {
        function()
            if #sidekick_restore == 0 then
                return
            end
            local ok, Session = pcall(require, "sidekick.cli.session")
            if not ok then
                return
            end
            vim.schedule(function()
                Session.setup()
                local cli_wins = {}
                for _, info in ipairs(sidekick_restore) do
                    local s = Session.attach(Session.new({ tool = info.tool, cwd = info.cwd, backend = info.backend }))
                    local win = s and s.win
                    if win and vim.api.nvim_win_is_valid(win) then
                        -- 固定到最右全高(侧栏布局);宽度交给最后的统一重放。
                        local width = info.width or math.floor(vim.o.columns / 2)
                        width = math.min(width, math.max(20, vim.o.columns - 20))
                        local rightmost = info.width == nil or info.rightmost ~= false
                        if rightmost then
                            pcall(vim.api.nvim_win_call, win, function()
                                vim.cmd.wincmd("L")
                            end)
                        end
                        cli_wins[#cli_wins + 1] = { win = win, width = width }
                    end
                end
                -- 统一重放完整布局(文件+CLI 宽度)。数量不匹配(如老数据/隐藏保存)时
                -- 回退到只按 CLI 条目设宽,保持旧的单窗口行为。
                if not replay_full_layout() then
                    for _, e in ipairs(cli_wins) do
                        pcall(vim.api.nvim_win_set_width, e.win, e.width)
                        vim.wo[e.win].winfixwidth = true
                    end
                end
            end)
        end,
    },
})
vim.keymap.set("n", "<leader>sr", ":AutoSession search<CR>", { desc = "Session search" })
vim.keymap.set("n", "<leader>ss", ":AutoSession save<CR>", { desc = "Save Session" })
vim.keymap.set("n", "<leader>sa", ":AutoSession toggle<CR>", { desc = "Toggle Session" })

vim.pack.add({
    { src = "https://github.com/stevearc/aerial.nvim" },
})

vim.api.nvim_create_autocmd("User", {
    pattern = "TsLoaded",
    once = true,
    callback = function()
        vim.defer_fn(function()
            require("aerial").setup({
                -- optionally use on_attach to set keymaps when aerial has attached to a buffer
                on_attach = function(bufnr)
                    -- Jump forwards/backwards with '{' and '}'
                    vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr, desc = "Previous symbol" })
                    vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr, desc = "Next symbol" })
                end,
                show_guides = true, -- 👈 启用缩进引导线（分割线）
                -- Customize the characters used when show_guides = true
                guides = {
                    -- When the child item has a sibling below it
                    mid_item = "├─",
                    -- When the child item is the last in the list
                    last_item = "└─",
                    -- When there are nested child guides to the right
                    nested_top = "│ ",
                    -- Raw indentation
                    whitespace = "  ",
                },
                -- autojump = true,
            })
            -- You probably also want to set a keymap to toggle aerial
            vim.keymap.set("n", "<leader>o", "<cmd>AerialToggle!<CR>", { desc = "Toggle Aerial outline" })
        end, 1000)
    end,
})
