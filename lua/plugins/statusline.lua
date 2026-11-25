vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.statusline" },
})

-- 状态栏自定义分组：全部 link 到主题高亮，切换主题时颜色自动跟随，
-- 不写死具体色值。ColorScheme 后重建，避免 onedark 这类主题 hi clear 后丢失。
local function statusline_highlight()
    vim.api.nvim_set_hl(0, "SidekickCLI", { link = "DiagnosticOk" })
    vim.api.nvim_set_hl(0, "CopilotInfo", { link = "DiagnosticInfo" })
    vim.api.nvim_set_hl(0, "AttachedLSPInfo", { link = "Constant" })
    vim.api.nvim_set_hl(0, "Scrollbar", { link = "Special" })
    vim.api.nvim_set_hl(0, "@ClockInfo", { link = "Scrollbar" })
    vim.api.nvim_set_hl(0, "@Overseer", { link = "Scrollbar" })
    vim.api.nvim_set_hl(0, "Breadcrumb", { link = "Constant" })
end

local function statusline_setup()
    local attached_lsp = {}
    local copilot = nil
    local compute_attached_lsp = function(buf_id)
        local names = {}
        for _, server in pairs(vim.lsp.get_clients({ bufnr = buf_id })) do
            if server.name == "copilot" then
                copilot = ""
            else
                table.insert(names, server.name)
            end
        end

        local lsps = table.concat(names, ", ")
        return lsps
    end
    vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
        pattern = "*",
        callback = function(arg)
            local fn = vim.schedule_wrap(function(data)
                attached_lsp[data.buf] = vim.api.nvim_buf_is_valid(data.buf) and compute_attached_lsp(data.buf) or nil
                vim.cmd("redrawstatus")
            end)
            fn(arg)
        end,
    })

    -- sidekick: 已连接的 CLI 会话（tmux / zellij 里仍在跑的 AI 工具）
    -- 自定义状态栏分组统一 link 到主题的高亮，切换主题时颜色自动跟随
    statusline_highlight()

    local sl = require("mini.statusline")
    sl.setup({
        content = {
            -- Content for active window
            active = function()
                local mode, mode_hl = sl.section_mode({ trunc_width = 120 })
                local git = sl.section_git({ trunc_width = 40 })
                local diff = sl.section_diff({ trunc_width = 75 })
                local diagnostics = sl.section_diagnostics({ trunc_width = 75 })
                -- local lsp = sl.section_lsp({ trunc_width = 75 })
                -- local filename = sl.section_filename({ trunc_width = 140 })
                local fileinfo = sl.section_fileinfo({ trunc_width = 120 })
                -- local location = sl.section_location({ trunc_width = 75 })
                local search = sl.section_searchcount({ trunc_width = 75 })

                -- sidekick: 已连接的 CLI 会话（tmux / zellij 里仍在跑的 AI 工具）
                local function section_sidekick_cli(args)
                    if sl.is_truncated(args.trunc_width) then
                        return ""
                    end
                    local ok, sessions = pcall(function()
                        return require("sidekick.status").cli()
                    end)
                    if not ok or #sessions == 0 then
                        return ""
                    end
                    local seen, names = {}, {}
                    for _, session in ipairs(sessions) do
                        if not seen[session.tool] then
                            seen[session.tool] = true
                            table.insert(names, session.tool)
                        end
                    end
                    table.sort(names)
                    return "󰚩 " .. table.concat(names, ",")
                end
                local sidekick_cli = section_sidekick_cli({ trunc_width = 80 })

                local section_filename = function(args)
                    -- In terminal always use plain name
                    if vim.bo.buftype == "terminal" then
                        return "%t"
                    else
                        local cwd = vim.fn.getcwd()
                        local bufnr = vim.api.nvim_get_current_buf()
                        local buf_path = vim.api.nvim_buf_get_name(bufnr)
                        local relative_path = vim.fs.relpath(cwd, buf_path)
                        local function compress_path(path)
                            if not path or path == "" then
                                return ""
                            end

                            local normalized = vim.fs.normalize(path)

                            local home = vim.fn.expand("~")
                            local is_home_path = normalized:sub(1, #home) == home

                            if is_home_path then
                                if #normalized == #home then
                                    normalized = "~"
                                else
                                    normalized = "~" .. normalized:sub(#home + 1)
                                end
                            end

                            local parts = vim.split(normalized, "/")
                            parts = vim.tbl_filter(function(v)
                                return v ~= ""
                            end, parts)

                            if #parts <= 1 then
                                return normalized
                            end

                            local compressed = {}
                            for i = 1, #parts - 1 do
                                local dir = parts[i]
                                if dir == ".." then
                                    table.insert(compressed, "..")
                                elseif dir:sub(1, 1) == "." then
                                    table.insert(compressed, dir:sub(1, 2))
                                else
                                    table.insert(compressed, dir:sub(1, 1))
                                end
                            end
                            table.insert(compressed, parts[#parts])

                            local result = table.concat(compressed, "/")
                            if not is_home_path and normalized:sub(1, 1) == "/" then
                                result = "/" .. result
                            end

                            return result
                        end

                        local modified_icon = " " -- "[+]"
                        local readonly_icon = " " -- "[RO]"
                        local modified = vim.api.nvim_get_option_value("modified", { buf = bufnr }) and modified_icon
                            or ""
                        local readonly = vim.api.nvim_get_option_value("readonly", { buf = bufnr }) and readonly_icon
                            or ""
                        local addon = modified .. readonly

                        local path = relative_path or buf_path
                        if sl.is_truncated(args.trunc_width) then
                            return compress_path(path) .. addon
                        end

                        return relative_path and relative_path .. addon or compress_path(buf_path) .. addon
                    end
                end
                local filename = section_filename({ trunc_width = 140 })

                local section_lsp = function(args)
                    if sl.is_truncated(args.trunc_width) then
                        return ""
                    end

                    local attached = attached_lsp[vim.api.nvim_get_current_buf()] or ""

                    if attached == "" then
                        return ""
                    end

                    return " " .. attached
                end

                local lsp = section_lsp({ trunc_width = 75 })

                local function section_location(args)
                    if sl.is_truncated(args.trunc_width) then
                        return "%l:%2v"
                    end

                    local current_line = vim.fn.line(".")
                    local total_lines = vim.fn.line("$")
                    local current_col = vim.fn.virtcol(".")
                    local line_percentage = 0
                    if total_lines > 0 then
                        line_percentage = (current_line / total_lines) * 100
                    end
                    local location = string.format("%d:%-2d %d", current_line, current_col, line_percentage)

                    return " " .. location .. "%%"
                end
                local function section_scrollbar()
                    local current_line = vim.fn.line(".")
                    local total_lines = vim.fn.line("$")
                    local sbar = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }
                    local i = math.floor((current_line - 1) / total_lines * #sbar) + 1
                    return string.rep(sbar[i], 2)
                end
                local bar = section_scrollbar()

                local location = section_location({ trunc_width = 75 })

                local function section_time(args)
                    if sl.is_truncated(args.trunc_width) then
                        return ""
                    end
                    local time = os.date("%H:%M") -- show hour and minute in 24 hour format
                    local clock_icon = "󰀡 " -- add icon for clock
                    return clock_icon .. time
                end
                local time = section_time({ trunc_width = 120 })

                -- overseer
                local function section_overseer(args)
                    if sl.is_truncated(args.trunc_width) then
                        return ""
                    end
                    local tasks = require("overseer.task_list").list_tasks({ unique = true, include_ephemeral = true })
                    local tasks_by_status = require("overseer.util").tbl_group_by(tasks, "status")

                    local symbols = {
                        ["CANCELED"] = " ",
                        ["FAILURE"] = "󰅚 ",
                        ["SUCCESS"] = "󰄴 ",
                        ["RUNNING"] = "󰑮 ",
                    }

                    local result = {}
                    for status, icon in pairs(symbols) do
                        if tasks_by_status[status] and #tasks_by_status[status] > 0 then
                            local res = string.format("%s%d", icon, #tasks_by_status[status])
                            table.insert(result, res)
                        end
                    end

                    return table.concat(result, " ")
                end

                local overseer = section_overseer({ trunc_width = 80 })

                -- 面包屑：当前所在语法节点（treesitter），只显示两级
                local function section_breadcrumb(args)
                    if sl.is_truncated(args.trunc_width) then
                        return ""
                    end
                    local buf = vim.api.nvim_get_current_buf()
                    if vim.bo[buf].buftype ~= "" then
                        return ""
                    end
                    local crumbs = require("utils.treesitter_container").get_breadcrumb(
                        buf,
                        vim.fn.line("."),
                        2,
                        vim.fn.col(".") - 1
                    )
                    if #crumbs == 0 then
                        return ""
                    end

                    -- 参考 lualine/nvim-navic：由外到内、每级都带图标，
                    -- 分隔符用 " > "（navic 默认值）
                    local sep = " > "
                    local parts = {}
                    for i = #crumbs, 1, -1 do
                        table.insert(parts, crumbs[i].icon .. crumbs[i].name)
                    end
                    return table.concat(parts, sep)
                end
                local breadcrumb = section_breadcrumb({ trunc_width = 80 })

                -- Usage of `MiniStatusline.combine_groups()` ensures highlighting and
                -- correct padding with spaces between groups (accounts for 'missing'
                -- sections, etc.)
                return sl.combine_groups({
                    { hl = mode_hl, strings = { mode } },
                    { hl = "MiniStatuslineDevinfo", strings = { git, diff, diagnostics } },
                    { hl = "SidekickCLI", strings = { sidekick_cli } },
                    { hl = "CopilotInfo", strings = { copilot or "" } },
                    "%<", -- Mark general truncate point
                    { hl = "MiniStatuslineFilename", strings = { filename } },
                    { hl = "Breadcrumb", strings = { breadcrumb } },
                    "%=", -- End left alignment
                    { hl = "@Overseer", strings = { overseer } },
                    { hl = "AttachedLSPInfo", strings = { lsp } },
                    { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
                    { hl = "Search", strings = { search } },
                    { hl = mode_hl, strings = { location } },
                    -- { hl = "Scrollbar",              strings = { bar } },
                    { hl = "@ClockInfo", strings = { time } },
                })
            end,
            -- Content for inactive window(s)
            inactive = nil,
        },

        -- Whether to use icons by default
        use_icons = true,
    })
end

vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        vim.defer_fn(function()
            statusline_setup()
        end, 100)
    end,
})

-- 主题切换后重建自定义分组（onedark 等主题会 hi clear）
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("StatuslineHighlight", { clear = true }),
    callback = function()
        statusline_highlight()
    end,
})
