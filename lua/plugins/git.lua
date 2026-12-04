vim.pack.add({
    { src = "https://github.com//lewis6991/gitsigns.nvim" },
})

-- codediff.nvim: VSCode 风格并排/内联 diff review（配合 lazygit 的 E 键跳转）
-- 显式 load=false 只加 rtp 不 source plugin/，首次调用时再 packadd 按需加载
vim.pack.add({
    { src = "https://github.com/esmuellert/codediff.nvim" },
}, { load = false })

local codediff_ready = false
--- 首次使用时 source 插件 plugin/ 使 :CodeDiff 可用
---@param args? string 追加到 :CodeDiff 的参数，如 "history"
local function open_codediff(args)
    if not codediff_ready then
        -- 若尚未安装(vim.pack 首启会提示安装)，packadd 会失败，保留重试
        codediff_ready = pcall(vim.cmd.packadd, "codediff.nvim")
    end
    vim.cmd("CodeDiff" .. (args and (" " .. args) or ""))
end

-- 默认 diff.layout 即为 "side-by-side"，无需额外 setup
vim.keymap.set("n", "<leader>gv", function()
    open_codediff()
end, { desc = "Review changes (CodeDiff)" })
vim.keymap.set("n", "<leader>gV", function()
    open_codediff("history")
end, { desc = "Review history (CodeDiff)" })

vim.api.nvim_create_autocmd("BufReadPost", {
    once = true,
    callback = function()
        require("gitsigns").setup({
            signs = {
                add = { text = "┃" },
                change = { text = "┃" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
                untracked = { text = "┆" },
            },
            signs_staged = {
                add = { text = "┃" },
                change = { text = "┃" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
                untracked = { text = "┆" },
            },
            signs_staged_enable = true,
            signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
            numhl = false,     -- Toggle with `:Gitsigns toggle_numhl`
            linehl = false,    -- Toggle with `:Gitsigns toggle_linehl`
            word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
            watch_gitdir = {
                follow_files = true,
            },
            auto_attach = true,
            attach_to_untracked = false,
            current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
            current_line_blame_opts = {
                virt_text = true,
                virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
                delay = 1000,
                ignore_whitespace = false,
                virt_text_priority = 100,
                use_focus = true,
            },
            current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
            sign_priority = 6,
            update_debounce = 100,
            status_formatter = nil,  -- Use default
            max_file_length = 40000, -- Disable if file is longer than this (in lines)
            preview_config = {
                -- Options passed to nvim_open_win
                style = "minimal",
                relative = "cursor",
                row = 0,
                col = 1,
            },

            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")

                local function map(mode, l, r, opts)
                    opts = opts or {}
                    opts.buffer = bufnr
                    vim.keymap.set(mode, l, r, opts)
                end

                -- Navigation
                map("n", "]h", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "]c", bang = true })
                    else
                        gitsigns.nav_hunk("next")
                    end
                end, { desc = "Go to next hunk" })

                map("n", "[h", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "[c", bang = true })
                    else
                        gitsigns.nav_hunk("prev")
                    end
                end, { desc = "Go to prev hunk" })

                -- Actions
                map("n", "<leader>gs", gitsigns.stage_hunk, { desc = "Stage Hunk" })
                map("n", "<leader>gr", gitsigns.reset_hunk, { desc = "Undo Stage Hunk" })

                map("v", "<leader>gs", function()
                    gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, { desc = "Stage Hunk" })

                map("v", "<leader>gr", function()
                    gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, { desc = "Undo Stage Hunk" })

                map("n", "<leader>gS", gitsigns.stage_buffer, { desc = "Stage Buffer" })
                map("n", "<leader>gR", gitsigns.reset_buffer, { desc = "undo Stage Buffer" })
                map("n", "<leader>gp", gitsigns.preview_hunk, { desc = "Preview Buffer" })
                map("n", "<leader>gi", gitsigns.preview_hunk_inline, { desc = "Preview Hunk Inline" })

                map("n", "<leader>gb", function()
                    gitsigns.blame_line({ full = true })
                end, { desc = "Blame Line" })

                map("n", "<leader>gd", gitsigns.diffthis, { desc = "Diff This" })

                map("n", "<leader>gD", function()
                    gitsigns.diffthis("~")
                end, { desc = "Diff This with ~" })

                map("n", "<leader>gQ", function()
                    gitsigns.setqflist("all")
                end, { desc = "Set qflist" })
                map("n", "<leader>gq", gitsigns.setqflist, { desc = "Set qflist" })

                -- Toggles
                map("n", "<leader>gtb", gitsigns.toggle_current_line_blame, { desc = "Toggle Current Line Blame" })
                map("n", "<leader>gtw", gitsigns.toggle_word_diff, { desc = "Toggle word diff" })

                -- Text object
                map({ "o", "x" }, "ih", gitsigns.select_hunk, { desc = "Select git hunk" })
            end,
        })
    end,
})

-- 当前 buffer 的 git hunks 列表（Snacks picker）
-- Enter 跳转，<C-s> 暂存，<C-r> 还原
local function git_hunk_picker()
    local gitsigns = require("gitsigns")
    local bufnr = vim.api.nvim_get_current_buf()
    local hunks = gitsigns.get_hunks(bufnr)

    if not hunks or #hunks == 0 then
        vim.notify("No git hunks in current buffer", vim.log.levels.INFO)
        return
    end

    -- gitsigns 更新符号有 debounce，操作后稍等再刷新，避免读到已失效的缓存
    local function refresh(picker)
        vim.defer_fn(function()
            if picker and not picker.closed then
                picker:refresh()
            end
        end, 150)
    end

    -- 在 hunk 所属 buffer 中执行 stage/reset
    -- 常规 hunk 传精确行范围；文件首行删除(added.start==0)时 gitsigns 只认光标定位
    local function run(picker, item, action)
        if not item or not vim.api.nvim_buf_is_valid(item.buf) then
            return
        end
        vim.api.nvim_buf_call(item.buf, function()
            local done = function()
                refresh(picker)
            end
            if item.lstart == 0 then
                vim.api.nvim_win_set_cursor(0, { 1, 0 })
                action(nil, nil, done)
            else
                action(item.range, nil, done)
            end
        end)
    end

    Snacks.picker({
        source = "git_hunks",
        title = "Git Hunks",
        finder = function()
            local items = {}
            for _, h in ipairs(gitsigns.get_hunks(bufnr) or {}) do
                local lstart = h.added.start
                local lend = lstart + math.max(h.added.count - 1, 0)
                -- 优先展示新增行的内容（change hunk 的首行通常是删除的旧行）
                local first = ""
                for _, l in ipairs(h.lines or {}) do
                    if l:sub(1, 1) == "+" then
                        first = l:sub(2)
                        break
                    end
                end
                if first == "" then
                    first = (h.lines and h.lines[1] or ""):gsub("^[-+]", "")
                end
                local loc = lstart > 0 and ("L%d"):format(lstart) or "L1"
                items[#items + 1] = {
                    buf = bufnr,
                    pos = { math.max(lstart, 1), 0 }, -- Enter 跳转的位置
                    lstart = lstart,
                    range = { lstart, lend },         -- stage/reset 的整段 hunk
                    text = ("[%s] %-6s %s"):format(h.type, loc, vim.trim(first)),
                }
            end
            return items
        end,
        format = "text",
        win = {
            input = {
                keys = {
                    ["<C-s>"] = { "hunk_stage", mode = { "n", "i" } },
                    ["<C-r>"] = { "hunk_reset", mode = { "n", "i" } },
                },
            },
        },
        actions = {
            hunk_stage = function(picker, item)
                run(picker, item, gitsigns.stage_hunk)
            end,
            hunk_reset = function(picker, item)
                run(picker, item, gitsigns.reset_hunk)
            end,
        },
    })
end

vim.keymap.set("n", "<leader>gh", git_hunk_picker, { desc = "Git hunks (Snacks)" })
