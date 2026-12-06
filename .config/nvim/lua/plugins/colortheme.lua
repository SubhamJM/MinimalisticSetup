-- 1. Install & Load all colorscheme packages
vim.pack.add({
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    { src = "https://github.com/ellisonleao/gruvbox.nvim", name = "gruvbox" },
    { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
    { src = "https://github.com/shaunsingh/nord.nvim", name = "nord" },
    { src = "https://github.com/navarasu/onedark.nvim", name = "onedark" },
    { src = "https://github.com/Mofiqul/dracula.nvim", name = "dracula" },
    { src = "https://github.com/neanias/everforest-nvim", name = "everforest" },
    { src = "https://github.com/loctvl842/monokai-pro.nvim", name = "monokai-pro" },
    { src = "https://github.com/Shatur/neovim-ayu", name = "neovim-ayu" },
    { src = "https://github.com/fxn/vim-monochrome", name = "vim-monochrome" },
})

local transparent = true
local THEME_STATE_FILE = vim.fn.expand("~/.config/sway/current-theme.json")

-- Preserve foreground/style attributes when clearing background for transparency
local function enforce_transparency()
    if not transparent then return end

    local static_groups = {
        "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn",
        "LineNr", "CursorLineNr", "FoldColumn", "Folded",
        "StatusLine", "StatusLineNC", "MsgArea", "WinSeparator", "VertSplit",
        "TabLine", "TabLineFill", "TabLineSel",
        "WinBar", "WinBarNC",
        "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer", "NeoTreeWinSeparator",
    }

    for _, group in ipairs(static_groups) do
        local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
        if ok and type(hl) == "table" and not vim.tbl_isempty(hl) then
            hl.bg = nil
            hl.ctermbg = nil
            vim.api.nvim_set_hl(0, group, hl)
        else
            vim.api.nvim_set_hl(0, group, { bg = "NONE", ctermbg = "NONE" })
        end
    end

    -- Dynamically clear background on all BufferLine, TabLine, and WinBar groups
    local all_hl = vim.api.nvim_get_hl(0, {})
    for name, hl in pairs(all_hl) do
        if name:match("^BufferLine") or name:match("^TabLine") or name:match("^WinBar") then
            if not hl.link then
                hl.bg = nil
                hl.ctermbg = nil
                vim.api.nvim_set_hl(0, name, hl)
            end
        end
    end
end

-- Hook into external colorscheme loads (scheduled after colorscheme finishes setting highlights)
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
        if vim.g.colors_name ~= "caelus" then
            vim.schedule(enforce_transparency)
        end
    end,
})

local function setup_theme_options()
    -- Catppuccin
    local has_catppuccin, catppuccin = pcall(require, "catppuccin")
    if has_catppuccin then
        catppuccin.setup({
            flavour = "mocha",
            transparent_background = transparent,
            term_colors = true,
            dim_inactive = { enabled = false },
            integrations = { treesitter = true, native_lsp = { enabled = true }, cmp = true, bufferline = false },
        })
    end

    -- Gruvbox
    local has_gruvbox, gruvbox = pcall(require, "gruvbox")
    if has_gruvbox then
        gruvbox.setup({
            transparent_mode = transparent,
            overrides = {
                TabLine = { bg = "NONE" },
                TabLineFill = { bg = "NONE" },
                TabLineSel = { bg = "NONE" },
                StatusLine = { bg = "NONE" },
                StatusLineNC = { bg = "NONE" },
            },
        })
    end

    -- Tokyonight
    local has_tokyo, tokyo = pcall(require, "tokyonight")
    if has_tokyo then
        tokyo.setup({
            transparent = transparent,
            styles = { sidebars = "transparent", floats = "transparent" },
            on_highlights = function(hl, _)
                hl.TabLine = { bg = "NONE" }
                hl.TabLineFill = { bg = "NONE" }
                hl.TabLineSel = { bg = "NONE" }
                hl.StatusLine = { bg = "NONE" }
                hl.StatusLineNC = { bg = "NONE" }
            end,
        })
    end

    -- Rose-pine
    local has_rose, rose = pcall(require, "rose-pine")
    if has_rose then
        rose.setup({ styles = { transparency = transparent } })
    end

    -- Everforest
    vim.g.everforest_transparent_background = transparent and 2 or 0
    vim.g.everforest_background = "hard"

    -- Monokai-Pro
    local has_monokai, monokai = pcall(require, "monokai-pro")
    if has_monokai then
        monokai.setup({ transparent_background = transparent })
    end

    -- Nord
    vim.g.nord_disable_background = transparent

    -- OneDark
    local has_onedark, onedark = pcall(require, "onedark")
    if has_onedark then
        onedark.setup({
            style = "dark",
            transparent = transparent,
        })
    end

    -- Dracula
    local has_dracula, dracula = pcall(require, "dracula")
    if has_dracula then
        dracula.setup({
            transparent_bg = transparent,
        })
    end
end

local function get_active_theme()
    -- Always prioritize the active system theme written by ~/.config/sway/themes.py
    if vim.fn.filereadable(THEME_STATE_FILE) == 1 then
        return "caelus"
    end

    local theme_file = vim.fn.expand("~/.local/state/nvim/active_colorscheme")
    if vim.fn.filereadable(theme_file) == 1 then
        local lines = vim.fn.readfile(theme_file)
        if #lines > 0 and lines[1] ~= "" then
            return vim.trim(lines[1])
        end
    end
    return "caelus"
end

local function get_caelus_palette()
    local pal = {
        bg_deep = "#0f0f0f",
        bg = "#141514",
        surface = "#1e1f1e",
        elevated = "#272a28",
        border = "#3b403c",
        on_accent = "#0f0f0f",
        fg = "#f4decd",
        fg_soft = "#d9cdb5",
        muted = "#a89f91",
        accent = "#ef934d",
        accent_bright = "#f4b585",
        accent_alt = "#b56b34",
        green = "#7ec97e",
        green_bright = "#a4daa4",
        blue = "#71b4d6",
        blue_bright = "#b0d4e8",
        magenta = "#e28dc6",
        magenta_bright = "#ebadd6",
        cyan = "#7ec9a3",
        cyan_bright = "#abd4bf",
        red = "#f16e65",
        red_bright = "#ef968f",
        yellow = "#ef934d",
        yellow_bright = "#f4b585",
    }
    if vim.fn.filereadable(THEME_STATE_FILE) == 1 then
        local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(THEME_STATE_FILE), "\n"))
        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                if type(v) == "string" and v:match("^#%x%x%x%x%x%x$") then
                    pal[k] = v
                end
            end
        end
    end
    return pal
end

local function get_caelus_lualine_theme()
    local p = get_caelus_palette()
    local bg = transparent and "NONE" or p.bg

    return {
        normal = {
            a = { fg = p.on_accent, bg = p.accent, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        insert = {
            a = { fg = p.on_accent, bg = p.green, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        visual = {
            a = { fg = p.on_accent, bg = p.magenta, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        replace = {
            a = { fg = p.on_accent, bg = p.red, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        command = {
            a = { fg = p.on_accent, bg = p.blue, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        terminal = {
            a = { fg = p.on_accent, bg = p.cyan, gui = "bold" },
            b = { fg = p.fg, bg = p.elevated },
            c = { fg = p.fg, bg = bg },
        },
        inactive = {
            a = { fg = p.muted, bg = p.surface },
            b = { fg = p.muted, bg = p.surface },
            c = { fg = p.muted, bg = bg },
        },
    }
end

local function set_hl_groups(groups)
    for name, spec in pairs(groups) do
        vim.api.nvim_set_hl(0, name, spec)
    end
end

local function apply_terminal_colors(p)
    local ansi = {
        [0] = p.surface,
        [1] = p.red,
        [2] = p.green,
        [3] = p.yellow,
        [4] = p.blue,
        [5] = p.magenta,
        [6] = p.cyan,
        [7] = p.fg_soft,
        [8] = p.border,
        [9] = p.red_bright,
        [10] = p.green_bright,
        [11] = p.yellow_bright,
        [12] = p.blue_bright,
        [13] = p.magenta_bright,
        [14] = p.cyan_bright,
        [15] = p.fg,
    }
    for idx, color in pairs(ansi) do
        vim.g["terminal_color_" .. idx] = color
    end
end

local function apply_custom_theme_highlights(theme)
    if theme == "caelus" then
        local p = get_caelus_palette()
        local bg_color = transparent and "NONE" or p.bg
        local float_bg = transparent and "NONE" or p.surface

        apply_terminal_colors(p)

        set_hl_groups({
            -- Base & UI
            Normal = { fg = p.fg, bg = bg_color },
            NormalNC = { fg = p.fg_soft, bg = bg_color },
            NormalFloat = { fg = p.fg, bg = float_bg },
            FloatBorder = { fg = p.accent, bg = float_bg },
            FloatTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            FloatFooter = { fg = p.muted, bg = float_bg },
            WinSeparator = { fg = p.border, bg = "NONE" },
            VertSplit = { fg = p.border, bg = "NONE" },
            Cursor = { fg = p.on_accent, bg = p.accent },
            lCursor = { fg = p.on_accent, bg = p.accent },
            CursorIM = { fg = p.on_accent, bg = p.accent },
            TermCursor = { fg = p.on_accent, bg = p.accent },
            CursorLine = { bg = p.surface },
            CursorColumn = { bg = p.surface },
            ColorColumn = { bg = p.surface },
            CursorLineNr = { fg = p.accent, bg = "NONE", bold = true },
            LineNr = { fg = p.muted, bg = "NONE" },
            SignColumn = { fg = p.muted, bg = "NONE" },
            FoldColumn = { fg = p.muted, bg = "NONE" },
            Folded = { fg = p.muted, bg = transparent and "NONE" or p.surface },
            EndOfBuffer = { fg = p.border, bg = "NONE" },
            NonText = { fg = p.border },
            Whitespace = { fg = p.border },
            SpecialKey = { fg = p.border },
            Conceal = { fg = p.muted },
            Visual = { bg = p.border },
            VisualNOS = { bg = p.border },
            Search = { fg = p.on_accent, bg = p.accent_bright },
            IncSearch = { fg = p.on_accent, bg = p.accent, bold = true },
            CurSearch = { fg = p.on_accent, bg = p.accent, bold = true },
            Substitute = { fg = p.on_accent, bg = p.red, bold = true },
            MatchParen = { fg = p.accent_bright, bg = p.elevated, bold = true },
            Pmenu = { fg = p.fg, bg = p.surface },
            PmenuSel = { fg = p.on_accent, bg = p.accent, bold = true },
            PmenuKind = { fg = p.accent_bright, bg = p.surface },
            PmenuKindSel = { fg = p.on_accent, bg = p.accent, bold = true },
            PmenuExtra = { fg = p.muted, bg = p.surface },
            PmenuExtraSel = { fg = p.on_accent, bg = p.accent },
            PmenuMatch = { fg = p.accent_bright, bold = true },
            PmenuMatchSel = { fg = p.on_accent, bg = p.accent, bold = true },
            PmenuSbar = { bg = p.elevated },
            PmenuThumb = { bg = p.accent },
            WildMenu = { fg = p.on_accent, bg = p.accent, bold = true },
            StatusLine = { fg = p.fg, bg = "NONE" },
            StatusLineNC = { fg = p.muted, bg = "NONE" },
            WinBar = { fg = p.fg_soft, bg = "NONE" },
            WinBarNC = { fg = p.muted, bg = "NONE" },
            TabLine = { fg = p.muted, bg = "NONE" },
            TabLineFill = { bg = "NONE" },
            TabLineSel = { fg = p.accent, bg = "NONE", bold = true },
            MsgArea = { fg = p.fg, bg = "NONE" },
            MsgSeparator = { fg = p.border, bg = "NONE" },
            ModeMsg = { fg = p.accent, bold = true },
            MoreMsg = { fg = p.green, bold = true },
            Question = { fg = p.cyan, bold = true },
            WarningMsg = { fg = p.yellow, bold = true },
            ErrorMsg = { fg = p.red, bold = true },
            QuickFixLine = { bg = p.elevated, bold = true },
            Title = { fg = p.accent, bold = true },
            Directory = { fg = p.accent },
            Underlined = { fg = p.blue, underline = true },

            -- Syntax
            Comment = { fg = p.muted, italic = true },
            SpecialComment = { fg = p.muted, italic = true, bold = true },
            Constant = { fg = p.accent_bright },
            String = { fg = p.green },
            Character = { fg = p.cyan },
            Number = { fg = p.accent_bright },
            Float = { fg = p.accent_bright },
            Boolean = { fg = p.accent, bold = true },
            Identifier = { fg = p.fg },
            Function = { fg = p.accent_bright, bold = true },
            Statement = { fg = p.accent, bold = true },
            Conditional = { fg = p.accent, bold = true },
            Repeat = { fg = p.accent, bold = true },
            Label = { fg = p.accent },
            Operator = { fg = p.fg_soft },
            Keyword = { fg = p.accent, bold = true },
            Exception = { fg = p.red, bold = true },
            PreProc = { fg = p.magenta },
            Include = { fg = p.magenta },
            Define = { fg = p.magenta },
            Macro = { fg = p.magenta },
            PreCondit = { fg = p.magenta },
            Type = { fg = p.blue },
            StorageClass = { fg = p.accent },
            Structure = { fg = p.blue },
            Typedef = { fg = p.blue },
            Special = { fg = p.cyan },
            SpecialChar = { fg = p.cyan_bright },
            Tag = { fg = p.accent },
            Delimiter = { fg = p.fg_soft },
            Debug = { fg = p.red },
            Ignore = { fg = p.muted },
            Error = { fg = p.red, bold = true },
            Todo = { fg = p.on_accent, bg = p.accent, bold = true },

            -- Treesitter captures
            ["@variable"] = { fg = p.fg },
            ["@variable.builtin"] = { fg = p.red },
            ["@variable.parameter"] = { fg = p.fg_soft },
            ["@variable.parameter.builtin"] = { fg = p.red },
            ["@variable.member"] = { fg = p.cyan },
            ["@property"] = { fg = p.cyan },
            ["@field"] = { fg = p.cyan },
            ["@constant"] = { fg = p.accent_bright },
            ["@constant.builtin"] = { fg = p.accent, bold = true },
            ["@constant.macro"] = { fg = p.magenta },
            ["@module"] = { fg = p.blue_bright },
            ["@module.builtin"] = { fg = p.blue_bright },
            ["@namespace"] = { fg = p.blue_bright },
            ["@label"] = { fg = p.accent },
            ["@string"] = { fg = p.green },
            ["@string.documentation"] = { fg = p.green_bright },
            ["@string.regexp"] = { fg = p.cyan },
            ["@string.escape"] = { fg = p.cyan_bright },
            ["@string.special"] = { fg = p.cyan },
            ["@string.special.url"] = { fg = p.blue, underline = true },
            ["@character"] = { fg = p.cyan },
            ["@character.special"] = { fg = p.cyan_bright },
            ["@boolean"] = { fg = p.accent, bold = true },
            ["@number"] = { fg = p.accent_bright },
            ["@number.float"] = { fg = p.accent_bright },
            ["@type"] = { fg = p.blue },
            ["@type.builtin"] = { fg = p.blue_bright },
            ["@type.definition"] = { fg = p.blue },
            ["@type.qualifier"] = { fg = p.accent },
            ["@attribute"] = { fg = p.magenta },
            ["@attribute.builtin"] = { fg = p.magenta },
            ["@function"] = { fg = p.accent_bright, bold = true },
            ["@function.builtin"] = { fg = p.accent },
            ["@function.call"] = { fg = p.accent_bright },
            ["@function.macro"] = { fg = p.magenta },
            ["@function.method"] = { fg = p.accent_bright, bold = true },
            ["@function.method.call"] = { fg = p.accent_bright },
            ["@constructor"] = { fg = p.blue },
            ["@operator"] = { fg = p.fg_soft },
            ["@keyword"] = { fg = p.accent, bold = true },
            ["@keyword.coroutine"] = { fg = p.accent, bold = true },
            ["@keyword.function"] = { fg = p.accent, bold = true },
            ["@keyword.operator"] = { fg = p.accent },
            ["@keyword.import"] = { fg = p.magenta },
            ["@keyword.type"] = { fg = p.accent, bold = true },
            ["@keyword.modifier"] = { fg = p.accent },
            ["@keyword.repeat"] = { fg = p.accent, bold = true },
            ["@keyword.return"] = { fg = p.accent, bold = true },
            ["@keyword.debug"] = { fg = p.red },
            ["@keyword.exception"] = { fg = p.red, bold = true },
            ["@keyword.conditional"] = { fg = p.accent, bold = true },
            ["@keyword.directive"] = { fg = p.magenta },
            ["@keyword.directive.define"] = { fg = p.magenta },
            ["@punctuation.delimiter"] = { fg = p.fg_soft },
            ["@punctuation.bracket"] = { fg = p.fg_soft },
            ["@punctuation.special"] = { fg = p.cyan },
            ["@comment"] = { fg = p.muted, italic = true },
            ["@comment.documentation"] = { fg = p.muted, italic = true },
            ["@comment.error"] = { fg = p.on_accent, bg = p.red, bold = true },
            ["@comment.warning"] = { fg = p.on_accent, bg = p.yellow, bold = true },
            ["@comment.todo"] = { fg = p.on_accent, bg = p.accent, bold = true },
            ["@comment.note"] = { fg = p.on_accent, bg = p.blue, bold = true },
            ["@markup.strong"] = { bold = true },
            ["@markup.italic"] = { italic = true },
            ["@markup.strikethrough"] = { strikethrough = true },
            ["@markup.underline"] = { underline = true },
            ["@markup.heading"] = { fg = p.accent, bold = true },
            ["@markup.heading.1"] = { fg = p.accent, bold = true },
            ["@markup.heading.2"] = { fg = p.accent_bright, bold = true },
            ["@markup.heading.3"] = { fg = p.blue, bold = true },
            ["@markup.heading.4"] = { fg = p.cyan, bold = true },
            ["@markup.quote"] = { fg = p.fg_soft, italic = true },
            ["@markup.math"] = { fg = p.cyan },
            ["@markup.link"] = { fg = p.blue },
            ["@markup.link.label"] = { fg = p.cyan },
            ["@markup.link.url"] = { fg = p.blue, underline = true },
            ["@markup.raw"] = { fg = p.green },
            ["@markup.list"] = { fg = p.accent },
            ["@markup.list.checked"] = { fg = p.green },
            ["@markup.list.unchecked"] = { fg = p.muted },
            ["@diff.plus"] = { fg = p.green },
            ["@diff.minus"] = { fg = p.red },
            ["@diff.delta"] = { fg = p.accent },
            ["@tag"] = { fg = p.accent },
            ["@tag.attribute"] = { fg = p.cyan },
            ["@tag.delimiter"] = { fg = p.fg_soft },

            -- LSP semantic tokens
            ["@lsp.type.class"] = { link = "@type" },
            ["@lsp.type.comment"] = { link = "@comment" },
            ["@lsp.type.decorator"] = { link = "@attribute" },
            ["@lsp.type.enum"] = { link = "@type" },
            ["@lsp.type.enumMember"] = { link = "@constant" },
            ["@lsp.type.function"] = { link = "@function" },
            ["@lsp.type.interface"] = { link = "@type" },
            ["@lsp.type.keyword"] = { link = "@keyword" },
            ["@lsp.type.macro"] = { link = "@constant.macro" },
            ["@lsp.type.method"] = { link = "@function.method" },
            ["@lsp.type.namespace"] = { link = "@module" },
            ["@lsp.type.number"] = { link = "@number" },
            ["@lsp.type.operator"] = { link = "@operator" },
            ["@lsp.type.parameter"] = { link = "@variable.parameter" },
            ["@lsp.type.property"] = { link = "@property" },
            ["@lsp.type.string"] = { link = "@string" },
            ["@lsp.type.struct"] = { link = "@type" },
            ["@lsp.type.type"] = { link = "@type" },
            ["@lsp.type.typeParameter"] = { link = "@type" },
            ["@lsp.type.variable"] = {},

            -- Diagnostics & LSP
            DiagnosticError = { fg = p.red },
            DiagnosticWarn = { fg = p.yellow },
            DiagnosticInfo = { fg = p.blue },
            DiagnosticHint = { fg = p.cyan },
            DiagnosticOk = { fg = p.green },
            DiagnosticVirtualTextError = { fg = p.red, bg = "NONE" },
            DiagnosticVirtualTextWarn = { fg = p.yellow, bg = "NONE" },
            DiagnosticVirtualTextInfo = { fg = p.blue, bg = "NONE" },
            DiagnosticVirtualTextHint = { fg = p.cyan, bg = "NONE" },
            DiagnosticVirtualTextOk = { fg = p.green, bg = "NONE" },
            DiagnosticUnderlineError = { undercurl = true, sp = p.red },
            DiagnosticUnderlineWarn = { undercurl = true, sp = p.yellow },
            DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue },
            DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan },
            DiagnosticUnderlineOk = { undercurl = true, sp = p.green },
            DiagnosticSignError = { fg = p.red, bg = "NONE" },
            DiagnosticSignWarn = { fg = p.yellow, bg = "NONE" },
            DiagnosticSignInfo = { fg = p.blue, bg = "NONE" },
            DiagnosticSignHint = { fg = p.cyan, bg = "NONE" },
            DiagnosticSignOk = { fg = p.green, bg = "NONE" },
            DiagnosticFloatingError = { fg = p.red },
            DiagnosticFloatingWarn = { fg = p.yellow },
            DiagnosticFloatingInfo = { fg = p.blue },
            DiagnosticFloatingHint = { fg = p.cyan },
            DiagnosticFloatingOk = { fg = p.green },
            LspReferenceText = { bg = p.elevated },
            LspReferenceRead = { bg = p.elevated },
            LspReferenceWrite = { bg = p.border },
            LspSignatureActiveParameter = { fg = p.accent_bright, bold = true, underline = true },
            LspInlayHint = { fg = p.muted, bg = "NONE", italic = true },

            -- Diff & Git
            Added = { fg = p.green },
            Changed = { fg = p.accent },
            Removed = { fg = p.red },
            DiffAdd = { fg = p.green, bg = p.surface },
            DiffChange = { fg = p.accent, bg = p.surface },
            DiffDelete = { fg = p.red, bg = p.surface },
            DiffText = { fg = p.accent_bright, bg = p.elevated, bold = true },

            -- Alpha dashboard
            AlphaHeader = { fg = p.accent, bold = true },
            AlphaButtons = { fg = p.fg },
            AlphaShortcut = { fg = p.accent_bright, bold = true },
            AlphaFooter = { fg = p.muted, italic = true },

            -- Telescope
            TelescopeNormal = { fg = p.fg, bg = float_bg },
            TelescopeBorder = { fg = p.accent, bg = float_bg },
            TelescopePromptNormal = { fg = p.fg, bg = float_bg },
            TelescopePromptBorder = { fg = p.accent, bg = float_bg },
            TelescopePromptTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            TelescopePromptPrefix = { fg = p.accent, bold = true },
            TelescopePromptCounter = { fg = p.muted },
            TelescopeResultsNormal = { fg = p.fg_soft, bg = float_bg },
            TelescopeResultsBorder = { fg = p.border, bg = float_bg },
            TelescopeResultsTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            TelescopePreviewNormal = { fg = p.fg, bg = float_bg },
            TelescopePreviewBorder = { fg = p.border, bg = float_bg },
            TelescopePreviewTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            TelescopeTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            TelescopeSelection = { fg = p.fg, bg = p.elevated, bold = true },
            TelescopeSelectionCaret = { fg = p.accent, bg = p.elevated },
            TelescopeMatching = { fg = p.accent_bright, bold = true },

            -- Neo-tree
            NeoTreeNormal = { fg = p.fg_soft, bg = bg_color },
            NeoTreeNormalNC = { fg = p.fg_soft, bg = bg_color },
            NeoTreeEndOfBuffer = { fg = p.border, bg = bg_color },
            NeoTreeWinSeparator = { fg = p.border, bg = "NONE" },
            NeoTreeCursorLine = { bg = p.surface },
            NeoTreeFloatBorder = { fg = p.accent, bg = float_bg },
            NeoTreeFloatTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            NeoTreeTitleBar = { fg = p.on_accent, bg = p.accent, bold = true },
            NeoTreeRootName = { fg = p.accent_bright, bold = true },
            NeoTreeDirectoryName = { fg = p.accent },
            NeoTreeDirectoryIcon = { fg = p.accent },
            NeoTreeFileName = { fg = p.fg_soft },
            NeoTreeFileNameOpened = { fg = p.fg, bold = true },
            NeoTreeFileIcon = { fg = p.fg_soft },
            NeoTreeIndentMarker = { fg = p.border },
            NeoTreeExpander = { fg = p.muted },
            NeoTreeDimText = { fg = p.muted },
            NeoTreeSymbolicLinkTarget = { fg = p.cyan },
            NeoTreeFilterTerm = { fg = p.accent_bright, bold = true },
            NeoTreeModified = { fg = p.accent },
            NeoTreeGitAdded = { fg = p.green },
            NeoTreeGitModified = { fg = p.accent },
            NeoTreeGitDeleted = { fg = p.red },
            NeoTreeGitRenamed = { fg = p.blue },
            NeoTreeGitUntracked = { fg = p.yellow },
            NeoTreeGitIgnored = { fg = p.muted },
            NeoTreeGitConflict = { fg = p.red_bright, bold = true },
            NeoTreeGitStaged = { fg = p.green_bright },
            NeoTreeGitUnstaged = { fg = p.accent },

            -- BufferLine
            BufferLineFill = { bg = "NONE" },
            BufferLineBackground = { fg = p.muted, bg = "NONE" },
            BufferLineBufferSelected = { fg = p.accent, bg = "NONE", bold = true },
            BufferLineBufferVisible = { fg = p.fg_soft, bg = "NONE" },
            BufferLineCloseButton = { fg = p.muted, bg = "NONE" },
            BufferLineCloseButtonVisible = { fg = p.fg_soft, bg = "NONE" },
            BufferLineCloseButtonSelected = { fg = p.accent, bg = "NONE" },
            BufferLineTab = { fg = p.muted, bg = "NONE" },
            BufferLineTabSelected = { fg = p.accent, bg = "NONE", bold = true },
            BufferLineTabClose = { fg = p.red, bg = "NONE" },
            BufferLineTabSeparator = { fg = p.border, bg = "NONE" },
            BufferLineTabSeparatorSelected = { fg = p.accent, bg = "NONE" },
            BufferLineSeparator = { fg = p.border, bg = "NONE" },
            BufferLineSeparatorSelected = { fg = p.accent, bg = "NONE" },
            BufferLineSeparatorVisible = { fg = p.border, bg = "NONE" },
            BufferLineModified = { fg = p.accent, bg = "NONE" },
            BufferLineModifiedVisible = { fg = p.accent_bright, bg = "NONE" },
            BufferLineModifiedSelected = { fg = p.accent, bg = "NONE" },
            BufferLineIndicatorSelected = { fg = "NONE", bg = "NONE" },
            BufferLineIndicatorVisible = { fg = "NONE", bg = "NONE" },
            BufferLineOffsetSeparator = { fg = p.border, bg = "NONE" },
            BufferLineDuplicate = { fg = p.muted, bg = "NONE", italic = true },
            BufferLineDuplicateSelected = { fg = p.accent_bright, bg = "NONE", italic = true },
            BufferLineDuplicateVisible = { fg = p.fg_soft, bg = "NONE", italic = true },
            BufferLinePick = { fg = p.accent_bright, bg = "NONE", bold = true },
            BufferLinePickSelected = { fg = p.accent, bg = "NONE", bold = true },
            BufferLinePickVisible = { fg = p.accent_bright, bg = "NONE", bold = true },
            BufferLineNumbers = { fg = p.muted, bg = "NONE" },
            BufferLineNumbersSelected = { fg = p.accent, bg = "NONE", bold = true },
            BufferLineNumbersVisible = { fg = p.fg_soft, bg = "NONE" },
            BufferLineTruncMarker = { fg = p.muted, bg = "NONE" },

            -- Blink.cmp
            BlinkCmpMenu = { fg = p.fg, bg = p.surface },
            BlinkCmpMenuBorder = { fg = p.accent, bg = p.surface },
            BlinkCmpMenuSelection = { fg = p.on_accent, bg = p.accent, bold = true },
            BlinkCmpScrollBarThumb = { bg = p.accent },
            BlinkCmpScrollBarGutter = { bg = p.elevated },
            BlinkCmpLabel = { fg = p.fg },
            BlinkCmpLabelDeprecated = { fg = p.muted, strikethrough = true },
            BlinkCmpLabelMatch = { fg = p.accent_bright, bold = true },
            BlinkCmpLabelDetail = { fg = p.muted },
            BlinkCmpLabelDescription = { fg = p.muted },
            BlinkCmpKind = { fg = p.accent },
            BlinkCmpKindFunction = { fg = p.accent_bright },
            BlinkCmpKindMethod = { fg = p.accent_bright },
            BlinkCmpKindConstructor = { fg = p.blue },
            BlinkCmpKindClass = { fg = p.blue },
            BlinkCmpKindInterface = { fg = p.blue },
            BlinkCmpKindStruct = { fg = p.blue },
            BlinkCmpKindModule = { fg = p.blue_bright },
            BlinkCmpKindVariable = { fg = p.fg },
            BlinkCmpKindField = { fg = p.cyan },
            BlinkCmpKindProperty = { fg = p.cyan },
            BlinkCmpKindKeyword = { fg = p.accent },
            BlinkCmpKindSnippet = { fg = p.magenta },
            BlinkCmpKindText = { fg = p.fg_soft },
            BlinkCmpKindConstant = { fg = p.accent_bright },
            BlinkCmpDoc = { fg = p.fg, bg = p.surface },
            BlinkCmpDocBorder = { fg = p.accent, bg = p.surface },
            BlinkCmpDocSeparator = { fg = p.border, bg = p.surface },
            BlinkCmpSignatureHelp = { fg = p.fg, bg = p.surface },
            BlinkCmpSignatureHelpBorder = { fg = p.accent, bg = p.surface },
            BlinkCmpSignatureHelpActiveParameter = { fg = p.accent_bright, bold = true },
            BlinkCmpGhostText = { fg = p.muted, italic = true },

            -- Which-Key & Copilot
            WhichKey = { fg = p.accent_bright, bold = true },
            WhichKeyGroup = { fg = p.accent },
            WhichKeyDesc = { fg = p.fg },
            WhichKeySeparator = { fg = p.muted },
            WhichKeyValue = { fg = p.fg_soft },
            WhichKeyNormal = { fg = p.fg, bg = float_bg },
            WhichKeyBorder = { fg = p.accent, bg = float_bg },
            WhichKeyTitle = { fg = p.accent_bright, bg = float_bg, bold = true },
            CopilotSuggestion = { fg = p.muted, italic = true },
            CopilotAnnotation = { fg = p.muted, italic = true },
        })
    elseif theme == "e-ink" then
        local bg_color = transparent and "NONE" or "#121212"
        local fg_main = "#f5f5f5"
        local fg_muted = "#757575"
        local fg_dim = "#9e9e9e"

        set_hl_groups({
            Normal = { fg = fg_main, bg = bg_color },
            NormalFloat = { fg = fg_main, bg = bg_color },
            Comment = { fg = fg_muted, italic = true },
            Constant = { fg = fg_main, bold = true },
            String = { fg = fg_dim },
            Character = { fg = fg_dim },
            Identifier = { fg = fg_main },
            Function = { fg = fg_main, bold = true },
            Statement = { fg = fg_main, bold = true },
            Operator = { fg = fg_muted },
            Keyword = { fg = fg_main, bold = true },
            PreProc = { fg = fg_dim },
            Type = { fg = fg_main, bold = true },
            Special = { fg = fg_main },
            LineNr = { fg = fg_muted },
            CursorLineNr = { fg = fg_main, bold = true },
            StatusLine = { fg = fg_main, bg = "NONE" },
            Visual = { bg = "#383838" },
        })
    elseif theme == "emerald" then
        set_hl_groups({
            Function = { fg = "#10b981", bold = true },
            Keyword = { fg = "#5cd9b2", bold = true },
            Type = { fg = "#84cbb9", bold = true },
            String = { fg = "#10b981" },
            Comment = { fg = "#4e7d6f", italic = true },
        })
    end
end

function _G.apply_active_theme_highlights()
    local current_theme = get_active_theme()
    if current_theme == "caelus" or current_theme == "e-ink" or current_theme == "emerald" then
        apply_custom_theme_highlights(current_theme)
    end
end

function _G.reload_active_theme()
    setup_theme_options()
    local current_theme = get_active_theme()

    if current_theme == "caelus" then
        _G.caelus_lualine_theme = get_caelus_lualine_theme()
        vim.o.background = "dark"
        vim.cmd("hi clear")
        if vim.fn.exists("syntax_on") == 1 then
            vim.cmd("syntax reset")
        end
        vim.g.colors_name = "caelus"
        apply_custom_theme_highlights("caelus")
    elseif current_theme == "e-ink" then
        _G.caelus_lualine_theme = nil
        pcall(vim.cmd.colorscheme, "monochrome")
        apply_custom_theme_highlights("e-ink")
        enforce_transparency()
    elseif current_theme == "emerald" then
        _G.caelus_lualine_theme = nil
        pcall(vim.cmd.colorscheme, "everforest")
        apply_custom_theme_highlights("emerald")
        enforce_transparency()
    else
        _G.caelus_lualine_theme = nil
        local ok, _ = pcall(vim.cmd.colorscheme, current_theme)
        if not ok then
            pcall(vim.cmd.colorscheme, "catppuccin-mocha")
        end
        enforce_transparency()
    end

    -- Re-link lualine to match new colors
    local has_lualine, lualine = pcall(require, "lualine")
    if has_lualine then
        lualine.setup({ options = { theme = _G.caelus_lualine_theme or "auto" } })
    end

    pcall(vim.cmd, "redrawstatus!")
    pcall(vim.cmd, "redrawtabline")
end

-- Apply on startup and re-apply after all plugins finish loading
_G.reload_active_theme()

vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        _G.apply_active_theme_highlights()
        pcall(vim.cmd, "redrawstatus!")
        pcall(vim.cmd, "redrawtabline")
    end,
})

-- Live reload via SIGUSR1
vim.api.nvim_create_autocmd("Signal", {
    pattern = "SIGUSR1",
    callback = function()
        _G.reload_active_theme()
    end,
})

vim.api.nvim_create_user_command("ReloadTheme", _G.reload_active_theme, {})
