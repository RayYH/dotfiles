local g = vim.g
local o = vim.o
local opt = vim.opt
local fn = vim.fn

-- Globals -----------------------------------------------------

g.netrw_liststyle = 3
g.netrw_localcopydircmd = "cp -r"

-- Use stdpath instead of $HOME for portability
o.spellfile = fn.stdpath("config") .. "/spell/en.utf-8.add"

-- General -----------------------------------------------------

-- Use .editorconfig for project settings. Ignore startup scripts and modelines.
opt.exrc = false
opt.secure = true
opt.modeline = false
-- Keep marks and history, but don't persist yanks or deletions.
opt.shada:remove("<50")
opt.shada:append("<0")

opt.title = true
opt.titlestring = "%f // nvim"

opt.termguicolors = true
opt.updatetime = 250
opt.timeoutlen = 500
opt.redrawtime = 10000
opt.cmdheight = 0
opt.confirm = true

-- UI / Interface ----------------------------------------------

opt.background = "dark"

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"

opt.scrolloff = 8
opt.sidescrolloff = 8

opt.wrap = false
opt.linebreak = true

opt.showmode = false
opt.cursorline = true

opt.list = true
opt.listchars = {
    tab = "» ",
    trail = "·",
    nbsp = "␣",
}

opt.fillchars:append({
    eob = " ",
    vert = "▏",
    horiz = "▁",
})

opt.shortmess:append({ I = true })

opt.wildmode = "longest:full,full"

opt.mouse = "a"
opt.mousemoveevent = true

opt.hlsearch = true

-- Editing -----------------------------------------------------

opt.expandtab = true
opt.shiftwidth = 4
opt.softtabstop = 4
opt.tabstop = 4

opt.smartindent = true
opt.breakindent = true

opt.ignorecase = true
opt.smartcase = true

-- Use list form; easier to tweak and matches new-style options
opt.completeopt = { "menuone", "longest" }

opt.inccommand = "split"
opt.spell = false

-- Backup / Undo -----------------------------------------------

local function private_dir(path)
    fn.mkdir(path, "p", 448) -- 0700
    if fn.getftype(path) == "dir" and fn.getfperm(path) ~= "rwx------" then
        fn.setfperm(path, "rwx------")
    end
    return path .. "//" -- include the source path to avoid basename collisions
end

opt.backup = true
opt.backupdir = { private_dir(fn.stdpath("state") .. "/backup") }
opt.directory = { private_dir(fn.stdpath("state") .. "/swap") }
opt.viewoptions = { "folds", "cursor" }
opt.undofile = true
opt.undodir = { private_dir(fn.stdpath("data") .. "/undo") }

-- Clipboard ---------------------------------------------------

opt.clipboard = "unnamedplus"

-- Split behavior ----------------------------------------------

opt.splitbelow = true
opt.splitright = true
