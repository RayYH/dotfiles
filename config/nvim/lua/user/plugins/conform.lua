return {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },

    config = function()
        local conform = require("conform")

        -- Common format options used in both on-save and keymap
        local format_opts = {
            lsp_format = "fallback",
            async = false,
            timeout_ms = 1000,
        }

        -- Filetypes that all use prettier
        local prettier_ft = {
            "javascript",
            "typescript",
            "javascriptreact",
            "typescriptreact",
            "svelte",
            "css",
            "html",
            "json",
            "markdown",
            "graphql",
            "liquid",
            "vue",
        }

        local eslint_configs = {
            "eslint.config.js",
            "eslint.config.mjs",
            "eslint.config.cjs",
            "eslint.config.ts",
            ".eslintrc",
            ".eslintrc.js",
            ".eslintrc.cjs",
            ".eslintrc.json",
            ".eslintrc.yml",
            ".eslintrc.yaml",
        }

        -- Filetypes that also get `eslint_d --fix` (only when eslint_d is
        -- installed and the project has an ESLint config)
        local eslint_ft = {
            "javascript",
            "typescript",
            "javascriptreact",
            "typescriptreact",
            "vue",
        }

        local formatters_by_ft = {
            cpp = { "clang-format" },
            yaml = { "yamlfmt" },
            lua = {
                "stylua",
                -- if you want a custom config:
                -- extra_args = { "--config-path", vim.fn.stdpath("config") .. "/.stylua.toml" },
            },
            sql = { "sleek" },
            python = { "black" },
            go = { "gofumpt", "goimports-reviser", "golines" },
            php = { "pint" },
        }

        for _, ft in ipairs(prettier_ft) do
            formatters_by_ft[ft] = { "prettier" }
        end

        for _, ft in ipairs(eslint_ft) do
            table.insert(formatters_by_ft[ft], "eslint_d")
        end

        conform.setup({
            formatters = {
                -- Only use Pint in projects that have it installed
                pint = {
                    condition = function(_, ctx)
                        local root = vim.fs.root(ctx.dirname, "composer.json")
                        return root ~= nil
                            and vim.uv.fs_stat(root .. "/vendor/bin/pint")
                                ~= nil
                    end,
                },
                eslint_d = {
                    condition = function(_, ctx)
                        return vim.fn.executable("eslint_d") == 1
                            and vim.fs.root(ctx.dirname, eslint_configs)
                                ~= nil
                    end,
                },
            },
            formatters_by_ft = formatters_by_ft,
            format_on_save = format_opts,
        })

        vim.keymap.set({ "n", "x" }, "<leader>mp", function()
            conform.format(format_opts)
        end, {
            desc = "Format file or range (in visual mode)",
            silent = true,
        })
    end,
}
