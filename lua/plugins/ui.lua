-- UI
vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.files" }, -- 文件浏览器
    { src = "https://github.com/nvim-mini/mini.icons" },
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
    { src = "https://github.com/MunifTanjim/nui.nvim" },
    { src = "https://github.com/folke/noice.nvim" },
    -- { src = 'https://github.com/akinsho/git-conflict.nvim',     tag = "*" },
})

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

-- 彩虹缩进线与括号（缩进线由 snacks.nvim 绘制，不再使用 ibl）
vim.pack.add({
    { src = "https://github.com/HiPhish/rainbow-delimiters.nvim" },
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    once = true,
    callback = function()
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
        })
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

-- 不保存 localoptions:从 dashboard 退出时会把 number=false 等窗口选项写进
-- session,恢复后普通文件窗口就没有行号。文件类型相关选项由 ftplugin 重新设置。
vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal"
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
-- 保存时的列数,恢复时按当前终端宽度等比换算窗口宽度。
local sidekick_saved_columns = nil
-- pre_save 会删除 CLI terminal buffer 以免 mksession 保存死终端。删除后
-- Session.attached() 为空,再次保存时不能据此丢掉刚记录的信息。
local sidekick_saved_for_exit = false
-- 正在因保存而删除 terminal buffer;此时的 WinClosed 不算用户关闭 CLI。
local deleting_for_save = false
-- 最近一次稳定的平铺布局(窗口 id + 宽度),终端缩放时按它等比恢复。
-- 不能直接用缩放后的宽度反推:VimResized 触发时非固定窗口已经被压过一遍了。
local stable_layout = nil
-- 最近一次没有 CLI 的布局;CLI 首次打开时用它恢复文件窗口比例。
local pre_cli_layout = nil
-- post_restore 重放布局期间跳过 CLI 自动排列,避免和 session 布局打架。
local restoring_layout = false
-- 已经自动排列过的 CLI 窗口(session id -> {win, columns}),防止重复重排。
local arranged_cli = {}

-- 按屏幕位置(先列后行)排序当前 tabpage 的窗口 id。
-- 只统计普通 split 窗口和 sidekick CLI:noice/overseer 等浮窗或特殊 buffer
-- 不参与横向布局,否则恢复时会因窗口数量不一致而重放失败。
local function sorted_wins()
    local ws = {}
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local cfg = vim.api.nvim_win_get_config(w)
        local buf = vim.api.nvim_win_get_buf(w)
        local is_cli = vim.w[w].sidekick_cli ~= nil
        if cfg.relative == "" and (vim.bo[buf].buftype == "" or is_cli) then
            local pos = vim.fn.win_screenpos(w)
            if pos[2] > 0 then
                ws[#ws + 1] = { w = w, col = pos[2], row = pos[1] }
            end
        end
    end
    table.sort(ws, function(a, b)
        if a.col ~= b.col then
            return a.col < b.col
        end
        return a.row < b.row
    end)
    local ids = {}
    for _, e in ipairs(ws) do
        ids[#ids + 1] = e.w
    end
    return ids
end

-- 把平铺窗口按屏幕列分组。左右分屏形成列,同一列里的上下分屏共享列宽;
-- 布局计算必须基于列而不是窗口,否则上下分屏会被多算分隔线,总宽度失真。
local function window_columns()
    local cols = {}
    for _, w in ipairs(sorted_wins()) do
        local pos = vim.fn.win_screenpos(w)
        local last = cols[#cols]
        if last and last.col == pos[2] then
            last.wins[#last.wins + 1] = w
        else
            cols[#cols + 1] = { col = pos[2], wins = { w } }
        end
    end
    return cols
end

local function column_is_cli(col)
    for _, w in ipairs(col.wins) do
        if vim.w[w].sidekick_cli ~= nil then
            return true
        end
    end
    return false
end

local function column_has_win(col, win)
    for _, w in ipairs(col.wins) do
        if w == win then
            return true
        end
    end
    return false
end

-- 捕获整个 tabpage 从左到右每一列的宽度,并标记是否为 CLI 列。
-- windows 记录该列里有几个上下分屏,恢复时用来校验窗口结构没变。
-- columns 记录捕获时的终端列数,恢复时据此等比缩放,避免在窄屏缓存的
-- 宽度被原样套到宽屏上,把 CLI 挤成最右侧的窄条。
local function capture_full_layout()
    local layout = { columns = vim.o.columns, entries = {} }
    for _, col in ipairs(window_columns()) do
        layout.entries[#layout.entries + 1] = {
            width = vim.api.nvim_win_get_width(col.wins[1]),
            cli = column_is_cli(col),
            windows = #col.wins,
        }
    end
    return layout
end

-- 捕获带窗口 id 的实时列布局,用于终端缩放时按比例恢复。
-- heights 记录同列从上到下每个窗口的高度,缩放时按它保持上下分屏比例。
local function capture_resize_layout()
    local layout = { columns = vim.o.columns, entries = {} }
    for _, col in ipairs(window_columns()) do
        local heights = {}
        for _, w in ipairs(col.wins) do
            heights[#heights + 1] = vim.api.nvim_win_get_height(w)
        end
        layout.entries[#layout.entries + 1] = {
            win = col.wins[1],
            width = vim.api.nvim_win_get_width(col.wins[1]),
            heights = heights,
            cli = column_is_cli(col),
            windows = #col.wins,
        }
    end
    return layout
end

-- 最近一次由 resize_tiled_windows 应用的整数布局。WinResized 会把刚设好的
-- 宽度重新缓存成整数,若不忽略自身事件,小数基准就会被覆盖并累计取整误差。
local applied_layout = nil

local function same_heights(a, b)
    if not a or not b or #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

local function same_layout(a, b)
    if not a or not b or a.columns ~= b.columns or #a.entries ~= #b.entries then
        return false
    end
    for i = 1, #a.entries do
        local ea, eb = a.entries[i], b.entries[i]
        if
            ea.win ~= eb.win
            or ea.cli ~= eb.cli
            or ea.width ~= eb.width
            or (ea.windows or 1) ~= (eb.windows or 1)
            or not same_heights(ea.heights, eb.heights)
        then
            return false
        end
    end
    return true
end

-- 当前列结构是否与缓存布局一致(窗口增删/上下分屏变化后就不能套用旧宽度)。
local function layout_matches(cols, entries)
    if #cols ~= #entries then
        return false
    end
    for i, col in ipairs(cols) do
        local e = entries[i]
        if (e.windows or 1) ~= #col.wins or not column_has_win(col, e.win) then
            return false
        end
    end
    return true
end

-- 从左到右设置每一列的宽度,最后一列吃掉剩余列数。顺序很重要:
-- Vim 在调整某列宽度时只会把差额外分给相邻列;从右往左设置时,屏幕变窄
-- 后已被压到 1 列的分屏没有空间再长回来,会得到 1/1 的错误布局。
-- 从左往右设置时,后面的列还没定宽,可以自由吸收/让出列数,最后一列
-- 自动落在剩余宽度上。临时清空 winfixwidth 让 Vim 能重新分配,结束后恢复。
-- 同一列里的上下分屏共享列宽,只设置该列的一个代表窗口。
-- 必须显式设置最左列,否则当前窗口是 CLI 时,单独缩窄其它列会让 CLI
-- 吸收空出来的列,最后把最左列挤到只剩 1 列。
local function apply_widths(cols, widths)
    local fixed = {}
    for _, col in ipairs(cols) do
        for _, w in ipairs(col.wins) do
            fixed[w] = vim.wo[w].winfixwidth
            vim.wo[w].winfixwidth = false
        end
    end
    local targets = {}
    local used = 0
    for i = 1, #cols - 1 do
        targets[i] = math.max(1, math.floor((widths[i] or 1) + 0.5))
        used = used + targets[i]
    end
    if #cols > 0 then
        targets[#cols] = math.max(1, vim.o.columns - (#cols - 1) - used)
    end
    for i = 1, #cols do
        pcall(vim.api.nvim_win_set_width, cols[i].wins[1], targets[i])
    end
    for _, col in ipairs(cols) do
        for _, w in ipairs(col.wins) do
            if vim.api.nvim_win_is_valid(w) then
                vim.wo[w].winfixwidth = fixed[w]
            end
        end
    end
    return targets
end

-- 把 total 行/列按权重分配给 n 个窗口,返回整数尺寸且和尽量等于 total。
local function distribute_sizes(weights, total)
    local n = #weights
    if n == 0 or total <= 0 then
        return {}
    end
    local sum = 0
    for _, w in ipairs(weights) do
        sum = sum + math.max(1, w)
    end
    if sum <= 0 then
        weights = {}
        for i = 1, n do
            weights[i] = 1
        end
        sum = n
    end
    local sizes, fractions = {}, {}
    local used = 0
    for i, w in ipairs(weights) do
        local exact = math.max(1, w) * total / sum
        local base = math.max(1, math.floor(exact))
        sizes[i] = base
        fractions[i] = exact - base
        used = used + base
    end
    local diff = total - used
    while diff > 0 do
        local best = 1
        for i = 2, n do
            if fractions[i] > fractions[best] then
                best = i
            end
        end
        sizes[best] = sizes[best] + 1
        fractions[best] = -1
        diff = diff - 1
    end
    while diff < 0 do
        local best = nil
        for i = 1, n do
            if sizes[i] > 1 and (not best or sizes[i] > sizes[best]) then
                best = i
            end
        end
        if not best then
            break
        end
        sizes[best] = sizes[best] - 1
        diff = diff + 1
    end
    return sizes
end

-- 从上往下设置同列窗口高度:设置第 i 个窗口只会调整它和它下面的窗口,
-- 下面的窗口还没设置过,所以不会破坏已经调好的高度,最后一个窗口自动吃掉
-- 剩余行数。不能用 winfixheight + 从下往上:窗口数 >= 4 时
-- nvim_win_set_height 会从不相邻的窗口借行,结果反而不等高。
local function apply_heights(wins, heights)
    for i = 1, #wins do
        pcall(vim.api.nvim_win_set_height, wins[i], math.max(1, math.floor((heights[i] or 1) + 0.5)))
    end
end

-- 终端缩放按 winlayout() 的 row/col 树记录比例。原来的「按屏幕列分组」
-- 只能近似常见布局;L 形或嵌套分屏会把不同宽度的窗口算成同一列。
-- 这里记录每个分屏节点里各子树的宽度/高度,缩放后自顶向下重新分配。
local resize_base = nil -- 稳定布局的原始尺寸快照
local resize_applied = nil -- 上一次自动重放后的整数结果,用于忽略自身事件
local resize_pending = false
local resize_scheduled = false

local function tree_width(node)
    if node[1] == "leaf" then
        return vim.api.nvim_win_get_width(node[2])
    end
    if node[1] == "row" then
        local total = #node[2] - 1
        for _, child in ipairs(node[2]) do
            total = total + tree_width(child)
        end
        return total
    end
    return tree_width(node[2][1])
end

local function tree_height(node)
    if node[1] == "leaf" then
        return vim.api.nvim_win_get_height(node[2])
    end
    if node[1] == "col" then
        local total = #node[2] - 1
        for _, child in ipairs(node[2]) do
            total = total + tree_height(child)
        end
        return total
    end
    return tree_height(node[2][1])
end

local function capture_tree_snapshot()
    local function build(node)
        if node[1] == "leaf" then
            return { kind = "leaf", win = node[2] }
        end
        local kind = node[1]
        local children, spans, total = {}, {}, 0
        for i, child in ipairs(node[2]) do
            children[i] = build(child)
            local span = (kind == "row") and tree_width(child) or tree_height(child)
            spans[i] = span
            total = total + span
        end
        return { kind = kind, children = children, spans = spans, total = total }
    end
    return {
        columns = vim.o.columns,
        lines = vim.o.lines,
        root = build(vim.fn.winlayout()),
    }
end

local function snapshot_matches(a, b)
    if not a or not b or a.columns ~= b.columns or a.lines ~= b.lines then
        return false
    end
    local function same(na, nb)
        if na.kind ~= nb.kind then
            return false
        end
        if na.kind == "leaf" then
            return na.win == nb.win
        end
        if #na.children ~= #nb.children then
            return false
        end
        for i = 1, #na.children do
            if na.spans[i] ~= nb.spans[i] or not same(na.children[i], nb.children[i]) then
                return false
            end
        end
        return true
    end
    return same(a.root, b.root)
end

local function tree_structure_matches(node, saved)
    if saved.kind == "leaf" then
        return node[1] == "leaf" and node[2] == saved.win
    end
    if node[1] ~= saved.kind or #node[2] ~= #saved.children then
        return false
    end
    for i, child in ipairs(node[2]) do
        if not tree_structure_matches(child, saved.children[i]) then
            return false
        end
    end
    return true
end

-- 缓存稳定布局。终端正在缩放时 Vim 已经压过窗口,此时捕获的是中间态,
-- 必须等 resize_tiled_windows 重放完再记录。自身重放触发的 WinResized
-- 看到的结果与 resize_applied 相同,保留原始比例,避免反复缩放累积误差。
local function cache_resize_base()
    if resize_pending or restoring_layout or vim.g.SessionLoad == 1 then
        return
    end
    local captured = capture_tree_snapshot()
    if resize_applied and snapshot_matches(captured, resize_applied) then
        return
    end
    resize_base = captured
    resize_applied = nil
end

-- 把一组同列窗口重新等高(winfixheight 的固定窗口保持不动)。
local function equalize_wins(wins)
    -- 终端缩放还没重放完时不要插手:此时 Vim 的宽度是中间态,缓存/等高都会
    -- 把错误比例当成基准,等 resize_tiled_windows 处理完再说。
    if stable_layout and stable_layout.columns ~= vim.o.columns then
        return
    end
    local free = {}
    for _, w in ipairs(wins) do
        if vim.api.nvim_win_is_valid(w) and not vim.wo[w].winfixheight then
            free[#free + 1] = w
        end
    end
    if #free < 2 then
        return
    end
    local total = 0
    for _, w in ipairs(free) do
        total = total + vim.api.nvim_win_get_height(w)
    end
    if total < #free then
        return
    end
    local weights = {}
    for i = 1, #free do
        weights[i] = 1
    end
    apply_heights(free, distribute_sizes(weights, total))
    stable_layout = capture_resize_layout()
    resize_base = capture_tree_snapshot()
    resize_applied = nil
end

-- 新开上下分屏后把同列窗口重新等高。equalalways=false 时 Vim 只把当前
-- 窗口一分为二,其余窗口高度保持不变;这里恢复传统 split 的等高行为。
local function equalize_column_heights(win)
    if restoring_layout or not vim.api.nvim_win_is_valid(win) then
        return
    end
    if vim.w[win].sidekick_cli then
        return
    end
    -- 浮窗(noice 命令行等)的 WinNew 不该触碰平铺窗口高度。
    if vim.api.nvim_win_get_config(win).relative ~= "" then
        return
    end
    local col
    for _, c in ipairs(window_columns()) do
        if column_has_win(c, win) then
            col = c
            break
        end
    end
    if not col or #col.wins < 2 or column_is_cli(col) then
        return
    end
    equalize_wins(col.wins)
end

-- 终端缩放时,按 resize_base 里记录的树比例重放所有窗口宽高。
-- VimResized 触发时窗口已经被 Vim 压过,所以必须用缓存里的旧比例。
local function width_rep(node)
    if node.kind == "leaf" then
        return node.win
    end
    if node.kind == "col" then
        return width_rep(node.children[1])
    end
    return nil
end

local function height_rep(node)
    if node.kind == "leaf" then
        return node.win
    end
    if node.kind == "row" then
        return height_rep(node.children[1])
    end
    return nil
end

local function each_leaf(node, fn)
    if node.kind == "leaf" then
        fn(node.win)
    else
        for _, child in ipairs(node.children) do
            each_leaf(child, fn)
        end
    end
end

-- 上下分屏里 winfixheight 的窗口(overseer dock、终端等)高度由各自
-- 的 autocmd 维护,不参与等比分配。
local function subtree_fixed_height(node)
    if node.kind == "leaf" then
        return vim.wo[node.win].winfixheight
    end
    if node.kind == "row" then
        for _, child in ipairs(node.children) do
            if subtree_fixed_height(child) then
                return true
            end
        end
        return false
    end
    return false
end

local function apply_tree(node, saved)
    if saved.kind == "leaf" or node[1] ~= saved.kind then
        return
    end
    if saved.kind == "row" then
        -- CLI 窗口默认 winfixwidth,缩放时需要临时解锁,按比例缩放后再恢复。
        local fixed = {}
        each_leaf(saved, function(win)
            if vim.api.nvim_win_is_valid(win) then
                fixed[win] = vim.wo[win].winfixwidth
                vim.wo[win].winfixwidth = false
            end
        end)
        local sep = #saved.children - 1
        local content = math.max(#saved.children, tree_width(node) - sep)
        local targets = distribute_sizes(saved.spans, content)
        for i, child in ipairs(saved.children) do
            local win = width_rep(child)
            if win then
                pcall(vim.api.nvim_win_set_width, win, targets[i])
            end
        end
        for win, value in pairs(fixed) do
            if vim.api.nvim_win_is_valid(win) then
                vim.wo[win].winfixwidth = value
            end
        end
    else
        local sep = #saved.children - 1
        local content = math.max(#saved.children, tree_height(node) - sep)
        local fixed, flexible, weights = {}, {}, {}
        local fixed_sum = 0
        for i, child in ipairs(saved.children) do
            fixed[i] = subtree_fixed_height(child)
            if fixed[i] then
                -- 固定窗口保持原来的绝对高度,不参与等比缩放。
                fixed_sum = fixed_sum + math.max(1, saved.spans[i])
            else
                flexible[#flexible + 1] = child
                weights[#weights + 1] = saved.spans[i]
            end
        end
        -- 全固定时没有可伸缩窗口,退化为按比例分配。
        if #flexible == 0 then
            for i, child in ipairs(saved.children) do
                fixed[i] = false
                flexible[#flexible + 1] = child
                weights[#weights + 1] = saved.spans[i]
            end
            fixed_sum = 0
        end
        -- winfixheight 会阻止其它窗口借用行数,先临时解锁,全部设好再恢复。
        local fixity = {}
        each_leaf(saved, function(win)
            if vim.api.nvim_win_is_valid(win) then
                fixity[win] = vim.wo[win].winfixheight
                vim.wo[win].winfixheight = false
            end
        end)
        local targets = distribute_sizes(weights, math.max(#flexible, content - fixed_sum))
        local t = 1
        for i, child in ipairs(saved.children) do
            local win = height_rep(child)
            if win then
                local target = fixed[i] and math.max(1, saved.spans[i]) or targets[t]
                if target then
                    pcall(vim.api.nvim_win_set_height, win, target)
                end
            end
            if not fixed[i] then
                t = t + 1
            end
        end
        for win, value in pairs(fixity) do
            if vim.api.nvim_win_is_valid(win) then
                vim.wo[win].winfixheight = value
            end
        end
    end
    for i, child in ipairs(saved.children) do
        apply_tree(node[2][i], child)
    end
end

local function resize_tiled_windows()
    resize_pending = false
    local saved = resize_base
    if not saved then
        return
    end
    local current = vim.fn.winlayout()
    if not tree_structure_matches(current, saved.root) then
        resize_base = nil
        resize_applied = nil
        return
    end
    apply_tree(current, saved.root)
    stable_layout = capture_resize_layout()
    applied_layout = capture_resize_layout()
    resize_applied = capture_tree_snapshot()
end

-- 布局是否「干净」:至少有一个 CLI 窗口,且所有 CLI 窗口都在最右(中间不夹文件窗口)。
-- 用来过滤掉瞬时/残留窗口造成的脏布局,避免写进 session。
local function layout_is_clean(layout)
    if not layout or not layout.entries then
        return false
    end
    local seen_cli = false
    for _, e in ipairs(layout.entries) do
        if e.cli then
            seen_cli = true
        elseif seen_cli then
            return false
        end
    end
    return seen_cli
end

-- 把旧终端宽度下的列宽换算到当前列数。saved_columns 为 0/nil 表示旧数据。
local function scale_width(width, saved_columns)
    if not width then
        return nil
    end
    local cols = vim.o.columns
    if saved_columns and saved_columns > 0 and saved_columns ~= cols then
        width = math.floor(width * cols / saved_columns + 0.5)
    end
    return math.max(1, width)
end

-- CLI 侧栏的宽度。旧 session 没有记录列数,34 列这种多半来自窄屏缓存,
-- 在宽屏上恢复会紧贴右边且内容被裁切,这里回退到半屏。
local function cli_width_for_current_columns(width, saved_columns)
    width = scale_width(width, saved_columns)
    if not saved_columns or saved_columns <= 0 then
        local cols = vim.o.columns
        if width < math.floor(cols / 3) then
            width = math.floor(cols / 2)
        end
    end
    return width
end

-- 按当前列数重算完整布局的宽度;没有记录 columns 的旧数据保持原宽度。
local function layout_for_current_columns(layout)
    if not layout or not layout.entries or #layout.entries == 0 then
        return nil
    end
    local saved_columns = layout.columns or 0
    local out = { columns = vim.o.columns, entries = {} }
    for i, e in ipairs(layout.entries) do
        local width = scale_width(e.width, saved_columns)
        if e.cli then
            width = cli_width_for_current_columns(e.width, saved_columns)
        end
        out.entries[i] = { width = width, cli = e.cli, windows = e.windows }
    end
    return out
end

-- 新开 CLI 后把它整理成右侧栏:CLI 贴最右、约占半屏,文件列按打开前的
-- 比例瓜分剩余宽度。Neovim 的 equalalways 会在 split 时把所有窗口等宽化,
-- 所以必须用打开前缓存的文件布局重放一次。
local function arrange_cli_sidebar()
    if restoring_layout then
        return
    end
    local cols = window_columns()
    local cli_col, cli_idx, cli_sid
    for i, col in ipairs(cols) do
        for _, w in ipairs(col.wins) do
            if vim.w[w].sidekick_cli then
                if cli_col then
                    return -- 多个 CLI 列不处理,交给 sidekick 自己管理
                end
                cli_col, cli_idx, cli_sid = col, i, vim.w[w].sidekick_session_id
            end
        end
    end
    if not cli_col or not cli_sid or #cols < 2 then
        return
    end
    local cli_win = cli_col.wins[1]
    local done = arranged_cli[cli_sid]
    if done and done.win == cli_win and done.columns == vim.o.columns then
        return
    end
    -- 打开前的文件列必须仍然对应当前的这些文件窗口。
    local pre = pre_cli_layout
    if not pre or pre.columns ~= vim.o.columns or #pre.entries ~= #cols - 1 then
        return
    end
    local file_cols = {}
    for _, col in ipairs(cols) do
        if col ~= cli_col then
            file_cols[#file_cols + 1] = col
        end
    end
    for i, e in ipairs(pre.entries) do
        if e.cli or not column_has_win(file_cols[i], e.win) then
            return
        end
    end
    if cli_idx ~= #cols then
        pcall(vim.api.nvim_win_call, cli_win, function()
            vim.cmd.wincmd("L")
        end)
        cols = window_columns()
        cli_col = cols[#cols]
        if not cli_col or not column_has_win(cli_col, cli_win) then
            return
        end
    end
    local cached = sidekick_layout[cli_sid]
    local cli_w = cached and cli_width_for_current_columns(cached.width, cached.columns)
        or math.floor(vim.o.columns / 2)
    local seps = #cols - 1
    cli_w = math.max(20, math.min(cli_w, vim.o.columns - seps - #file_cols))
    local available = vim.o.columns - seps - cli_w
    local old_sum = 0
    for _, e in ipairs(pre.entries) do
        old_sum = old_sum + e.width
    end
    local widths = {}
    for i, e in ipairs(pre.entries) do
        widths[i] = math.max(1, math.floor(e.width * available / old_sum + 0.5))
    end
    widths[#cols] = cli_w
    arranged_cli[cli_sid] = { win = cli_win, columns = vim.o.columns }
    apply_widths(cols, widths)
    stable_layout = capture_resize_layout()
    resize_base = capture_tree_snapshot()
    resize_applied = nil
end

-- CLI 关闭后,把剩余文件列按关闭前的比例铺满整行。
-- 否则 equalalways 会把它们等宽化,下次打开 CLI 时比例就丢了。
local function restore_after_cli_close(closed_win)
    local saved = stable_layout
    if not saved then
        return
    end
    local closed_cli = false
    for _, e in ipairs(saved.entries) do
        if e.win == closed_win and e.cli then
            closed_cli = true
            break
        end
    end
    if not closed_cli then
        return
    end
    vim.schedule(function()
        local cols = window_columns()
        if #cols == 0 then
            return
        end
        local remaining = {}
        for _, e in ipairs(saved.entries) do
            if not e.cli and vim.api.nvim_win_is_valid(e.win) then
                remaining[#remaining + 1] = e
            end
        end
        if not layout_matches(cols, remaining) then
            return
        end
        local old_sum = 0
        for _, e in ipairs(remaining) do
            old_sum = old_sum + e.width
        end
        local available = vim.o.columns - (#cols - 1)
        local widths = {}
        for i, e in ipairs(remaining) do
            widths[i] = math.max(1, math.floor(e.width * available / old_sum + 0.5))
        end
        apply_widths(cols, widths)
        stable_layout = capture_resize_layout()
        pre_cli_layout = stable_layout
        resize_base = capture_tree_snapshot()
        resize_applied = nil
    end)
end

-- 用保存的完整布局重放所有列宽度,返回是否成功以及归一化后的列布局。
-- 新数据 entries 按列保存(带 windows);旧数据按窗口保存,这里按当前
-- 列结构把同一列里的窗口宽度合并,保证上下分屏不会多算分隔线。
local function replay_full_layout()
    local saved = sidekick_saved_layout
    if not saved or not saved.entries or #saved.entries == 0 then
        return false
    end
    local cols = window_columns()
    local widths = {}
    local normalized = { columns = vim.o.columns, entries = {} }
    local has_column_info = true
    for _, e in ipairs(saved.entries) do
        if e.windows == nil then
            has_column_info = false
            break
        end
    end
    if has_column_info then
        if #cols ~= #saved.entries then
            return false
        end
        for i, e in ipairs(saved.entries) do
            if (e.windows or 1) ~= #cols[i].wins or e.cli ~= column_is_cli(cols[i]) then
                return false
            end
            widths[i] = e.width
            normalized.entries[i] = { width = e.width, cli = e.cli, windows = e.windows }
        end
    else
        -- 旧数据:每个窗口一个 entry。同一列里的窗口宽度相同,取第一个即可。
        local flat = sorted_wins()
        if #saved.entries ~= #flat then
            return false
        end
        local idx = 0
        for i, col in ipairs(cols) do
            local first = nil
            for _, w in ipairs(col.wins) do
                idx = idx + 1
                local e = saved.entries[idx]
                if not e or e.cli ~= (vim.w[w].sidekick_cli ~= nil) then
                    return false
                end
                first = first or e
            end
            widths[i] = first.width
            normalized.entries[i] = {
                width = first.width,
                cli = column_is_cli(col),
                windows = #col.wins,
            }
        end
        if idx ~= #saved.entries then
            return false
        end
    end
    -- 先全部解锁,再从右往左锁宽(最左列吃掉剩余),保证总宽守恒、精确还原。
    for _, col in ipairs(cols) do
        for _, w in ipairs(col.wins) do
            vim.wo[w].winfixwidth = false
        end
    end
    apply_widths(cols, widths)
    -- 最终只让 CLI 窗口保持 winfixwidth,文件窗口保持可伸缩。
    for _, col in ipairs(cols) do
        for _, w in ipairs(col.wins) do
            vim.wo[w].winfixwidth = (vim.w[w].sidekick_cli ~= nil)
        end
    end
    return true, normalized
end

local function cache_sidekick_layout()
    cache_resize_base()
    -- 终端缩放尚未处理完(Vim 已经改了列数,但比例还没重放)时不要缓存:
    -- 此时看到的是 Vim 自己压缩过的宽度(可能把并列分屏挤到 1 列),
    -- 缓存它会让下一次缩放以错误的比例为基准。
    if stable_layout and stable_layout.columns ~= vim.o.columns then
        return
    end
    -- 只有 CLI 窗口在场时才刷新完整布局,这样 q 掉 CLI 后缓存仍保留最后一次含 CLI 的布局。
    local has_cli = false
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.w[w].sidekick_cli then
            has_cli = true
            break
        end
    end
    local layout = nil
    if has_cli then
        layout = capture_full_layout()
        if layout_is_clean(layout) then
            sidekick_full_layout = layout
        end
    else
        -- 没有 CLI 的稳定布局,CLI 打开时用它恢复文件窗口比例。
        local pre = capture_resize_layout()
        local ok = #pre.entries > 0
        for _, e in ipairs(pre.entries) do
            if e.width <= 1 then
                ok = false
                break
            end
        end
        if ok then
            pre_cli_layout = pre
        end
    end
    local captured = capture_resize_layout()
    if not (applied_layout and same_layout(captured, applied_layout)) then
        stable_layout = captured
        applied_layout = nil
    end
    -- 先整理新开的 CLI,再把最终宽度记进 sidekick_layout。否则会把
    -- equalalways 刚等宽化后的临时宽度当成「上次宽度」,下次打开沿用。
    arrange_cli_sidebar()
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
                    columns = vim.o.columns,
                }
            end
        end
    end
    cache_resize_base()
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
        -- WinNew 时 sidekick 还没写 w:sidekick_cli,且 equalalways 已经重排过,
        -- 立即缓存会把打开 CLI 前的文件布局覆盖掉;只等下一次调度后再缓存。
        if not (args.event == "WinNew") then
            cache_sidekick_layout()
        end
        vim.schedule(cache_sidekick_layout)
    end,
})

-- 新开上下分屏时恢复同列等高。equalalways=false 下 Vim 只把当前窗口
-- 一分为二,其余窗口高度保持不变;这里补回传统 split 的等高行为。
-- session 恢复期间跳过,避免覆盖 session 里保存的高度。session 是同步
-- source 的,调度回调执行时 SessionLoad 已经清空,所以必须在事件当下记录。
local function in_session_restore()
    if restoring_layout or vim.g.SessionLoad == 1 then
        return true
    end
    local AutoSession = package.loaded["auto-session"]
    return AutoSession ~= nil and AutoSession.restore_in_progress == true
end

vim.api.nvim_create_autocmd("WinNew", {
    group = vim.api.nvim_create_augroup("sidekick_layout_heights", { clear = true }),
    callback = function()
        if in_session_restore() then
            return
        end
        local win = vim.api.nvim_get_current_win()
        vim.schedule(function()
            equalize_column_heights(win)
        end)
    end,
})

-- 关闭窗口时 Vim 会把空出来的行数全给相邻窗口(如 14/14/14 关掉中间变成
-- 14/29),这里同样把剩余窗口重新等高。session 恢复/保存期间跳过。
vim.api.nvim_create_autocmd("WinClosed", {
    group = "sidekick_layout_heights",
    callback = function(args)
        if in_session_restore() or deleting_for_save then
            return
        end
        local win = tonumber(args.match)
        if not win or not vim.api.nvim_win_is_valid(win) then
            return
        end
        if vim.w[win].sidekick_cli then
            return
        end
        local col
        for _, c in ipairs(window_columns()) do
            if column_has_win(c, win) then
                col = c
                break
            end
        end
        if not col or column_is_cli(col) then
            return
        end
        local others = {}
        for _, w in ipairs(col.wins) do
            if w ~= win then
                others[#others + 1] = w
            end
        end
        if #others < 2 then
            return
        end
        vim.schedule(function()
            equalize_wins(others)
        end)
    end,
})

-- CLI 窗口关闭后恢复文件窗口比例;必须在关闭完成后重排。
vim.api.nvim_create_autocmd("WinClosed", {
    group = vim.api.nvim_create_augroup("sidekick_layout_close", { clear = true }),
    callback = function(args)
        local win = tonumber(args.match)
        if not win then
            return
        end
        -- 用户主动关掉 CLI(不是保存前清理)后,下次保存不要再用旧的 CLI 信息。
        if not deleting_for_save then
            local closed_cli = false
            pcall(function()
                closed_cli = vim.w[win].sidekick_cli ~= nil
            end)
            if closed_cli then
                sidekick_saved_for_exit = false
            end
        end
        for sid, info in pairs(arranged_cli) do
            if info.win == win then
                arranged_cli[sid] = nil
            end
        end
        restore_after_cli_close(win)
    end,
})

-- 终端窗口缩放:按缩放前缓存的比例缩放所有平铺窗口。
-- VimResized 触发时 Vim 自己的重排可能还没结束,此时 nvim_win_set_width
-- 会因布局暂时不自洽而失败(并列分屏被压到 1 列后改不回来),所以延迟一
-- 个事件循环再按缓存比例重放。缓存在此期间由 resize_pending 挡住。
vim.api.nvim_create_autocmd("VimResized", {
    group = vim.api.nvim_create_augroup("sidekick_layout_resize", { clear = true }),
    callback = function()
        resize_pending = true
        if resize_scheduled then
            return
        end
        resize_scheduled = true
        vim.schedule(function()
            resize_scheduled = false
            resize_tiled_windows()
        end)
    end,
})

-- 旧版本带 localoptions 的 session 可能保存了 dashboard 窗口的
-- number=false / relativenumber=false。恢复后普通文件窗口要重新打开行号,
-- 否则 dashboard 一退出,编辑区就没有行号了。
local function restore_editor_window_defaults()
    -- session 会连同 winsize 一起恢复 'winwidth'(默认 20),它会把当前窗口
    -- 强制撑到 20 列,终端缩小时破坏按比例缩放。宽度统一由本文件管理。
    vim.opt.winwidth = 1
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].buftype == "" then
            vim.wo[win].number = true
            vim.wo[win].relativenumber = true
            local hl = vim.wo[win].winhighlight
            if hl:find("SnacksDashboard", 1, true) then
                vim.wo[win].winhighlight = ""
            end
        end
    end
end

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
    -- 启动时固定显示 dashboard,不自动恢复上次会话;需要时用 <leader>sr 手动恢复。
    auto_restore = false,
    auto_restore_last_session = false,
    suppressed_dirs = { "~/", "~/Dev", "~/Documents", "~/Desktop", "~/Projects", "~/Downloads", "/" },

    -- Record the attached sidekick CLI sessions, then close their
    -- terminal buffers so `:mksession` doesn't save them as dead terminals.
    pre_save_cmds = {
        function()
            -- 启动后只看 dashboard 就退出时,不要把已有会话覆盖成空会话。
            -- 有普通文件 buffer(或未命名但已修改)时才继续保存。
            local has_file = false
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.bo[buf].buflisted and vim.bo[buf].buftype == "" then
                    if vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].modified then
                        has_file = true
                        break
                    end
                end
            end
            if not has_file then
                return false
            end

            -- terminal buffer 在第一次保存时已被删除,再次保存(例如保存后
            -- 直接退出)时直接复用上次记录的 CLI 信息。
            local has_cli_window = false
            for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                if vim.w[w].sidekick_cli then
                    has_cli_window = true
                    break
                end
            end
            if sidekick_saved_for_exit and not has_cli_window then
                return
            end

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
                        sidekick_layout[s.id] = { width = width, rightmost = rightmost, columns = vim.o.columns }
                    else
                        local cached = sidekick_layout[s.id]
                        if cached then
                            width = scale_width(cached.width, cached.columns)
                            rightmost = cached.rightmost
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
                    -- 已 q 掉 CLI:用最后一次含 CLI 的缓存,但按当前列数换算。
                    sidekick_saved_layout = layout_for_current_columns(sidekick_full_layout)
                end
            end
            deleting_for_save = true
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.bo[buf].filetype == "sidekick_terminal" then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
            end
            deleting_for_save = false
            sidekick_saved_for_exit = true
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
        return vim.json.encode({
            sidekick = sidekick_restore,
            layout = sidekick_saved_layout,
            columns = vim.o.columns,
        })
    end,
    restore_extra_data = function(_, data)
        local ok, decoded = pcall(vim.json.decode, data)
        sidekick_restore = (ok and decoded and decoded.sidekick) or {}
        local layout = ok and decoded and decoded.layout or nil
        if layout and not layout.entries then
            -- 兼容旧数据:旧版 layout 是裸数组,没有 columns 字段。
            layout = { columns = 0, entries = layout }
        end
        sidekick_saved_layout = layout
        sidekick_saved_columns = (ok and decoded and decoded.columns) or (layout and layout.columns) or nil
    end,
    -- Re-attach the CLI sessions after the session is fully restored.
    post_restore_cmds = {
        restore_editor_window_defaults,
        function()
            if #sidekick_restore == 0 then
                return
            end
            local ok, Session = pcall(require, "sidekick.cli.session")
            if not ok then
                return
            end
            local saved_columns = sidekick_saved_columns
                or (sidekick_saved_layout and sidekick_saved_layout.columns)
                or 0
            -- 旧数据没有 columns,layout_for_current_columns 会让过窄的 CLI
            -- 回退到半屏,避免恢复成贴在最右边的窄条。
            sidekick_saved_layout = layout_for_current_columns(sidekick_saved_layout)
            restoring_layout = true
            vim.schedule(function()
                Session.setup()
                local cli_wins = {}
                for _, info in ipairs(sidekick_restore) do
                    local s = Session.attach(Session.new({ tool = info.tool, cwd = info.cwd, backend = info.backend }))
                    local win = s and s.win
                    if win and vim.api.nvim_win_is_valid(win) then
                        -- 固定到最右全高(侧栏布局);宽度交给最后的统一重放。
                        local width = info.width or math.floor(vim.o.columns / 2)
                        width = cli_width_for_current_columns(width, saved_columns)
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
                -- 统一重放完整布局(文件列+CLI 宽度)。数量/结构不匹配
                -- (如老数据、隐藏保存)时回退到只按 CLI 条目设宽。
                local replayed, normalized = replay_full_layout()
                if not replayed then
                    for _, e in ipairs(cli_wins) do
                        pcall(vim.api.nvim_win_set_width, e.win, e.width)
                        vim.wo[e.win].winfixwidth = true
                    end
                end
                stable_layout = capture_resize_layout()
                resize_base = capture_tree_snapshot()
                resize_applied = nil
                if replayed and normalized then
                    -- 重放后的文件宽度才是「打开 CLI 前」的期望比例。若仍用 session
                    -- 里无 CLI 的宽度,后续 WinResized 触发自动排列会把文件窗口再按
                    -- 49/24/117 缩放,覆盖刚恢复的 49/24/20。
                    local cols = window_columns()
                    local pre_entries = {}
                    for i, e in ipairs(normalized.entries) do
                        local col = cols[i]
                        if not e.cli and col then
                            pre_entries[#pre_entries + 1] = {
                                win = col.wins[1],
                                width = e.width,
                                cli = false,
                                windows = #col.wins,
                            }
                        end
                    end
                    pre_cli_layout = { columns = vim.o.columns, entries = pre_entries }
                    -- 标记已排列,避免 attach 末尾迟到的 WinNew/WinResized 再排一次。
                    for _, col in ipairs(cols) do
                        for _, w in ipairs(col.wins) do
                            local sid = vim.w[w].sidekick_session_id
                            if sid and vim.w[w].sidekick_cli then
                                arranged_cli[sid] = { win = w, columns = vim.o.columns }
                            end
                        end
                    end
                end
                -- 等本次 attach 触发的 WinNew/WinResized 缓存回调跑完再允许自动排列。
                vim.schedule(function()
                    restoring_layout = false
                end)
            end)
        end,
    },
})
vim.keymap.set("n", "<leader>sf", ":AutoSession search<CR>", { desc = "Search session" })
vim.keymap.set("n", "<leader>ss", ":AutoSession save<CR>", { desc = "Save Session" })
vim.keymap.set("n", "<leader>st", ":AutoSession toggle<CR>", { desc = "Toggle autosave" })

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
