return {
    "MeanderingProgrammer/render-markdown.nvim",
    lazy = true, -- loaded by after/ftplugin/markdown.lua
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-mini/mini.nvim",
    },
    opts = {
        completions = {
            lsp = { enabled = true },
        },
    },
}
