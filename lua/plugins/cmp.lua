return {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
        "rafamadriz/friendly-snippets",
        "bydlw98/blink-cmp-env",
        "Kaiser-Yang/blink-cmp-dictionary",
        "Kaiser-Yang/blink-cmp-git",
        "erooke/blink-cmp-latex",
    },
    opts = {
        keymap = {
            preset = "enter",
            ["<Tab>"] = { "select_next", "fallback" },
            ["<S-Tab>"] = { "select_prev", "fallback" },
            ["<C-u>"] = { "scroll_signature_up", "fallback" },
            ["<C-d>"] = { "scroll_signature_down", "fallback" },
        },
        appearance = {
            use_nvim_cmp_as_default = false,
            nerd_font_variant = "mono",
        },
        cmdline = {
            enabled = true,
            keymap = { preset = "cmdline" },
            completion = {
                list = { selection = { preselect = true, auto_insert = true } },
                ghost_text = { enabled = true },
            },
        },
        completion = {
            menu = {
                border = "rounded",
                draw = {
                    columns = { { "kind_icon" }, { "label", gap = 1 }, { "label_description" }, { "kind" } },
                },
            },
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 200,
                window = { border = "rounded" },
            },
        },
        signature = { enabled = true, window = { border = "rounded" } },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
            per_filetype = {
                gitcommit = { inherit_defaults = true, "git" },
                octo = { inherit_defaults = true, "git" },
                markdown = { inherit_defaults = true, "git", "latex", "dictionary" },
                tex = { inherit_defaults = true, "latex", "dictionary" },
                plaintex = { inherit_defaults = true, "latex", "dictionary" },
                text = { inherit_defaults = true, "dictionary" },
                sh = { inherit_defaults = true, "env" },
                bash = { inherit_defaults = true, "env" },
                zsh = { inherit_defaults = true, "env" },
            },
            providers = {
                lsp = { async = true },
                env = { name = "Env", module = "blink-cmp-env" },
                dictionary = {
                    module = "blink-cmp-dictionary",
                    name = "Dict",
                    min_keyword_length = 3,
                },
                git = { module = "blink-cmp-git", name = "Git" },
                latex = {
                    name = "Latex",
                    module = "blink-cmp-latex",
                    opts = { insert_command = false },
                },
            },
        },
        fuzzy = { implementation = "prefer_rust_with_warning" },
    },
    opts_extend = { "sources.default" },
}
