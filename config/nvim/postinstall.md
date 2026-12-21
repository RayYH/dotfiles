# Neovim Postinstall

## Setup and updates

On a new machine, lazy.nvim bootstraps from the commit in `lazy-lock.json`.
Run `:MasonToolsInstall` to install missing tools, then restart Neovim so
it can find the new language servers. Use `:MasonToolsUpdate` for tool
updates and `:Lazy check` to review plugin updates. `Space f u` updates plugins.

See [Editor keymaps](../../editor%20keymaps.md) for shortcuts in both editors.

## Project files and privacy

Neovim reads `.editorconfig` and ignores project startup scripts, `.lazy.lua`
and modelines. Language servers and formatters can still load project code
or settings. Use `nvim --clean` to inspect unfamiliar files without this
configuration. ShaDa keeps marks and history but omits register contents.
Backups, swap and undo files remain enabled in private directories.

## Treesitter

The maintained `nvim-treesitter/nvim-treesitter` rewrite needs the
`tree-sitter` CLI to build parsers that are not available as prebuilt shared
objects.

```shell
yay -S tree-sitter-cli
```

Install it with your system package manager, then run this inside Neovim:

```vim
:TSInstallConfigured
```

The config no longer installs parsers automatically on startup, so opening
Neovim will not fail when the CLI is missing.
