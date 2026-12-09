-- @vue/typescript-plugin ships inside @vue/language-server. Prefer the copy
-- installed by Mason, then fall back to a global npm install.
local function vue_language_server_path()
    local mason_path = vim.fn.stdpath("data")
        .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
    if vim.uv.fs_stat(mason_path) then
        return mason_path
    end

    if vim.fn.executable("npm") == 1 then
        local npm_root = vim.trim(vim.fn.system({ "npm", "root", "-g" }))
        local global_path = npm_root .. "/@vue/language-server"
        if vim.v.shell_error == 0 and vim.uv.fs_stat(global_path) then
            return global_path
        end
    end
end

return {
    "neovim/nvim-lspconfig",
    event = "VeryLazy",
    dependencies = {
        "mason-org/mason.nvim",
        "mason-org/mason-lspconfig.nvim",
        "b0o/schemastore.nvim",
        {
            "nvimtools/none-ls.nvim",
            dependencies = { "nvimtools/none-ls-extras.nvim" },
        },
    },

    config = function()
        ----------------------------------------------------------------------
        -- Mason / mason-lspconfig
        ----------------------------------------------------------------------
        require("mason").setup({
            ui = { height = 0.8 },
        })

        -- Servers are installed by mason-tool-installer; we enable them ourselves
        require("mason-lspconfig").setup({
            automatic_enable = false,
        })

        local capabilities = require("cmp_nvim_lsp").default_capabilities()

        ----------------------------------------------------------------------
        -- LSP server configs (vim.lsp.config)
        ----------------------------------------------------------------------

        -- Go (gopls)
        vim.lsp.config("gopls", {
            capabilities = capabilities,
            settings = {
                gopls = {
                    completeUnimported = true,
                    usePlaceholders = true,
                    analyses = {
                        unusedparams = true,
                        shadow = true,
                        unusedwrite = true,
                        fieldalignment = true,
                        nilness = true,
                        unusedresult = true,
                        staticcheck = true,
                    },
                },
            },
        })

        -- Python (pyright)
        vim.lsp.config("pyright", {
            capabilities = capabilities,
            settings = {
                python = {
                    analysis = {
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        diagnosticMode = "workspace",
                    },
                },
            },
        })

        -- PHP (phpactor) – keep it for refactor tools, but disable LSP UI.
        vim.lsp.config("phpactor", {
            capabilities = capabilities,
            on_attach = function(client)
                local caps = client.server_capabilities
                caps.completionProvider = false
                caps.hoverProvider = false
                caps.implementationProvider = false
                caps.referencesProvider = false
                caps.renameProvider = false
                caps.selectionRangeProvider = false
                caps.signatureHelpProvider = false
                caps.typeDefinitionProvider = false
                caps.workspaceSymbolProvider = false
                caps.definitionProvider = false
                caps.documentHighlightProvider = false
                caps.documentSymbolProvider = false
                caps.documentFormattingProvider = false
                caps.documentRangeFormattingProvider = false
            end,
            init_options = {
                ["language_server_phpstan.enabled"] = false,
                ["language_server_psalm.enabled"] = false,
            },
            handlers = {
                ["textDocument/publishDiagnostics"] = function() end,
            },
        })

        -- Vue / vue_ls (formerly volar)
        vim.lsp.config("vue_ls", {
            capabilities = capabilities,
            on_attach = function(client)
                client.server_capabilities.documentFormattingProvider = false
                client.server_capabilities.documentRangeFormattingProvider =
                    false
            end,
        })

        -- TS/JS (ts_ls) with Vue typescript plugin
        local vue_plugin_location = vue_language_server_path()
        vim.lsp.config("ts_ls", {
            capabilities = capabilities,
            init_options = {
                plugins = vue_plugin_location
                        and {
                            {
                                name = "@vue/typescript-plugin",
                                location = vue_plugin_location,
                                languages = {
                                    "javascript",
                                    "typescript",
                                    "vue",
                                },
                            },
                        }
                    or {},
            },
            filetypes = {
                "javascript",
                "javascriptreact",
                "typescript",
                "typescriptreact",
                "vue",
            },
        })

        -- Tailwind CSS
        vim.lsp.config("tailwindcss", {
            capabilities = capabilities,
        })

        -- JSON (with schemastore)
        vim.lsp.config("jsonls", {
            capabilities = capabilities,
            settings = {
                json = {
                    schemas = require("schemastore").json.schemas(),
                },
            },
        })

        -- Bash (sh + zsh)
        vim.lsp.config("bashls", {
            capabilities = capabilities,
            filetypes = { "sh", "zsh" },
        })

        -- Lua
        vim.lsp.config("lua_ls", {
            capabilities = capabilities,
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = {
                        checkThirdParty = false,
                        library = {
                            "${3rd}/luv/library",
                            ---@diagnostic disable-next-line: deprecated
                            unpack(vim.api.nvim_get_runtime_file("", true)),
                        },
                    },
                },
            },
        })

        ----------------------------------------------------------------------
        -- Enable servers (Mason takes care of installing them)
        ----------------------------------------------------------------------
        local servers = {
            "gopls",
            "pyright",
            "phpactor",
            "vue_ls",
            "ts_ls",
            "tailwindcss",
            "jsonls",
            "bashls",
            "lua_ls",
        }

        local server_cmds = {
            gopls = "gopls",
            pyright = "pyright-langserver",
            phpactor = "phpactor",
            vue_ls = "vue-language-server",
            ts_ls = "typescript-language-server",
            tailwindcss = "tailwindcss-language-server",
            jsonls = "vscode-json-language-server",
            bashls = "bash-language-server",
            lua_ls = "lua-language-server",
        }

        for _, server in ipairs(servers) do
            local cmd = server_cmds[server]
            if cmd and vim.fn.executable(cmd) == 1 then
                vim.lsp.enable(server)
            end
        end

        ----------------------------------------------------------------------
        -- null-ls / none-ls (formatting, diagnostics)
        ----------------------------------------------------------------------
        local null_ls = require("null-ls")
        -- Formatting is owned by conform.nvim; none-ls only provides
        -- diagnostics, code actions and spelling completion.
        local sources = {
            null_ls.builtins.completion.spell,

            -- trailing spaces
            null_ls.builtins.diagnostics.trail_space.with({
                disabled_filetypes = { "neo-tree" },
            }),
        }

        if vim.fn.executable("eslint_d") == 1 then
            table.insert(sources, require("none-ls.code_actions.eslint_d"))
            table.insert(sources, require("none-ls.diagnostics.eslint_d"))
        end

        null_ls.setup({
            temp_dir = "/tmp",
            sources = sources,
        })

        ----------------------------------------------------------------------
        -- Keymaps, commands, diagnostics, signs
        ----------------------------------------------------------------------
        local map = vim.keymap.set

        -- Neovim 0.11+ provides grn (rename), gra (code action), gO (document
        -- symbols), grt (type definition), K (hover) and <C-w>d (diagnostic
        -- float). Only override the list-style ones to use Telescope.
        map(
            "n",
            "gd",
            "<cmd>Telescope lsp_definitions<CR>",
            { desc = "Go to definition" }
        )
        map(
            "n",
            "grr",
            "<cmd>Telescope lsp_references<CR>",
            { desc = "References" }
        )
        map(
            "n",
            "gri",
            "<cmd>Telescope lsp_implementations<CR>",
            { desc = "Implementations" }
        )
        map(
            "n",
            "<Leader>e",
            vim.diagnostic.open_float,
            { desc = "Show line diagnostics" }
        )
        map(
            "n",
            "<Leader>lr",
            "<cmd>LspRestart<CR>",
            { silent = true, desc = "Restart LSP" }
        )
        map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
        map("n", "<Leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })

        vim.api.nvim_create_user_command("Format", function()
            require("conform").format({ lsp_format = "fallback" })
        end, {})

        vim.diagnostic.config({
            virtual_text = false,
            float = { source = true },
            signs = {
                text = {
                    [vim.diagnostic.severity.ERROR] = "",
                    [vim.diagnostic.severity.WARN] = "",
                    [vim.diagnostic.severity.INFO] = "",
                    [vim.diagnostic.severity.HINT] = "",
                },
            },
        })
    end,
}
