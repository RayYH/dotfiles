return {
    {
        "mason-org/mason-lspconfig.nvim",
        lazy = true,
        cmd = { "LspInstall", "LspUninstall" },
        dependencies = { "mason-org/mason.nvim" },
        opts = { automatic_enable = false },
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",

        dependencies = { "mason-org/mason.nvim" },
        cmd = {
            "MasonToolsInstall",
            "MasonToolsInstallSync",
            "MasonToolsUpdate",
            "MasonToolsUpdateSync",
            "MasonToolsClean",
        },

        opts = {
            ensure_installed = {
                -- LSP servers
                "bash-language-server",
                "gopls",
                "json-lsp",
                "lua-language-server",
                "phpactor",
                "pyright",
                "tailwindcss-language-server",
                "typescript-language-server",
                "vue-language-server",

                -- Formatters / linters / extras
                "black",
                "clang-format",
                "eslint_d",
                "gofumpt",
                "goimports-reviser",
                "golines",
                "pint",
                "prettier",
                "sleek",
                "stylua",
                "yamlfmt",

                -- Debuggers
                "delve",
            },

            auto_update = false,
            run_on_start = false,
            integrations = { ["mason-lspconfig"] = false },
        },
    },
}
