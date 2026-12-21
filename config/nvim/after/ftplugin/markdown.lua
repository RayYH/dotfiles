local opt = vim.opt_local

opt.conceallevel = 2
opt.textwidth = 120
opt.wrap = true
opt.spell = true

-- Loading here avoids replaying FileType and undoing native heading maps.
require("render-markdown")
vim.keymap.set("n", "<leader>Mp", "<cmd>RenderMarkdown preview<CR>", {
    buffer = true,
    desc = "Preview Markdown",
})
vim.keymap.set("n", "<leader>Mt", "<cmd>RenderMarkdown toggle<CR>", {
    buffer = true,
    desc = "Toggle Markdown preview",
})
