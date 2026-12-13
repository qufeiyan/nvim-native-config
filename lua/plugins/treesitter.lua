vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects" },
    { src = "https://github.com/Bekaboo/dropbar.nvim" },
})

-- VSCode 风格 sticky scroll：
-- - topline：按视口顶行计算，滚动时跟随
-- - inner：超出上限时优先保留外层作用域（VSCode 默认优先外层）
-- - multiline_threshold = 1：每个作用域只显示首行，和 VSCode 一致
-- - max_lines = 6：5 行上下文 + 1 行分隔符，对应 VSCode 默认 maxLineCount=5
require("treesitter-context").setup({
    mode = "topline",
    max_lines = 6,
    trim_scope = "inner",
    multiline_threshold = 1,
    multiwindow = true,
    min_window_height = 15,
    line_numbers = true,
    separator = "─",
})

vim.keymap.set("n", "[c", function()
    require("treesitter-context").go_to_context(vim.v.count1)
end, { silent = true, desc = "go to context" })

local function set_treesitter_context_hl()
    vim.api.nvim_set_hl(0, "TreesitterContext", { link = "CursorLine" })
    vim.api.nvim_set_hl(0, "TreesitterContextBottom", { link = "CursorLine" })
    vim.api.nvim_set_hl(0, "TreesitterContextLineNumber", { link = "LineNr" })
    vim.api.nvim_set_hl(0, "TreesitterContextSeparator", { link = "Comment" })
end

set_treesitter_context_hl()
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("TreesitterContextHighlights", { clear = true }),
    callback = set_treesitter_context_hl,
})

-- dropbar 的 plugin/ 会在第一个 FileType 时用**默认配置**再 setup 一次，
-- 那一次会给 nofile/dashboard buffer 也挂上 winbar。提前标记已加载，
-- 让我们下面带过滤逻辑的 setup 成为唯一一次。
vim.g.loaded_dropbar = true

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    -- vim.api.nvim_create_autocmd({ 'VimEnter' }, {
    group = vim.api.nvim_create_augroup("SetupTreesitter", { clear = true }),
    once = true,
    callback = function()
        vim.defer_fn(function()
            -- require("nvim-treesitter").setup({})
            local ensureInstalled = {
                "lua",
                "python",
                "typescript",
                "c",
                "cpp",
                "rust",
                "make",
                "snakemake",
                "vim",
                "vimdoc",
                "markdown",
                "markdown_inline",
                -- ... your parsers
            }
            local alreadyInstalled = require("nvim-treesitter.config").get_installed()
            local parsersToInstall = vim.iter(ensureInstalled)
                :filter(function(parser)
                    return not vim.tbl_contains(alreadyInstalled, parser)
                end)
                :totable()
            require("nvim-treesitter").install(parsersToInstall)
            -- Treesitter 配置完成后，触发自定义事件
            ---@diagnostic disable-next-line: param-type-mismatch
            vim.api.nvim_exec_autocmds("User", { pattern = "TsLoaded" })

            -- configuration of textobjects
            require("nvim-treesitter-textobjects").setup({
                select = {
                    -- Automatically jump forward to textobj, similar to targets.vim
                    lookahead = true,
                    -- You can choose the select mode (default is charwise 'v')
                    --
                    -- Can also be a function which gets passed a table with the keys
                    -- * query_string: eg '@function.inner'
                    -- * method: eg 'v' or 'o'
                    -- and should return the mode ('v', 'V', or '<c-v>') or a table
                    -- mapping query_strings to modes.
                    selection_modes = {
                        ["@parameter.outer"] = "v", -- charwise
                        ["@function.outer"] = "V", -- linewise
                        -- ['@class.outer'] = '<c-v>', -- blockwise
                    },
                    -- If you set this to `true` (default is `false`) then any textobject is
                    -- extended to include preceding or succeeding whitespace. Succeeding
                    -- whitespace has priority in order to act similarly to eg the built-in
                    -- `ap`.
                    --
                    -- Can also be a function which gets passed a table with the keys
                    -- * query_string: eg '@function.inner'
                    -- * selection_mode: eg 'v'
                    -- and should return true of false
                    include_surrounding_whitespace = false,
                },
            })

            -- keymaps
            -- You can use the capture groups defined in `textobjects.scm`
            vim.keymap.set({ "x", "o" }, "am", function()
                require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
            end, { desc = "around method block" })
            vim.keymap.set({ "x", "o" }, "im", function()
                require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
            end, { desc = "inner method block" })
            vim.keymap.set({ "x", "o" }, "ac", function()
                require("nvim-treesitter-textobjects.select").select_textobject("@class.outer", "textobjects")
            end, { desc = "around class block" })
            vim.keymap.set({ "x", "o" }, "ic", function()
                require("nvim-treesitter-textobjects.select").select_textobject("@class.inner", "textobjects")
            end, { desc = "inner class block" })
            -- You can also use captures from other query groups like `locals.scm`
            vim.keymap.set({ "x", "o" }, "as", function()
                require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
            end, { desc = "around local scope block" })

            vim.keymap.set({ "n", "x", "o" }, "]a", function()
                require("nvim-treesitter-textobjects.move").goto_next_start("@parameter.inner", "textobjects")
            end, { desc = "next args(start)" })
            vim.keymap.set({ "n", "x", "o" }, "[a", function()
                require("nvim-treesitter-textobjects.move").goto_previous_start("@parameter.inner", "textobjects")
            end, { desc = "previous args(start)" })

            vim.keymap.set({ "n", "x", "o" }, "]A", function()
                require("nvim-treesitter-textobjects.move").goto_next_end("@parameter.inner", "textobjects")
            end, { desc = "next args(end)" })
            vim.keymap.set({ "n", "x", "o" }, "[A", function()
                require("nvim-treesitter-textobjects.move").goto_previous_end("@parameter.inner", "textobjects")
            end, { desc = "previous args(end)" })
            -- conflict with lsp "]f", use "]m"
            vim.keymap.set({ "n", "x", "o" }, "]f", function()
                require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects")
            end, { desc = "next function(start)" })
            vim.keymap.set({ "n", "x", "o" }, "]F", function()
                require("nvim-treesitter-textobjects.move").goto_next_end("@function.outer", "textobjects")
            end, { desc = "next function(end)" })
            vim.keymap.set({ "n", "x", "o" }, "[f", function()
                require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects")
            end, { desc = "previous function(start)" })
            vim.keymap.set({ "n", "x", "o" }, "[F", function()
                require("nvim-treesitter-textobjects.move").goto_previous_end("@function.outer", "textobjects")
            end, { desc = "previous function(end)" })
        end, 500)
    end, -- configuration
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp", "python", "make", "rust" },
    callback = function()
        -- Enable treesitter highlighting and disable regex syntax
        pcall(vim.treesitter.start)
        -- Enable treesitter-based indentation
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

        -- Enable treesitter-based folding
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    once = true,
    callback = function()
        vim.defer_fn(function()
            -- dashboard / nofile 缓冲区不要显示面包屑：dropbar 默认的 enable
            -- 对任何 get_parser 不报错的 buffer 都返回 true，而 snacks_dashboard
            -- 没有文件名，最终会在左上角只剩一个孤零零的文件图标。
            local function has_no_breadcrumb(buf)
                if not vim.api.nvim_buf_is_valid(buf) then
                    return true
                end
                return vim.bo[buf].buftype == "nofile"
                    or vim.bo[buf].buftype == "help"
                    or vim.bo[buf].filetype == "snacks_dashboard"
                    or vim.api.nvim_buf_get_name(buf) == ""
            end

            local default_bar_enable = require("dropbar.configs").opts.bar.enable
            require("dropbar").setup({
                icons = {
                    enable = true,
                    kinds = {
                        dir_icon = function(_)
                            return "󰝰 ", "DropBarIconKindFolder"
                        end,
                    },
                },
                bar = {
                    enable = function(buf, win, info)
                        local b = buf == 0 and vim.api.nvim_get_current_buf() or buf
                        if has_no_breadcrumb(b) then
                            return false
                        end
                        return default_bar_enable(buf, win, info)
                    end,
                },
            })

            -- 从普通文件切到 dashboard/nofile buffer 时，窗口上还留着上一个文件的
            -- 面包屑（winbar 是 window-local），这里主动清掉。
            local function clear_nofile_winbar(buf)
                if not has_no_breadcrumb(buf) then
                    return
                end
                for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                    if vim.api.nvim_win_is_valid(win) and vim.wo[win].winbar ~= "" then
                        vim.wo[win].winbar = ""
                    end
                end
            end

            vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "FileType" }, {
                group = vim.api.nvim_create_augroup("DropbarClearNoFile", { clear = true }),
                callback = function(args)
                    clear_nofile_winbar(args.buf)
                end,
            })
            -- enew 之后再 set buftype=nofile 之类的迟到改动不会触发上面的事件。
            vim.api.nvim_create_autocmd("OptionSet", {
                group = "DropbarClearNoFile",
                pattern = "buftype",
                callback = function()
                    clear_nofile_winbar(vim.api.nvim_get_current_buf())
                end,
            })
            clear_nofile_winbar(vim.api.nvim_get_current_buf())

            local dropbar_api = require("dropbar.api")
            vim.keymap.set("n", "<Leader>;", dropbar_api.pick, { desc = "Pick symbols in winbar" })
            vim.keymap.set("n", "[;", dropbar_api.goto_context_start, { desc = "Go to start of current context" })
            vim.keymap.set("n", "];", dropbar_api.select_next_context, { desc = "Select next context" })

            vim.ui.select = require("dropbar.utils.menu").select
        end, 50)
    end,
})
