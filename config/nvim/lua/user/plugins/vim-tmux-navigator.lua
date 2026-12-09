return {
    "christoomey/vim-tmux-navigator",

    -- Define our own mappings so <C-\\> stays free for toggleterm
    init = function()
        vim.g.tmux_navigator_no_mappings = 1
    end,

    -- Load when you first use the navigator keymaps
    keys = {
        {
            "<C-h>",
            "<cmd>TmuxNavigateLeft<CR>",
            mode = { "n", "t" },
            desc = "Tmux navigate left",
        },
        {
            "<C-j>",
            "<cmd>TmuxNavigateDown<CR>",
            mode = { "n", "t" },
            desc = "Tmux navigate down",
        },
        {
            "<C-k>",
            "<cmd>TmuxNavigateUp<CR>",
            mode = { "n", "t" },
            desc = "Tmux navigate up",
        },
        {
            "<C-l>",
            "<cmd>TmuxNavigateRight<CR>",
            mode = { "n", "t" },
            desc = "Tmux navigate right",
        },
    },
}
