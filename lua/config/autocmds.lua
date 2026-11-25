----------------------
-- 自动命令 --
----------------------
vim.api.nvim_create_autocmd("BufReadPost", {
    once = true,
    callback = function()
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT", path = vim.split(package.path, ";") }, -- Lua 运行时
                    diagnostics = { globals = { "vim" } }, -- 忽略全局变量 vim 的警告
                    workspace = {
                        library = vim.api.nvim_get_runtime_file("", true),
                        checkThirdParty = false,
                    },
                    format = { enable = true }, -- 启用格式化
                },
            },
        })
    end,
})

-- Trim whitespace
vim.api.nvim_create_user_command("TrimWhitespace", function()
    local view = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(view)
end, {})

-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
    pattern = "*",
    command = "set nopaste",
})

-- 保存前自动格式化
vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function()
        local ft = vim.bo.filetype
        if ft == "lua" then
            vim.lsp.buf.format()
        end
    end,
    pattern = "*",
})

-- vim.api.nvim_create_autocmd("VimEnter", {
--     callback = function(data)
--         local is_dir = vim.fn.isdirectory(data.file) == 1
--         if is_dir then
--             vim.defer_fn(function()
--                 require('mini.files').open(data.file)
--                 vim.cmd("bwipeout #") -- 关闭空缓冲区
--             end, 10)
--         end
--     end,
-- })

-- 复制高亮提示
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "highlight copying text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
        vim.highlight.on_yank({ timeout = 200 })
    end,
})

-- Restore cursor position
vim.api.nvim_create_autocmd({ "BufReadPost" }, {
    pattern = { "*" },
    callback = function()
        if vim.bo.filetype == "snacks_dashboard" then
            return
        end
        vim.api.nvim_exec2('silent! normal! g`"zv', { output = false })
    end,
})

-- Keep the Overseer dock at the size it was created with. Vim redistributes
-- split sizes on every window open/close (e.g. opening a bottom terminal
-- shrinks the dock from 8 rows to 5), and overseer only sets its size once in
-- create_overseer_window(), so it drifts after every layout change.
local restore_overseerlist_size = function()
    local list_win
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.api.nvim_get_option_value("filetype", { buf = buf }) == "OverseerList" then
            list_win = win
            break
        end
    end
    if not list_win then
        return
    end

    local layout = require("overseer.layout")
    local conf = require("overseer.config").task_list
    if conf.direction == "bottom" then
        local target_height = layout.calculate_height(nil, conf)
        if vim.api.nvim_win_get_height(list_win) ~= target_height then
            vim.api.nvim_win_set_height(list_win, target_height)
        end
    else
        local target_width = layout.calculate_width(nil, conf)
        if vim.api.nvim_win_get_width(list_win) ~= target_width then
            vim.api.nvim_win_set_width(list_win, target_width)
        end
    end
end

-- Run after Vim has finished the split/close, otherwise our size is overwritten.
vim.api.nvim_create_autocmd({ "WinNew", "WinClosed" }, {
    callback = function()
        vim.schedule(restore_overseerlist_size)
    end,
})

vim.api.nvim_create_autocmd("VimResized", {
    pattern = "*",
    callback = function()
        -- 不要在这里 `wincmd =`:终端缩放时把所有窗口等宽化会破坏编辑区
        -- 与 CLI 侧栏的比例。窗口宽度由 ui.lua 中的比例缩放逻辑处理,
        -- 这里只恢复 overseer dock 的固定高度。
        restore_overseerlist_size()
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
        vim.opt.formatoptions:remove({ "r", "o" })
    end,
})

-- Restart nvim: force-stop all LSP clients first, then delegate to native :restart.
local function nvim_restart()
    -- Refuse to restart if any file buffer has unsaved changes.
    local unsaved = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
            local buftype = vim.api.nvim_get_option_value("buftype", { buf = buf })
            local modified = vim.api.nvim_get_option_value("modified", { buf = buf })
            if buftype == "" and modified then
                local name = vim.api.nvim_buf_get_name(buf)
                table.insert(unsaved, name ~= "" and name or "[No Name]")
            end
        end
    end
    if #unsaved > 0 then
        vim.notify("有未保存的更改，已取消重启：\n" .. table.concat(unsaved, "\n"), vim.log.levels.WARN)
        return
    end

    -- Force-stop all LSP clients so they can't block the restart.
    for _, client in ipairs(vim.lsp.get_clients()) do
        client:stop(true)
    end
    -- Native :restart stops nvim, starts a new server, and reattaches all UIs.
    vim.cmd("restart")
end

vim.api.nvim_create_user_command("Restart", nvim_restart, {
    desc = "Force-stop all LSP clients and restart nvim",
})

-- Typing :restart now routes through the custom :Restart (LSP stop + unsaved check first).
vim.cmd([[cabbrev restart Restart]])
