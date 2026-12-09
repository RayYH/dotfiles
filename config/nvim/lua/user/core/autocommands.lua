local api = vim.api
local cmd = vim.cmd
local opt_local = vim.opt_local

local augroup = api.nvim_create_augroup
local autocmd = api.nvim_create_autocmd

-- Filetype / buffer-local tweaks ------------------------------

local filetype_group = augroup("FileTypeOverrides", { clear = true })

autocmd("TermOpen", {
    group = filetype_group,
    callback = function()
        opt_local.spell = false
    end,
})

autocmd("FileType", {
    group = filetype_group,
    pattern = { "sh", "go", "rust" },
    callback = function()
        opt_local.textwidth = 80
    end,
})

-- Jenkinsfile is detected as groovy by Neovim itself
vim.filetype.add({
    extension = {
        mdx = "markdown",
    },
})

-- Highlight on yank ------------------------------------------

local hl_yank = augroup("HighlightYank", { clear = true })

autocmd("TextYankPost", {
    group = hl_yank,
    callback = function()
        -- vim.hl.hl_op replaces vim.hl.on_yank on 0.13+; keep stable working
        local hl_op = vim.hl.hl_op or vim.hl.on_yank
        hl_op()
    end,
})

-- Restore cursor position ------------------------------------

local lastplace_group = augroup("LastPlace", { clear = true })

local lastplace_ignore = {
    gitcommit = true,
    gitrebase = true,
    hgcommit = true,
    svn = true,
}

autocmd("BufReadPost", {
    group = lastplace_group,
    callback = function(args)
        local buf = args.buf

        -- 'filetype' is not set yet at BufReadPost, so defer the check
        autocmd("BufWinEnter", {
            group = lastplace_group,
            buffer = buf,
            once = true,
            callback = function()
                if
                    vim.bo[buf].buftype ~= ""
                    or lastplace_ignore[vim.bo[buf].filetype]
                then
                    return
                end

                local mark = api.nvim_buf_get_mark(buf, '"')
                local line_count = api.nvim_buf_line_count(buf)

                if mark[1] > 0 and mark[1] <= line_count then
                    pcall(api.nvim_win_set_cursor, 0, mark)
                end
            end,
        })
    end,
})

-- Save / restore folds for markdown --------------------------

local folds_group = augroup("AutoFolds", { clear = true })

autocmd({ "BufWinLeave", "BufWritePost", "WinLeave" }, {
    group = folds_group,
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].filetype == "markdown" and vim.b[buf].view_activated then
            cmd.mkview({ mods = { emsg_silent = true } })
        end
    end,
})

autocmd("BufWinEnter", {
    group = folds_group,
    callback = function(args)
        local buf = args.buf

        if vim.b[buf].view_activated then
            return
        end

        local filetype = api.nvim_get_option_value("filetype", { buf = buf })
        local buftype = api.nvim_get_option_value("buftype", { buf = buf })

        -- Only manage folds for markdown
        if buftype ~= "" or filetype ~= "markdown" then
            return
        end

        vim.b[buf].view_activated = true
        cmd.loadview({ mods = { emsg_silent = true } })
    end,
})
