local function get_hl_hex(name, attr)
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = true })
    if ok and type(hl[attr]) == "number" then
        return string.format("#%06x", hl[attr])
    end
end

local cached_base

local function get_colors()
    local default = get_hl_hex("Special", "fg")
    local normal_bg = get_hl_hex("Normal", "bg") or get_hl_hex("StatusLine", "bg")
    if normal_bg then
        cached_base = normal_bg
    end
    local base = normal_bg or get_hl_hex("BufferLineFill", "bg") or cached_base or get_hl_hex("TabLineFill", "bg")

    return {
        base = base,
        default = default,
        hint = get_hl_hex("DiagnosticHint", "fg") or get_hl_hex("DiagnosticInfo", "fg") or default,
        warning = get_hl_hex("Keyword", "fg"),
        error = get_hl_hex("DiagnosticError", "fg") or get_hl_hex("ErrorMsg", "fg"),
    }
end

local function selected_bg(bufnr, c)
    local rank, bg = 5, c.default
    local map = {
        [vim.diagnostic.severity.ERROR] = c.error,
        [vim.diagnostic.severity.WARN] = c.warning,
        [vim.diagnostic.severity.HINT] = c.hint,
    }
    for _, d in ipairs(vim.diagnostic.get(bufnr)) do
        if map[d.severity] and d.severity < rank then
            rank, bg = d.severity, map[d.severity]
        end
    end
    return bg
end

local styled_selected = {
    BufferLineBufferSelected = { bold = true, italic = true },
    BufferLineDiagnosticSelected = { bold = true, italic = true },
    BufferLineHintSelected = { bold = true, italic = true },
    BufferLineHintDiagnosticSelected = { bold = true, italic = true },
    BufferLineInfoSelected = { bold = true, italic = true },
    BufferLineInfoDiagnosticSelected = { bold = true, italic = true },
    BufferLineWarningSelected = { bold = true, italic = true },
    BufferLineWarningDiagnosticSelected = { bold = true, italic = true },
    BufferLineErrorSelected = { bold = true, italic = true },
    BufferLineErrorDiagnosticSelected = { bold = true, italic = true },
    BufferLinePickSelected = { bold = true, italic = true },
    BufferLineNumbersSelected = { bold = true },
    BufferLineCloseButtonSelected = {},
    BufferLineModifiedSelected = {},
    BufferLineDuplicateSelected = { italic = true },
}

local function apply_selected_hl()
    local c = get_colors()
    local bg = selected_bg(vim.api.nvim_get_current_buf(), c)

    vim.api.nvim_set_hl(0, "BufferLineFill", { bg = c.base })
    vim.api.nvim_set_hl(0, "BufferLineIndicatorSelected", { fg = bg, bg = bg })
    vim.api.nvim_set_hl(0, "BufferLineSeparator", { fg = bg, bg = c.base })
    vim.api.nvim_set_hl(0, "BufferLineSeparatorVisible", { fg = bg, bg = c.base })
    vim.api.nvim_set_hl(0, "BufferLineSeparatorSelected", { fg = bg, bg = bg })
    vim.api.nvim_set_hl(0, "BufferLineTabSeparatorSelected", { fg = bg, bg = bg })

    for name, extra in pairs(styled_selected) do
        local hl = name == "BufferLineDuplicateSelected" and { bg = bg } or { fg = c.base, bg = bg }
        vim.api.nvim_set_hl(0, name, vim.tbl_extend("force", hl, extra))
    end

    for _, name in ipairs(vim.fn.getcompletion("BufferLineDevIcon*Selected", "highlight")) do
        vim.api.nvim_set_hl(0, name, { fg = c.base, bg = bg })
    end
end

local level_to_sev = {
    error = vim.diagnostic.severity.ERROR,
    warning = vim.diagnostic.severity.WARN,
    warn = vim.diagnostic.severity.WARN,
    hint = vim.diagnostic.severity.HINT,
}

return {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
        { "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", desc = "Toggle Pin" },
        { "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", desc = "Delete Non-Pinned Buffers" },
        { "<leader>br", "<Cmd>BufferLineCloseRight<CR>", desc = "Delete Buffers to the Right" },
        { "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", desc = "Delete Buffers to the Left" },
        { "<Tab>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
        { "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
        { "[B", "<cmd>BufferLineMovePrev<cr>", desc = "Move buffer prev" },
        { "]B", "<cmd>BufferLineMoveNext<cr>", desc = "Move buffer next" },
        { "<leader>bj", "<cmd>BufferLinePick<cr>", desc = "Pick Buffer" },
    },
    opts = function()
        local c = get_colors()
        return {
            highlights = { fill = { bg = c.base } },
            options = {
                themable = false,
                separator_style = { "", "" },
                color_icons = false,
                show_buffer_close_icons = true,
                tab_size = 1,
                max_name_length = 80,
                truncate_names = false,
                enforce_regular_tabs = false,
                indicator = { style = "none" },
                persist_buffer_sort = true,
                close_command = function(n)
                    Snacks.bufdelete(n)
                end,
                right_mouse_command = function(n)
                    Snacks.bufdelete(n)
                end,
                diagnostics = "nvim_lsp",
                always_show_bufferline = true,
                diagnostics_indicator = function(count, level)
                    local signs = (vim.diagnostic.config() or {}).signs
                    local text = type(signs) == "table" and signs.text or nil
                    if type(text) ~= "table" then
                        return tostring(count)
                    end
                    local sev = type(level) == "string" and level_to_sev[level:lower()] or vim.diagnostic.severity.INFO
                    local icon = text[sev or vim.diagnostic.severity.INFO]
                    return icon and (icon .. " " .. count) or tostring(count)
                end,
                offsets = {
                    {
                        filetype = "neo-tree",
                        text = " File Explorer",
                        highlight = "Directory",
                        text_align = "left",
                        separator = true,
                    },
                    { filetype = "snacks_layout_box" },
                },
            },
        }
    end,
    config = function(_, opts)
        require("bufferline").setup(opts)

        local function refresh()
            vim.schedule(function()
                pcall(vim.fn.nvim_bufferline)
                apply_selected_hl()
                pcall(vim.cmd.redrawtabline)
            end)
        end

        vim.api.nvim_create_autocmd(
            { "DiagnosticChanged", "ColorScheme", "BufEnter", "WinEnter", "BufWinEnter", "BufAdd", "BufDelete" },
            {
                group = vim.api.nvim_create_augroup("bufferline-selected-diagnostics", { clear = true }),
                callback = refresh,
            }
        )

        refresh()
    end,
}
