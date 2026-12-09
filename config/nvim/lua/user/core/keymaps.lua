-- Leader keys -------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

-- Small helper so mappings are silent by default
local function with_opts(o)
    o = o or {}
    if o.silent == nil then
        o.silent = true
    end
    return o
end

local root_markers = { ".git", "composer.json", "*.lsn", "go.mod" }

local function has_root_marker(dir)
    for _, marker in ipairs(root_markers) do
        if marker:find("*", 1, true) then
            if #vim.fn.globpath(dir, marker, false, true) > 0 then
                return true
            end
        elseif vim.uv.fs_stat(dir .. "/" .. marker) then
            return true
        end
    end

    return false
end

local function find_project_root(start)
    local normalized = vim.fs.normalize(start)
    local stat = vim.uv.fs_stat(normalized)
    local dir = vim.fs.dirname(normalized)
    if stat and stat.type == "directory" then
        dir = normalized
    end

    while dir do
        if has_root_marker(dir) then
            return dir
        end

        local parent = vim.fs.dirname(dir)
        if parent == dir then
            break
        end
        dir = parent
    end
end

local function set_project_root()
    local name = vim.api.nvim_buf_get_name(0)
    local start = name ~= "" and name or vim.uv.cwd()
    local root = find_project_root(start)

    if not root then
        vim.notify("No project root found", vim.log.levels.WARN)
        return
    end

    vim.cmd.cd(vim.fn.fnameescape(root))
    vim.notify("Project root: " .. root, vim.log.levels.INFO)
end

local function select_range(row, start_col, end_col)
    -- Leave Visual mode first, otherwise "normal! v" would toggle it off.
    if vim.fn.mode():match("^[vV\22]") then
        vim.cmd("normal! \27")
    end

    vim.api.nvim_win_set_cursor(0, { row, start_col - 1 })
    vim.cmd("normal! v")
    vim.api.nvim_win_set_cursor(0, { row, end_col - 1 })
end

local function select_markup_attribute(inner)
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local cursor_col = col + 1
    local line = vim.api.nvim_get_current_line()
    local search_from = 1

    while search_from <= #line do
        local name_start, equals_col =
            line:find("[%a_:][%w:_.-]*%s*=", search_from)

        if not name_start then
            break
        end

        local value_start = equals_col + 1
        while line:sub(value_start, value_start):match("%s") do
            value_start = value_start + 1
        end

        local quote = line:sub(value_start, value_start)
        local value_end
        local outer_end

        if quote == '"' or quote == "'" then
            value_end = line:find(quote, value_start + 1, true)
            if not value_end then
                break
            end
            outer_end = value_end
        else
            local next_space = line:find("[%s>]", value_start)
            outer_end = next_space and next_space - 1 or #line
            value_end = outer_end
        end

        if name_start <= cursor_col and cursor_col <= outer_end then
            if inner then
                if quote == '"' or quote == "'" then
                    value_start = value_start + 1
                    value_end = value_end - 1
                end

                select_range(row, value_start, value_end)
            else
                select_range(row, name_start, outer_end)
            end
            return
        end

        search_from = outer_end + 1
    end
end

----------------------------------------------------------------
-- Basic actions
----------------------------------------------------------------

-- Clear search highlighting.
map(
    "n",
    "<Esc>",
    "<cmd>nohlsearch<CR>",
    with_opts({ desc = "Clear search highlighting when pressing <Esc>" })
)

-- Open the current file in the default program.
map("n", "<leader>oo", function()
    vim.ui.open(vim.api.nvim_buf_get_name(0))
end, with_opts({ desc = "Open the current file in the default program" }))

----------------------------------------------------------------
-- Diagnostics
----------------------------------------------------------------

map("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
end, with_opts({ desc = "Go to previous [d]iagnostic" }))

map("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
end, with_opts({ desc = "Go to next [d]iagnostic" }))

----------------------------------------------------------------
-- File navigation
----------------------------------------------------------------

-- Allow gf to open non-existent files (no need for expr mapping here).
map(
    "n",
    "gf",
    ":edit <cfile><CR>",
    with_opts({ desc = "Open file under cursor (create if needed)" })
)

----------------------------------------------------------------
-- Visual mode quality of life
----------------------------------------------------------------

-- Reselect visual selection after indenting.
map(
    "x",
    "<",
    "<gv",
    with_opts({ desc = "Reselect visual selection after indenting" })
)

map(
    "x",
    ">",
    ">gv",
    with_opts({ desc = "Reselect visual selection after indenting" })
)

-- Maintain the cursor position when yanking a visual selection.
-- http://ddrscott.github.io/blog/2016/yank-without-jank/
map(
    "x",
    "y",
    "myy`y",
    with_opts({
        desc = "Maintain the cursor position when yanking a visual selection",
    })
)

map(
    "x",
    "Y",
    "myY`y",
    with_opts({
        desc = "Maintain the cursor position when yanking a visual selection",
    })
)

-- Paste replace visual selection without copying it.
map(
    "x",
    "p",
    "P",
    with_opts({ desc = "Paste replace visual selection without copying it" })
)

map({ "x", "o" }, "ax", function()
    select_markup_attribute(false)
end, with_opts({ desc = "Select outer markup attribute" }))

map({ "x", "o" }, "ix", function()
    select_markup_attribute(true)
end, with_opts({ desc = "Select inner markup attribute" }))

----------------------------------------------------------------
-- Movement tweaks
----------------------------------------------------------------

-- When text is wrapped, move by display lines unless a count is provided.
map(
    "n",
    "k",
    "v:count == 0 ? 'gk' : 'k'",
    with_opts({ expr = true, desc = "Move up by display rows" })
)

map(
    "n",
    "j",
    "v:count == 0 ? 'gj' : 'j'",
    with_opts({ expr = true, desc = "Move down by display rows" })
)

-- Reselect pasted text.
map(
    "n",
    "p",
    "p`[v`]",
    with_opts({ desc = "Reselect pasted text after pasting" })
)

map("n", "[b", "<cmd>bprevious<CR>", with_opts({ desc = "Previous buffer" }))
map("n", "]b", "<cmd>bnext<CR>", with_opts({ desc = "Next buffer" }))
map(
    "n",
    "[q",
    "<cmd>cprevious<CR>",
    with_opts({ desc = "Previous quickfix item" })
)
map("n", "]q", "<cmd>cnext<CR>", with_opts({ desc = "Next quickfix item" }))
map(
    "n",
    "[e",
    "<cmd>lprevious<CR>",
    with_opts({ desc = "Previous location item" })
)
map("n", "]e", "<cmd>lnext<CR>", with_opts({ desc = "Next location item" }))
map(
    "n",
    "<leader>pr",
    set_project_root,
    with_opts({ desc = "Set project root" })
)

----------------------------------------------------------------
-- Insert mode helpers
----------------------------------------------------------------

-- Easy insertion of a trailing ; or , from insert mode.
map("i", ";;", "<Esc>A;<Esc>", with_opts({ desc = "Append ; at end of line" }))
map("i", ",,", "<Esc>A,<Esc>", with_opts({ desc = "Append , at end of line" }))

----------------------------------------------------------------
-- Misc
----------------------------------------------------------------

-- Disable annoying command line window.
map(
    "n",
    "q:",
    "<cmd>q<CR>",
    with_opts({ desc = "Disable command-line window (quit instead)" })
)

----------------------------------------------------------------
-- Move text up and down
----------------------------------------------------------------

map(
    "i",
    "<A-j>",
    "<Esc>:move .+1<CR>==gi",
    with_opts({ desc = "Move text down" })
)
map(
    "i",
    "<A-k>",
    "<Esc>:move .-2<CR>==gi",
    with_opts({ desc = "Move text up" })
)

map("n", "<A-j>", ":move .+1<CR>==", with_opts({ desc = "Move text down" }))
map("n", "<A-k>", ":move .-2<CR>==", with_opts({ desc = "Move text up" }))

map("v", "<A-j>", ":move '>+1<CR>gv=gv", with_opts({ desc = "Move text down" }))
map("v", "<A-k>", ":move '<-2<CR>gv=gv", with_opts({ desc = "Move text up" }))

-- Leave terminal mode with Esc Esc
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], {
    noremap = true,
    silent = true,
})

-- <C-h/j/k/l> in terminal mode are mapped by vim-tmux-navigator.lua

----------------------------------------------------------------
-- Disable arrow keys
----------------------------------------------------------------

for _, mode in ipairs({ "n", "i", "v" }) do
    map(mode, "<Up>", "<Nop>", with_opts({ desc = "Disable arrow keys" }))
    map(mode, "<Down>", "<Nop>", with_opts({ desc = "Disable arrow keys" }))
    map(mode, "<Left>", "<Nop>", with_opts({ desc = "Disable arrow keys" }))
    map(mode, "<Right>", "<Nop>", with_opts({ desc = "Disable arrow keys" }))
end
