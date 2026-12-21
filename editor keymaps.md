# Editor keymaps

**Emacs and Neovim, side by side.** Pause after a prefix such as `C-c l`
or `Space l` to see the available shortcuts in which-key.

[Files and search](#files-and-search) · [Navigation](#navigation) · [Windows and terminals](#windows-and-terminals) · [Editing](#editing) · [Completion](#completion)

[Code and diagnostics](#code-and-diagnostics) · [Git and Perforce](#git-and-perforce) · [Tests and debugging](#tests-and-debugging) · [Writing and notes](#writing-and-notes) · [Help](#help)

- **Emacs** uses `C-` for Ctrl, `M-` for Meta (usually Alt) and `S-` for Shift.
- **Neovim** keys are for Normal mode unless labeled. `Space` is the leader.
- **Read left to right.** For `C-c l r`, press Ctrl+c, release, then type `l` and `r`.
  Uppercase letters require Shift. A dash means there’s no direct shortcut listed.

## Files and search

| Action                         | Emacs                | Neovim                                      |
| ------------------------------ | -------------------- | ------------------------------------------- |
| Open a path                    | `C-x C-f`            | `:edit path`                                |
| Save                           | `C-x C-s`            | `Space f s`                                 |
| Find a project file            | `C-c p f`            | `Space f f`                                 |
| Include ignored files          | —                    | `Space f a`                                 |
| Open a recent file             | `C-c r`              | `Space f r`                                 |
| Switch buffers                 | `C-x b`              | `Space f b`                                 |
| Search across files            | `C-c p g` or `M-s g` | `Space f g`                                 |
| Search this buffer             | `M-s l`              | `/`                                         |
| Search open buffers            | `M-s L`              | `:Telescope live_grep grep_open_files=true` |
| Browse files                   | `C-c p d` (Dired)    | `Space n t` (Neo-tree)                      |
| Open the path under the cursor | —                    | `gf`                                        |
| Open in the system app         | —                    | `Space o o` or `oo` in Neo-tree             |

**Search scope.** Neovim’s file picker and live grep start in the working
directory. Press `Space p r` first to switch to the nearest project root.
In Telescope live grep, `Ctrl-k` quotes the query and `Ctrl-i` adds a file glob.

**Emacs search tools.** Use `M-s d` to find files with fd, `C-x C-d` to
choose a directory, and `C-x C-j` inside Vertico to jump to a file.
In Dired, `C-c n` creates an empty file.

> **Edit many matches in Emacs.** Start with `M-s g`, then press `C-. E`
> to export the results. Use `C-c C-p` to edit them and `C-c C-c` to apply
> the changes. This configuration saves the affected files automatically.

## Navigation

| Action                        | Emacs                   | Neovim      |
| ----------------------------- | ----------------------- | ----------- |
| Previous / next buffer        | `C-c b p` / `C-c b n`   | `[b` / `]b` |
| List buffers                  | `C-x C-b`               | `:ls`       |
| Close current buffer          | `C-x k` then `Enter`    | `Space q b` |
| First / last line             | `C-c j t` / `C-c j b`   | `gg` / `G`  |
| Go to line 42                 | `M-g g` then `42 Enter` | `42G`       |
| First nonblank character      | `C-c 0`                 | `^`         |
| Find a symbol in this file    | `M-g i`                 | `Space f d` |
| Previous / next quickfix item | —                       | `[q` / `]q` |
| Previous / next location item | —                       | `[e` / `]e` |

- **Emacs** — `C-x p b` lists project buffers, `C-c p k` kills project buffers,
  `C-x r b` opens bookmarks and `M-g I` finds symbols across buffers.
  With Avy, jump by one character (`C-:`), two characters (`C-'`), line (`M-g f`) or word (`M-g w`).
- **Neovim** — `j` and `k` follow wrapped rows. A count such as `3j` moves by
  logical lines. `Esc` clears search highlighting. `Space q B` closes **all listed buffers**.

## Windows and terminals

| Action                     | Emacs                     | Neovim                                    |
| -------------------------- | ------------------------- | ----------------------------------------- |
| Split above and below      | `C-x 2`                   | `Space s h`                               |
| Split side by side         | `C-x 3`                   | `Space s v`                               |
| Focus a neighboring window | `Shift` + arrow           | `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` |
| Close a window             | `C-x 0`                   | `Ctrl-w c`                                |
| Keep only this window      | `C-x 1`                   | `Ctrl-w o`                                |
| Undo / redo layout         | `C-c Left` / `C-c Right`  | —                                         |
| Open a terminal            | `C-c p t` at project root | `Space c t` or `Ctrl-\`                   |
| Save / restore session     | —                         | `Space w s` / `Space w r`                 |

Neovim’s directional keys also cross tmux panes. In a terminal buffer,
press `Esc Esc` to return to Normal mode or `Ctrl-\` to toggle the terminal.

## Editing

| Action               | Emacs                     | Neovim                       |
| -------------------- | ------------------------- | ---------------------------- |
| Undo / redo          | `C-/` / `C-?`             | `u` / `Ctrl-r`               |
| Browse undo history  | `C-x u` (Vundo)           | `:undolist`                  |
| Duplicate a line     | `C-x ,`                   | `yyp`                        |
| Copy selection       | `M-w`                     | Visual `y`                   |
| Paste                | `C-y`                     | `p` also selects pasted text |
| Browse copied text   | `M-y`                     | `:registers`                 |
| Comment a selection  | `M-;`                     | Visual `gc`                  |
| Expand selection     | `C-=`                     | —                            |
| Add next match       | `C->`                     | `Ctrl-n`                     |
| Add previous match   | `C-<`                     | —                            |
| Select all matches   | `C-c C-<`                 | `Space m a`                  |
| Add cursors on lines | `C-S-c C-S-c` on a region | `Ctrl-Up` / `Ctrl-Down`      |

In Emacs, `C-x ,` also duplicates a region. Use `C-c C-w` or `C-c C-s`
to mark the next matching word or symbol.

### Neovim editing by mode

| Mode                   | Keys                      | Action                                                   |
| ---------------------- | ------------------------- | -------------------------------------------------------- |
| Normal                 | `gcc` / `gcap`            | Comment the line / paragraph                             |
| Normal                 | `ysiw"`                   | Wrap the current word in quotes                          |
| Normal                 | `cs"'` / `ds"`            | Change double quotes to single / remove double quotes    |
| Visual                 | `S` / `gS`                | Surround selection inline / on separate lines            |
| Visual                 | `<` / `>`                 | Reindent and keep the selection                          |
| Visual                 | `p`                       | Replace selection without overwriting the paste register |
| Visual                 | `Space c c` / `Space c s` | Copy a code image / save it in `~/Pictures/snapshots`    |
| Insert                 | `;;` / `,,`               | Append punctuation at line end and leave Insert mode     |
| Normal, Insert, Visual | `Alt-j` / `Alt-k`         | Move text down / up                                      |
| Multiple cursors       | `Esc`                     | Clear active cursors or re-enable disabled ones          |

## Completion

With the completion menu open, use these keys in Emacs Corfu or Neovim Insert mode.

| Action                       | Emacs         | Neovim                   |
| ---------------------------- | ------------- | ------------------------ |
| Next / previous candidate    | `M-n` / `M-p` | `Tab` / `Shift-Tab`      |
| Accept selected candidate    | `Enter`       | `Enter`                  |
| Dismiss                      | `C-g`         | `Esc` leaves Insert mode |
| Add an Orderless search term | `M-Space`     | —                        |
| Insert a snippet             | `C-c y`       | Type trigger, then `Tab` |

Emacs `Tab` indents or completes. In Neovim, when the menu is closed,
`Tab` and `Shift-Tab` also move through snippet fields.

## Code and diagnostics

**Same suffix, different prefix.** Use `C-c l` in Emacs and `Space l` in
Neovim. Lowercase `r` renames a symbol. Uppercase `R` restarts the server.
Most actions require an attached language server that supports the request.

| Action                     | Emacs                 | Neovim                           |
| -------------------------- | --------------------- | -------------------------------- |
| Code actions               | `C-c l a`             | `Space l a`                      |
| Documentation              | `C-c l d`             | `Space l d` or `K`               |
| Format                     | `C-c l f`             | `Space l f` or `Space m p`       |
| Implementations            | `C-c l i`             | `Space l i` or `gri`             |
| Rename symbol              | `C-c l r`             | `Space l r` or `Space r n`       |
| Restart server             | `C-c l R`             | `Space l R`                      |
| Workspace symbols          | `C-c l s`             | `Space l s`                      |
| Type definition            | `C-c l t`             | `Space l t`                      |
| Go to definition           | `M-.`                 | `gd`                             |
| Find references            | `M-?`                 | `grr`                            |
| Jump back                  | `M-,`                 | `Ctrl-o`                         |
| Previous / next diagnostic | `C-c ! p` / `C-c ! n` | `[d` / `]d`                      |
| List buffer diagnostics    | `C-c ! l`             | `:Telescope diagnostics bufnr=0` |
| Show line diagnostics      | —                     | `Space e`                        |

Neovim’s format shortcuts work on a Visual selection too. Use `:Format`
for the buffer. In Emacs JSON mode, `C-c l f` can also pretty-print JSON.

### Folding and structure

| Action                   | Emacs                 | Neovim                    |
| ------------------------ | --------------------- | ------------------------- |
| Toggle fold              | `C-c z a`             | `za`                      |
| Close / open fold        | `C-c z c` / `C-c z o` | `zc` / `zo`               |
| Close / open all folds   | `C-c z m` / `C-c z r` | `zM` / `zR`               |
| Split / join syntax node | —                     | `Space m s` / `Space m j` |
| Toggle split and join    | —                     | `Space m m`               |

Emacs uses Hideshow in programming buffers. In Neovim, use text objects
after an operator or in Visual mode. For example, `vif` selects a function
body and `cix` changes a markup attribute’s value.

| Neovim text object | Inner | Outer |
| ------------------ | ----- | ----- |
| Function           | `if`  | `af`  |
| Parameter          | `ia`  | `aa`  |
| Markup attribute   | `ix`  | `ax`  |

## Git and Perforce

| Action                | Emacs                  | Neovim      |
| --------------------- | ---------------------- | ----------- |
| Open Magit / Lazygit  | `C-c m s` or `C-c p m` | `Space c g` |
| Log current branch    | `C-c m l`              | —           |
| Generate .gitignore   | —                      | `Space g i` |
| Previous / next hunk  | —                      | `[h` / `]h` |
| Preview hunk          | —                      | `gp`        |
| Stage or unstage hunk | —                      | `gs`        |
| Unstage entire buffer | —                      | `gS`        |
| Blame current line    | —                      | `gb`        |

Gitsigns shortcuts apply in tracked buffers. In Visual mode, `gS` surrounds
the selection instead.

### Perforce in Emacs

| Action                      | Keys                              |
| --------------------------- | --------------------------------- |
| Edit / add / move           | `C-c 4 e` / `C-c 4 a` / `C-c 4 m` |
| Diff / compare revisions    | `C-c 4 d` / `C-c 4 D`             |
| Revert / submit             | `C-c 4 r` / `C-c 4 s`             |
| File history / opened files | `C-c 4 l` / `C-c 4 o`             |
| Status / changes / describe | `C-c 4 S` / `C-c 4 c` / `C-c 4 =` |

## Tests and debugging

### Neovim

| Action                          | Keys                                    |
| ------------------------------- | --------------------------------------- |
| Run nearest test / current file | `Space t m` / `Space t f`               |
| Debug nearest test              | `Space t M`                             |
| Toggle breakpoint               | `Space d b`                             |
| Start or continue               | `Space d c`                             |
| Step over / into / out          | `Space d d` / `Space d i` / `Space d o` |
| Toggle debug console            | `Space d r`                             |
| Close debug session             | `Space d s`                             |

### Emacs

| Context                        | Keys      | Action                                                          |
| ------------------------------ | --------- | --------------------------------------------------------------- |
| Lua                            | `C-c C-r` | Save and run the current file                                   |
| Lua                            | `Enter`   | Indent and add a matching `end` or `until` after a block opener |
| Programming modes              | `Enter`   | Start an indented line                                          |
| Lisp Interaction (`*scratch*`) | `C-c C-j` | Evaluate the preceding expression and print its result          |

## Writing and notes

### Markdown

| Action                | Emacs                            | Neovim                |
| --------------------- | -------------------------------- | --------------------- |
| Open preview          | `C-c C-c p` in browser           | `Space M p` in editor |
| Toggle live rendering | `C-c C-c l` in EWW               | `Space M t` in buffer |
| Preview with MathJax  | `C-c C-c x` with xwidget support | —                     |

### Org and Org-roam in Emacs

| Action                              | Keys                  |
| ----------------------------------- | --------------------- |
| Open agenda / capture               | `C-c a` / `C-c c`     |
| Search agenda / headings            | `C-c h a` / `C-c h h` |
| Store link / browse URL at point    | `C-c o l` / `C-c o b` |
| Paste image in an Org buffer        | `C-c i`               |
| Find note / search note contents    | `C-c n f` / `C-c n s` |
| Insert note link / toggle backlinks | `C-c n i` / `C-c n l` |
| Capture note / today’s daily note   | `C-c n c` / `C-c n j` |

## Help

| Action                                 | Emacs                       | Neovim                      |
| -------------------------------------- | --------------------------- | --------------------------- |
| Run a command                          | `M-x`                       | `:`                         |
| Find help                              | `C-h`                       | `Space f h`                 |
| Inspect a key                          | `C-h k` then the key        | `:verbose nmap gd` for `gd` |
| Browse bindings                        | `C-h B`                     | `:Telescope keymaps`        |
| Describe function / variable / command | `C-h f` / `C-h v` / `C-h x` | —                           |
| Help at point                          | `C-c C-d`                   | `K` with LSP                |
| Show actions / use default action      | `C-.` / `C-;`               | —                           |
| Switch light and dark themes           | `C-c T`                     | —                           |
| Reload core settings                   | —                           | `Space r r`                 |
| Update plugins                         | —                           | `Space f u`                 |

[Emacs setup](config/emacs/postinstall.md) · [Neovim setup](config/nvim/postinstall.md) · [Back to top](#editor-keymaps)
