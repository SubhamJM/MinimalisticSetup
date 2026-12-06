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

-- Function to aggressively clear top/bottom bars, window bars, and fill areas
local function enforce_transparency()
    if not transparent then return end

    -- Static global UI groups including winbar and tabline
    local static_groups = {
        "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn",
        "LineNr", "CursorLineNr", "FoldColumn", "Folded",
        "StatusLine", "StatusLineNC", "MsgArea", "WinSeparator", "VertSplit",
        "TabLine", "TabLineFill", "TabLineSel",
        "WinBar", "WinBarNC",
    }

    for _, group in ipairs(static_groups) do
        vim.api.nvim_set_hl(0, group, { bg = "NONE", ctermbg = "NONE" })
    end

    -- Dynamically catch all BufferLine, TabLine, and WinBar highlight groups
    local all_hl = vim.api.nvim_get_hl(0, {})
    for name, hl in pairs(all_hl) do
        if name:match("^BufferLine") or name:match("^TabLine") or name:match("^WinBar") then
            local new_hl = vim.tbl_extend("force", hl, { bg = "NONE", ctermbg = "NONE" })
            vim.api.nvim_set_hl(0, name, new_hl)
        end
    end
end

-- Hook into every colorscheme load event (scheduled to run after colorscheme finishes setting highlights)
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
        vim.schedule(enforce_transparency)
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
        fg = "#f4decd",
        fg_soft = "#d9cdb5",
        muted = "#8f8679",
        on_accent = "#0f0f0f",
        accent = "#ef934d",
        accent_bright = "#f4b585",
        green = "#7ec97e",
        cyan = "#7ec9a3",
        blue = "#71b4d6",
        magenta = "#e28dc6",
        red = "#f16e65",
    }
    local state_file = vim.fn.expand("~/.config/sway/current-theme.json")
    if vim.fn.filereadable(state_file) == 1 then
        local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(state_file), "\n"))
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
        inactive = {
            a = { fg = p.muted, bg = p.surface },
            b = { fg = p.muted, bg = p.surface },
            c = { fg = p.muted, bg = bg },
        },
    }
end

local function apply_custom_theme_highlights(theme)
    if theme == "caelus" then
        local p = get_caelus_palette()
        local bg_color = transparent and "NONE" or p.bg
        local surface = p.surface
        local elevated = p.elevated
        local border = p.border
        local fg = p.fg
        local fg_soft = p.fg_soft
        local muted = p.muted
        local orange = p.accent
        local orange_bright = p.accent_bright
        local on_accent = p.on_accent
        local green = p.green
        local cyan = p.cyan
        local blue = p.blue
        local magenta = p.magenta
        local red = p.red

        -- Base & UI
        vim.api.nvim_set_hl(0, "Normal", { fg = fg, bg = bg_color })
        vim.api.nvim_set_hl(0, "NormalNC", { fg = fg_soft, bg = bg_color })
        vim.api.nvim_set_hl(0, "NormalFloat", { fg = fg, bg = transparent and "NONE" or surface })
        vim.api.nvim_set_hl(0, "FloatBorder", { fg = orange, bg = transparent and "NONE" or surface })
        vim.api.nvim_set_hl(0, "FloatTitle", { fg = orange_bright, bg = transparent and "NONE" or surface, bold = true })
        vim.api.nvim_set_hl(0, "WinSeparator", { fg = border, bg = "NONE" })
        vim.api.nvim_set_hl(0, "VertSplit", { fg = border, bg = "NONE" })
        vim.api.nvim_set_hl(0, "CursorLine", { bg = surface })
        vim.api.nvim_set_hl(0, "CursorLineNr", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "LineNr", { fg = muted })
        vim.api.nvim_set_hl(0, "Visual", { bg = border })
        vim.api.nvim_set_hl(0, "Search", { fg = on_accent, bg = orange_bright })
        vim.api.nvim_set_hl(0, "IncSearch", { fg = on_accent, bg = orange, bold = true })
        vim.api.nvim_set_hl(0, "MatchParen", { fg = orange_bright, bg = elevated, bold = true })
        vim.api.nvim_set_hl(0, "Pmenu", { fg = fg, bg = surface })
        vim.api.nvim_set_hl(0, "PmenuSel", { fg = on_accent, bg = orange, bold = true })
        vim.api.nvim_set_hl(0, "PmenuSbar", { bg = elevated })
        vim.api.nvim_set_hl(0, "PmenuThumb", { bg = orange })
        vim.api.nvim_set_hl(0, "Title", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "Directory", { fg = orange })

        -- Syntax
        vim.api.nvim_set_hl(0, "Comment", { fg = muted, italic = true })
        vim.api.nvim_set_hl(0, "Constant", { fg = orange_bright })
        vim.api.nvim_set_hl(0, "Number", { fg = orange_bright })
        vim.api.nvim_set_hl(0, "Boolean", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "String", { fg = green })
        vim.api.nvim_set_hl(0, "Character", { fg = cyan })
        vim.api.nvim_set_hl(0, "Identifier", { fg = fg })
        vim.api.nvim_set_hl(0, "Function", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "Statement", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "Conditional", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "Repeat", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "Keyword", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "Operator", { fg = fg_soft })
        vim.api.nvim_set_hl(0, "PreProc", { fg = magenta })
        vim.api.nvim_set_hl(0, "Type", { fg = blue })
        vim.api.nvim_set_hl(0, "Special", { fg = cyan })
        vim.api.nvim_set_hl(0, "Delimiter", { fg = fg_soft })
        vim.api.nvim_set_hl(0, "Error", { fg = red, bold = true })
        vim.api.nvim_set_hl(0, "Todo", { fg = on_accent, bg = orange, bold = true })

        -- Treesitter links
        vim.api.nvim_set_hl(0, "@variable", { fg = fg })
        vim.api.nvim_set_hl(0, "@variable.parameter", { fg = fg_soft })
        vim.api.nvim_set_hl(0, "@property", { fg = cyan })
        vim.api.nvim_set_hl(0, "@field", { fg = cyan })
        vim.api.nvim_set_hl(0, "@function", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "@function.builtin", { fg = orange })
        vim.api.nvim_set_hl(0, "@keyword", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "@string", { fg = green })
        vim.api.nvim_set_hl(0, "@type", { fg = blue })
        vim.api.nvim_set_hl(0, "@constant", { fg = orange_bright })

        -- Diagnostics
        vim.api.nvim_set_hl(0, "DiagnosticError", { fg = red })
        vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = orange })
        vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = blue })
        vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = cyan })

        -- Alpha dashboard, Telescope & Neo-tree
        vim.api.nvim_set_hl(0, "AlphaHeader", { fg = orange, bold = true })
        vim.api.nvim_set_hl(0, "AlphaButtons", { fg = fg })
        vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "AlphaFooter", { fg = muted, italic = true })
        vim.api.nvim_set_hl(0, "TelescopeBorder", { fg = orange, bg = transparent and "NONE" or surface })
        vim.api.nvim_set_hl(0, "TelescopePromptBorder", { fg = orange, bg = transparent and "NONE" or surface })
        vim.api.nvim_set_hl(0, "TelescopeTitle", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "TelescopeSelection", { fg = fg, bg = elevated, bold = true })
        vim.api.nvim_set_hl(0, "TelescopeSelectionCaret", { fg = orange, bg = elevated })
        vim.api.nvim_set_hl(0, "TelescopeMatching", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryName", { fg = orange })
        vim.api.nvim_set_hl(0, "NeoTreeDirectoryIcon", { fg = orange })
        vim.api.nvim_set_hl(0, "NeoTreeRootName", { fg = orange_bright, bold = true })
        vim.api.nvim_set_hl(0, "NeoTreeGitModified", { fg = orange })
        vim.api.nvim_set_hl(0, "NeoTreeGitAdded", { fg = green })
        vim.api.nvim_set_hl(0, "NeoTreeGitDeleted", { fg = red })

        -- Bufferline dynamic colors
        vim.api.nvim_set_hl(0, "BufferLineBackground", { fg = muted, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineBufferSelected", { fg = orange, bg = "NONE", bold = true })
        vim.api.nvim_set_hl(0, "BufferLineBufferVisible", { fg = fg_soft, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineSeparator", { fg = border, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineSeparatorSelected", { fg = orange, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineSeparatorVisible", { fg = border, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineModified", { fg = orange, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineModifiedSelected", { fg = orange, bg = "NONE" })
        vim.api.nvim_set_hl(0, "BufferLineOffsetSeparator", { fg = border, bg = "NONE" })
    elseif theme == "e-ink" then
        local bg_color = transparent and "NONE" or "#121212"
        local fg_main = "#f5f5f5"
        local fg_muted = "#757575"
        local fg_dim = "#9e9e9e"

        vim.api.nvim_set_hl(0, "Normal", { fg = fg_main, bg = bg_color })
        vim.api.nvim_set_hl(0, "NormalFloat", { fg = fg_main, bg = bg_color })
        vim.api.nvim_set_hl(0, "Comment", { fg = fg_muted, italic = true })
        vim.api.nvim_set_hl(0, "Constant", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "String", { fg = fg_dim })
        vim.api.nvim_set_hl(0, "Character", { fg = fg_dim })
        vim.api.nvim_set_hl(0, "Identifier", { fg = fg_main })
        vim.api.nvim_set_hl(0, "Function", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "Statement", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "Operator", { fg = fg_muted })
        vim.api.nvim_set_hl(0, "Keyword", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "PreProc", { fg = fg_dim })
        vim.api.nvim_set_hl(0, "Type", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "Special", { fg = fg_main })
        vim.api.nvim_set_hl(0, "LineNr", { fg = fg_muted })
        vim.api.nvim_set_hl(0, "CursorLineNr", { fg = fg_main, bold = true })
        vim.api.nvim_set_hl(0, "StatusLine", { fg = fg_main, bg = "NONE" })
        vim.api.nvim_set_hl(0, "Visual", { bg = "#383838" })
    elseif theme == "emerald" then
        vim.api.nvim_set_hl(0, "Function", { fg = "#10b981", bold = true })
        vim.api.nvim_set_hl(0, "Keyword", { fg = "#5cd9b2", bold = true })
        vim.api.nvim_set_hl(0, "Type", { fg = "#84cbb9", bold = true })
        vim.api.nvim_set_hl(0, "String", { fg = "#10b981" })
        vim.api.nvim_set_hl(0, "Comment", { fg = "#4e7d6f", italic = true })
    end
end

function _G.reload_active_theme()
    setup_theme_options()
    local current_theme = get_active_theme()

    if current_theme == "caelus" then
        _G.caelus_lualine_theme = get_caelus_lualine_theme()
        pcall(vim.cmd.colorscheme, "catppuccin-mocha")
        apply_custom_theme_highlights("caelus")
    elseif current_theme == "e-ink" then
        _G.caelus_lualine_theme = nil
        pcall(vim.cmd.colorscheme, "monochrome")
        apply_custom_theme_highlights("e-ink")
    elseif current_theme == "emerald" then
        _G.caelus_lualine_theme = nil
        pcall(vim.cmd.colorscheme, "everforest")
        apply_custom_theme_highlights("emerald")
    else
        _G.caelus_lualine_theme = nil
        local ok, _ = pcall(vim.cmd.colorscheme, current_theme)
        if not ok then
            pcall(vim.cmd.colorscheme, "catppuccin-mocha")
        end
    end

    enforce_transparency()
    if current_theme == "caelus" then
        apply_custom_theme_highlights("caelus")
    end

    -- Re-link lualine to match new colors
    local has_lualine, lualine = pcall(require, "lualine")
    if has_lualine then
        lualine.setup({ options = { theme = _G.caelus_lualine_theme or "auto" } })
    end
end

-- Apply on startup
_G.reload_active_theme()

-- Live reload via SIGUSR1
vim.api.nvim_create_autocmd("Signal", {
    pattern = "SIGUSR1",
    callback = function()
        _G.reload_active_theme()
    end,
})

vim.api.nvim_create_user_command("ReloadTheme", _G.reload_active_theme, {})
