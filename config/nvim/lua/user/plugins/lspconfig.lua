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

local lspconfig = {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        "hrsh7th/cmp-nvim-lsp",
        {
            "mason-org/mason.nvim",
            cmd = {
                "Mason",
                "MasonInstall",
                "MasonUninstall",
                "MasonUpdate",
                "MasonLog",
            },
            opts = { ui = { height = 0.8 } },
        },
        {
            "nvimtools/none-ls.nvim",
            dependencies = { "nvimtools/none-ls-extras.nvim" },
        },
    },

    config = function()
        local capabilities = require("cmp_nvim_lsp").default_capabilities()

        ----------------------------------------------------------------------
        -- LSP server configs (vim.lsp.config)
        ----------------------------------------------------------------------

        -- Go (gopls)
        vim.lsp.config("gopls", {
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
            on_attach = function(client)
                client.server_capabilities.documentFormattingProvider = false
                client.server_capabilities.documentRangeFormattingProvider =
                    false
            end,
        })

        -- TS/JS (ts_ls) with Vue typescript plugin
        vim.lsp.config("ts_ls", {
            before_init = function(params)
                local location = vue_language_server_path()
                if location then
                    params.initializationOptions = params.initializationOptions
                        or {}
                    params.initializationOptions.plugins = {
                        {
                            name = "@vue/typescript-plugin",
                            location = location,
                            languages = { "javascript", "typescript", "vue" },
                        },
                    }
                end
            end,
            filetypes = {
                "javascript",
                "javascriptreact",
                "typescript",
                "typescriptreact",
                "vue",
            },
        })

        -- JSON (with schemastore)
        vim.lsp.config("jsonls", {
            settings = { json = {} },
            before_init = function(_, config)
                config.settings.json.schemas =
                    require("schemastore").json.schemas()
            end,
        })

        -- Bash (sh + zsh)
        vim.lsp.config("bashls", {
            filetypes = { "sh", "zsh" },
        })

        -- Lua
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = {
                        checkThirdParty = false,
                        library = {
                            "${3rd}/luv/library",
                            vim.env.VIMRUNTIME,
                        },
                    },
                },
            },
        })

        ----------------------------------------------------------------------
        -- Enable servers (Mason takes care of installing them)
        ----------------------------------------------------------------------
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

        for server, cmd in pairs(server_cmds) do
            local path = vim.fn.exepath(cmd)
            if path ~= "" then
                local config = { capabilities = capabilities }
                -- These upstream configs otherwise prefer node_modules/.bin.
                if
                    server == "ts_ls"
                    or server == "tailwindcss"
                    or server == "jsonls"
                then
                    config.cmd = { path, "--stdio" }
                end
                vim.lsp.config(server, config)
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

        local eslint = vim.fn.exepath("eslint_d")
        if eslint ~= "" then
            local opts = {
                dynamic_command = function(_, done)
                    done(eslint)
                end,
            }
            table.insert(
                sources,
                require("none-ls.code_actions.eslint_d").with(opts)
            )
            table.insert(
                sources,
                require("none-ls.diagnostics.eslint_d").with(opts)
            )
        end

        null_ls.setup({ sources = sources })

        -- Keep native gd and K in buffers without a language server.
        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup(
                "UserLspMaps",
                { clear = true }
            ),
            callback = function(event)
                local client = vim.lsp.get_client_by_id(event.data.client_id)
                if not client or client.name == "null-ls" then
                    return
                end
                local function map(lhs, rhs, desc)
                    vim.keymap.set(
                        "n",
                        lhs,
                        rhs,
                        { buffer = event.buf, desc = desc }
                    )
                end
                map(
                    "gd",
                    "<cmd>Telescope lsp_definitions<CR>",
                    "Go to definition"
                )
                map("grr", "<cmd>Telescope lsp_references<CR>", "References")
                map(
                    "gri",
                    "<cmd>Telescope lsp_implementations<CR>",
                    "Implementations"
                )
                map("<leader>la", vim.lsp.buf.code_action, "Code actions")
                map("<leader>ld", vim.lsp.buf.hover, "Documentation")
                map(
                    "<leader>li",
                    "<cmd>Telescope lsp_implementations<CR>",
                    "Implementations"
                )
                map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
                map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
                map(
                    "<leader>ls",
                    "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>",
                    "Workspace symbols"
                )
                map(
                    "<leader>lt",
                    vim.lsp.buf.type_definition,
                    "Type definition"
                )
            end,
        })
        local restart = vim.fn.exists(":lsp") == 2 and "<cmd>lsp restart<CR>"
            or "<cmd>LspRestart<CR>"
        vim.keymap.set("n", "<leader>lR", restart, { desc = "Restart LSP" })
        vim.keymap.set(
            "n",
            "<leader>e",
            vim.diagnostic.open_float,
            { desc = "Show line diagnostics" }
        )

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

return {
    lspconfig,
    { "b0o/schemastore.nvim", lazy = true },
}
