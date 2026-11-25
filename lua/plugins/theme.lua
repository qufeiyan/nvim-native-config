-- 主题
-- 每个主题可包含多个子配色（variant）：<leader>fC 选择，实时预览，Enter 应用并持久化。
vim.pack.add({
    { src = "https://github.com/olimorris/onedarkpro.nvim" },
    { src = "https://github.com/craftzdog/solarized-osaka.nvim" },
    { src = "https://github.com/ellisonleao/gruvbox.nvim" },
    { src = "https://github.com/Mofiqul/dracula.nvim" },
    { src = "https://github.com/catppuccin/nvim" },
    { src = "https://github.com/neanias/everforest-nvim" },
})

local M = {}

local state_file = vim.fn.stdpath("state") .. "/theme.json"
local default_theme = "gruvbox"
local default_variant = "dark"

---@class ThemeVariant
---@field key string            子配色标识（持久化用）
---@field label string          选择器显示名
---@field colorscheme? string   实际加载的 colorscheme，缺省与主题同名
---@field background? "dark"|"light"
---@field options? table<string, any>

---@class Theme
---@field name string           主题名（默认 colorscheme）
---@field label string          选择器显示名
---@field setup fun(variant: ThemeVariant)
---@field variants ThemeVariant[]

---@type Theme[]
local themes = {
    {
        name = "gruvbox",
        label = "Gruvbox",
        setup = function(variant)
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
                contrast = variant.options and variant.options.contrast or "", -- can be "hard", "soft" or empty string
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
        end,
        variants = {
            { key = "dark", label = "Dark", background = "dark", options = { contrast = "" } },
            { key = "dark-hard", label = "Dark Hard", background = "dark", options = { contrast = "hard" } },
            { key = "dark-soft", label = "Dark Soft", background = "dark", options = { contrast = "soft" } },
        },
    },
    {
        name = "solarized-osaka",
        label = "Solarized Osaka",
        setup = function()
            require("solarized-osaka").setup({
                transparent = true,
                styles = {
                    -- 浮动窗口（which-key / snacks.picker / noice 等）也透明
                    floats = "transparent",
                    sidebars = "transparent",
                },
                -- blink.cmp 的菜单/详情默认是实底，这里跟随透明主题一起放开；
                -- 选中行仍用 PmenuSel，保证光标位置可见。
                on_highlights = function(hl, c)
                    hl.BlinkCmpMenu = { fg = c.fg, bg = c.none }
                    hl.BlinkCmpMenuBorder = { fg = c.base02, bg = c.none }
                    hl.BlinkCmpMenuSelection = { link = "PmenuSel" }
                    hl.BlinkCmpLabelDetail = { fg = c.fg, bg = c.none }
                    hl.BlinkCmpLabelDescription = { fg = c.fg, bg = c.none }
                    hl.BlinkCmpSource = { fg = c.fg, bg = c.none }
                end,
            })
        end,
        variants = {
            { key = "dark", label = "Dark", background = "dark" },
        },
    },
    {
        name = "onedark",
        label = "One Dark",
        setup = function()
            require("onedarkpro").setup({
                options = {
                    transparency = true,
                    highlight_inactive_windows = true,
                },
                highlights = {
                    Comment = { italic = true, extend = true },
                    Directory = { bold = true },
                    ErrorMsg = { italic = true, bold = true },
                },
            })
        end,
        variants = {
            { key = "onedark", label = "Dark", background = "dark" },
            { key = "onedark_vivid", label = "Vivid", colorscheme = "onedark_vivid", background = "dark" },
            { key = "onedark_dark", label = "Darker", colorscheme = "onedark_dark", background = "dark" },
            { key = "vaporwave", label = "Vaporwave", colorscheme = "vaporwave", background = "dark" },
        },
    },
    {
        name = "dracula",
        label = "Dracula",
        setup = function()
            require("dracula").setup({
                transparent_bg = true,
                italic_comment = true,
                -- Dracula 默认只让 Normal 等少数分组透明，这里补齐浮动窗口和 blink。
                overrides = function(colors)
                    return {
                        NormalFloat = { fg = colors.fg, bg = "NONE" },
                        FloatBorder = { fg = colors.comment, bg = "NONE" },
                        FloatTitle = { fg = colors.cyan, bg = "NONE" },
                        Pmenu = { fg = colors.white, bg = "NONE" },
                        PmenuSel = { fg = colors.white, bg = colors.selection },
                        BlinkCmpMenu = { fg = colors.white, bg = "NONE" },
                        BlinkCmpMenuBorder = { fg = colors.comment, bg = "NONE" },
                        BlinkCmpMenuSelection = { link = "PmenuSel" },
                        BlinkCmpLabel = { fg = colors.white, bg = "NONE" },
                        BlinkCmpLabelDeprecated = { fg = colors.white, bg = "NONE" },
                        BlinkCmpLabelMatch = { fg = colors.cyan, bg = "NONE" },
                        BlinkCmpLabelDetail = { fg = colors.white, bg = "NONE" },
                        BlinkCmpLabelDescription = { fg = colors.white, bg = "NONE" },
                        BlinkCmpSource = { fg = colors.white, bg = "NONE" },
                        BlinkCmpKind = { fg = colors.white, bg = "NONE" },
                        BlinkCmpScrollBarGutter = { bg = "NONE" },
                        BlinkCmpScrollBarThumb = { bg = colors.selection },
                        MiniFilesNormal = { fg = colors.fg, bg = "NONE" },
                        MiniFilesBorder = { fg = colors.purple, bg = "NONE" },
                    }
                end,
            })
        end,
        variants = {
            { key = "dracula", label = "Classic", background = "dark" },
            { key = "dracula-soft", label = "Soft", colorscheme = "dracula-soft", background = "dark" },
        },
    },
    {
        name = "catppuccin",
        label = "Catppuccin",
        setup = function(variant)
            require("catppuccin").setup({
                flavour = variant.key,
                transparent_background = true,
                float = { transparent = true },
                term_colors = true,
            })
        end,
        variants = {
            { key = "mocha", label = "Mocha", background = "dark" },
            { key = "macchiato", label = "Macchiato", background = "dark" },
            { key = "frappe", label = "Frappé", background = "dark" },
        },
    },
    {
        name = "everforest",
        label = "Everforest",
        setup = function(variant)
            require("everforest").setup({
                -- soft / medium / hard 三种背景深度，由 variant.key 决定
                background = variant.key,
                -- 与其它主题保持一致：全透明，让 kitty 的背景透明透上来
                transparent_background_level = 2,
                italics = true,
                disable_italic_comments = false,
                sign_column_background = "none",
                ui_contrast = "low",
                dim_inactive_windows = false,
                diagnostic_text_highlight = false,
                diagnostic_virtual_text = "coloured",
                float_style = "dim",
                on_highlights = function(hl, palette)
                    local fg = palette.fg or palette.grey0
                    local border = palette.bg5 or palette.grey1

                    -- 弹窗 / 补全菜单去掉实底，跟随透明背景
                    hl.Pmenu = { link = "Normal" }
                    hl.NormalFloat = { fg = fg, bg = palette.none }
                    hl.FloatBorder = { fg = border, bg = palette.none }
                    hl.FloatTitle = { fg = palette.green, bg = palette.none }

                    hl.BlinkCmpMenu = { fg = fg, bg = palette.none }
                    hl.BlinkCmpMenuBorder = { fg = border, bg = palette.none }
                    hl.BlinkCmpMenuSelection = { link = "PmenuSel" }
                    hl.BlinkCmpLabelDetail = { fg = fg, bg = palette.none }
                    hl.BlinkCmpLabelDescription = { fg = palette.grey2, bg = palette.none }
                    hl.BlinkCmpSource = { fg = palette.grey1, bg = palette.none }

                    -- 内联诊断文字加斜体，跟正文区分（与 gruvbox 的处理一致）
                    hl.DiagnosticError = { fg = palette.red, italic = true }
                    hl.DiagnosticWarn = { fg = palette.yellow, italic = true }
                    hl.DiagnosticInfo = { fg = palette.blue }
                    hl.DiagnosticHint = { fg = palette.green }
                end,
            })
        end,
        variants = {
            { key = "soft", label = "Soft", background = "dark" },
            { key = "medium", label = "Medium", background = "dark" },
            { key = "hard", label = "Hard", background = "dark" },
        },
    },
}

---@param name string
---@return Theme?
local function find(name)
    for _, theme in ipairs(themes) do
        if theme.name == name then
            return theme
        end
    end
end

---@param theme Theme
---@param key string?
---@return ThemeVariant?
local function find_variant(theme, key)
    for _, variant in ipairs(theme.variants) do
        if variant.key == key then
            return variant
        end
    end
end

---@return { theme: string, variant: string }?
local function load_saved()
    local ok, lines = pcall(vim.fn.readfile, state_file)
    if not ok or #lines == 0 then
        return nil
    end
    local decoded_ok, data = pcall(vim.json.decode, table.concat(lines, "\n"))
    if not decoded_ok or type(data) ~= "table" then
        return nil
    end
    local theme = find(data.theme)
    if not theme then
        return nil
    end
    local variant = find_variant(theme, data.variant) or theme.variants[1]
    return { theme = theme.name, variant = variant.key }
end

---@param theme string
---@param variant string
local function save(theme, variant)
    local dir = vim.fn.fnamemodify(state_file, ":h")
    vim.fn.mkdir(dir, "p")
    local ok = pcall(vim.fn.writefile, { vim.json.encode({ theme = theme, variant = variant }) }, state_file)
    if not ok then
        vim.notify("主题保存失败: " .. state_file, vim.log.levels.WARN)
    end
end

local current = { theme = default_theme, variant = default_variant }

--- 应用主题子配色（不写磁盘）
---@param name string
---@param variant_key? string
---@return string theme
---@return string variant
function M.apply(name, variant_key)
    local theme = find(name) or assert(find(default_theme))
    local variant = find_variant(theme, variant_key) or theme.variants[1]

    theme.setup(variant)

    if variant.background and vim.o.background ~= variant.background then
        vim.o.background = variant.background
    end

    vim.cmd.colorscheme(variant.colorscheme or theme.name)

    current = { theme = theme.name, variant = variant.key }
    return theme.name, variant.key
end

--- 应用主题子配色并持久化
---@param name string
---@param variant_key? string
---@return string theme
---@return string variant
function M.set(name, variant_key)
    local theme, variant = M.apply(name, variant_key)
    save(theme, variant)
    return theme, variant
end

---@return string theme
---@return string variant
function M.current()
    return current.theme, current.variant
end

function M.pick()
    local saved = load_saved() or { theme = default_theme, variant = default_variant }
    local confirmed = false
    local items = {}
    for _, theme in ipairs(themes) do
        for _, variant in ipairs(theme.variants) do
            local colorscheme = variant.colorscheme or theme.name
            items[#items + 1] = {
                text = table.concat({ theme.label, variant.label, theme.name, colorscheme }, " "),
                label = theme.label .. " · " .. variant.label,
                theme = theme.name,
                variant = variant.key,
                colorscheme = colorscheme,
            }
        end
    end

    Snacks.picker.pick({
        source = "theme",
        title = "选择主题 / 子配色（Enter 保存，Esc 取消）",
        items = items,
        preview = "none",
        format = function(item)
            local is_saved = item.theme == saved.theme and item.variant == saved.variant
            return {
                { is_saved and "● " or "○ ", "Special" },
                { item.label, "SnacksPickerLabel" },
                { "  " .. item.colorscheme, "SnacksPickerComment" },
            }
        end,
        on_change = function(_, item)
            if item then
                M.apply(item.theme, item.variant)
            end
        end,
        confirm = function(picker, item)
            if item then
                confirmed = true
                M.set(item.theme, item.variant)
            end
            picker:close()
        end,
        on_close = function()
            -- 取消/关闭时回到已保存的主题
            if not confirmed then
                M.apply(saved.theme, saved.variant)
            end
        end,
    })
end

vim.keymap.set("n", "<leader>fC", function()
    M.pick()
end, { desc = "切换主题" })

--- 状态栏 / tab 栏 / winbar（dropbar 面包屑）统一去掉实底，跟随透明主题
-- MiniStatusline* 里的非模式分组在 solarized/dracula 中会写死实底，
-- 这里一并清掉；模式块（MiniStatuslineMode*）保留底色。
local bar_groups = {
    "StatusLine",
    "StatusLineNC",
    "StatusLineTerm",
    "StatusLineTermNC",
    "TabLine",
    "TabLineFill",
    "TabLineSel",
    "WinBar",
    "WinBarNC",
    "MiniStatuslineDevinfo",
    "MiniStatuslineFilename",
    "MiniStatuslineFileinfo",
    "MiniStatuslineInactive",
}

function M.apply_bars()
    for _, name in ipairs(bar_groups) do
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        if hl.bg then
            hl.bg = nil
            vim.api.nvim_set_hl(0, name, hl)
        end
    end
end

---@param fg integer
---@param bg integer
---@param alpha number
---@return integer
local function blend_color(fg, bg, alpha)
    local function channel(color, shift)
        return bit.band(bit.rshift(color, shift), 0xFF)
    end
    local function mix(shift)
        return math.floor(alpha * channel(fg, shift) + (1 - alpha) * channel(bg, shift) + 0.5)
    end
    return bit.bor(bit.lshift(mix(16), 16), bit.lshift(mix(8), 8), mix(0))
end

--- noice 的 LSP 进度条默认把「已完成」段链接到 Search（反色实底，很扎眼）。
--- 这里改成 Search 底色和 CursorLine 底色的淡混色，「未完成」段留透明，
--- 保留进度条形状但不再抢眼。
function M.apply_noice_progress()
    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local search = vim.api.nvim_get_hl(0, { name = "Search", link = false })
    local cursor = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
    local base = cursor.bg or normal.bg or (vim.o.background == "light" and 0xFFFFFF or 0x000000)

    -- Search 真正显示出来的底色：reverse 时 fg/bg 互换，所以实底是 fg；
    -- 否则就是 bg。gruvbox / solarized 都走 reverse。
    local done_src
    if search.reverse then
        done_src = search.fg or normal.fg
    else
        done_src = search.bg
    end
    done_src = done_src or base

    vim.api.nvim_set_hl(0, "NoiceFormatProgressDone", {
        fg = normal.fg,
        bg = blend_color(done_src, base, 0.25),
    })
    vim.api.nvim_set_hl(0, "NoiceFormatProgressTodo", {
        fg = normal.fg,
        bg = "NONE",
    })
end

-- 每次切换主题后重新去掉实底（plugins.statusline 的 MiniStatusline* 默认分组
-- 都是 default 链接，会跟随这里的 StatusLine/StatusLineNC 一起透明）
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("ThemeUIBars", { clear = true }),
    callback = function()
        M.apply_bars()
        M.apply_noice_progress()
    end,
})

-- 启动时恢复上次选择；没有记录或记录已失效时使用默认主题
local saved = load_saved() or { theme = default_theme, variant = default_variant }
M.apply(saved.theme, saved.variant)

return M
