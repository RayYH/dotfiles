-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath .. "/lua/lazy/init.lua") then
    local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
    local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
    local commit = lock["lazy.nvim"].commit
    assert(#commit == 40 and commit:match("^%x+$"), "Invalid lazy.nvim lock")
    -- A previous clone may have succeeded before checkout was interrupted.
    if not vim.uv.fs_stat(lazypath) then
        local lazyrepo = "https://github.com/folke/lazy.nvim.git"
        local out = vim.fn.system({
            "git",
            "clone",
            "--filter=blob:none",
            "--no-checkout",
            lazyrepo,
            lazypath,
        })
        if vim.v.shell_error ~= 0 then
            error("Failed to clone lazy.nvim: " .. out)
        end
    end
    local out =
        vim.fn.system({ "git", "-C", lazypath, "checkout", "--detach", commit })
    if vim.v.shell_error ~= 0 then
        error("Failed to check out locked lazy.nvim: " .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("user.plugins", {
    local_spec = false, -- ignore project .lazy.lua files
    git = {
        timeout = 300,
    },
    change_detection = {
        notify = false,
    },
    install = {
        colorscheme = { "tokyonight", "habamax" },
    },
})
