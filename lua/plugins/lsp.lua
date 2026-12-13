vim.pack.add({
    -- { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/SmiteshP/nvim-navic" },
})

-- 状态栏面包屑的数据源：走 LSP documentSymbol，取代原先自研的 treesitter 遍历。
-- auto_attach 只跟随支持 documentSymbolProvider 的 client；同一 buffer 挂多个
-- 服务时按 preference 取优先者，否则 navic 会对第二个服务反复告警。
require("nvim-navic").setup({
    icons = { enabled = true },
    -- 不启用 navic 自带的 NavicIcons*/NavicText 高亮，交给状态栏的 Breadcrumb 组，
    -- 这样颜色跟随主题（theme.lua 里统一 link + 透明处理）。
    highlight = false,
    separator = " > ",
    depth_limit = 5,
    depth_limit_indicator = "…",
    safe_output = true,
    lazy_update_context = false,
    lsp = {
        auto_attach = true,
        preference = { "rust_analyzer", "clangd", "basedpyright", "lua_ls" },
    },
})

-- require("mason").setup({
--     ui = {
--         icons = {
--             package_installed = "✓",
--             package_pending = "➜",
--             package_uninstalled = "✗",
--         },
--     },
-- })

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    once = true,
    callback = function()
        vim.lsp.enable({
            "lua_ls",
            "clangd",
            "stylua",
            "rust_analyzer",
            "basedpyright",
            "copilot",
        })
    end,
})

-- 这里不能加 once = true：<leader>lh / gd / gD 是 buffer-local 映射，
-- 只跑第一次 LspAttach 会让之后打开的 buffer 全都没有这些键。
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("SetupLSP", { clear = true }),
    callback = function(event)
        local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
        -- [inlay hint]
        if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            vim.keymap.set("n", "<leader>lh", function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, { buffer = event.buf, desc = "LSP: Toggle Inlay Hints" })
        end

        -- [folding]
        if client and client:supports_method("textDocument/foldingRange") then
            local win = vim.api.nvim_get_current_win()
            vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
        end

        -- [keymaps]
        vim.keymap.set("n", "<leader>lr", function()
            vim.lsp.buf.rename()
        end, { desc = "Rename current symbol" })
        vim.keymap.set({ "n", "x" }, "<leader>lf", vim.lsp.buf.format, { desc = "format document/selection" })
        vim.keymap.set({ "n", "x" }, "<leader>la", function()
            vim.lsp.buf.code_action()
        end, { desc = "Lsp code action" })
        vim.keymap.set("n", "gh", vim.lsp.buf.hover, { desc = "Lsp hover" })
        vim.keymap.set("n", "gd", function()
            local params = vim.lsp.util.make_position_params(0, "utf-8")
            vim.lsp.buf_request(0, "textDocument/definition", params, function(_, result, _, _)
                if not result or vim.tbl_isempty(result) then
                    vim.notify("No definition found", vim.log.levels.INFO)
                else
                    require("snacks").picker.lsp_definitions()
                end
            end)
        end, { buffer = event.buf, desc = "LSP: Goto Definition" })
        vim.keymap.set("n", "gD", function()
            local win = vim.api.nvim_get_current_win()
            local width = vim.api.nvim_win_get_width(win)
            local height = vim.api.nvim_win_get_height(win)

            -- Mimic tmux formula: 8 * width - 20 * height
            local value = 8 * width - 20 * height
            if value < 0 then
                vim.cmd("split") -- vertical space is more: horizontal split
            else
                vim.cmd("vsplit") -- horizontal space is more: vertical split
            end

            vim.lsp.buf.definition()
        end, { buffer = event.buf, desc = "LSP: Goto Definition (split)" })

        -- Highlight words under cursor
        if
            client
            and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight)
            and vim.bo.filetype ~= "bigfile"
        then
            local highlight_augroup = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.clear_references,
            })

            -- 每个 buffer 各挂一个 detach 回调。之前用 clear = true 建组，
            -- 后一个 buffer attach 时会把前一个 buffer 的回调清掉。
            vim.api.nvim_create_autocmd("LspDetach", {
                buffer = event.buf,
                once = true,
                group = highlight_augroup,
                callback = function()
                    vim.lsp.buf.clear_references()
                    vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = event.buf })
                end,
            })
        end

        vim.api.nvim_set_hl(0, "LspReferenceText", { fg = "#e5c07b", bold = true })
        vim.api.nvim_set_hl(0, "LspReferenceRead", { bg = "#3a4a5a" })
        vim.api.nvim_set_hl(0, "LspReferenceWrite", { bg = "#9a3a5a", italic = true })
    end,
})

-- 日志清理只需要在第一次 LSP attach 之后跑一次，单独挂一个 once 回调，
-- 免得每打开一个文件都检查一遍 lsp.log。
vim.api.nvim_create_autocmd("LspAttach", {
    once = true,
    group = "SetupLSP",
    callback = function()
        vim.defer_fn(function()
            vim.cmd("LspLogClean")
        end, 1000)
    end,
})

-- 定义检测并清理超大 LSP 日志的命令
vim.api.nvim_create_user_command("LspLogClean", function()
    local lsp_log_path = vim.fn.stdpath("log") .. "/lsp.log"
    -- 检查文件是否存在
    if vim.fn.filereadable(lsp_log_path) ~= 1 then
        vim.notify("LSP 日志文件不存在", vim.log.levels.INFO)
        return
    end

    -- 获取文件大小（单位：MB）
    local file_size_mb = vim.fn.getfsize(lsp_log_path) / 1024 / 1024
    local max_size_mb = 250 -- 设定阈值 250MB

    if file_size_mb >= max_size_mb then
        -- 删除超大日志文件
        vim.fn.delete(lsp_log_path)
        vim.notify(string.format("LSP 日志文件过大（%.1fMB），已删除", file_size_mb), vim.log.levels.WARN)
    else
        vim.notify(string.format("LSP 日志文件大小正常（%.1fMB）", file_size_mb), vim.log.levels.INFO)
    end
end, { desc = "检测 LSP 日志大小，超过 250MB 则删除" })

-- vim.cmd([[set completeopt+=menuone,noselect,popup]])
