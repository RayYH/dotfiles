require("user.core.init")
require("user.lazy")

-- Re-sourcing $MYVIMRC is not supported by lazy.nvim and would not re-run
-- cached modules anyway, so reload the core modules explicitly instead.
function ReloadConfig()
    for name in pairs(package.loaded) do
        if name:match("^user%.core") then
            package.loaded[name] = nil
        end
    end
    require("user.core.init")
    vim.notify("Neovim configuration reloaded!")
end

vim.keymap.set(
    "n",
    "<leader>rr",
    ReloadConfig,
    { silent = true, desc = "Reload core configuration" }
)

vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
