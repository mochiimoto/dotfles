# Neovim

This is a Lua-based Neovim setup using the LazyVim distribution and lazy.nvim plugin manager.

## Layout
- `init.lua` — Neovim entry point.
- `lua/config/` — options, key mappings, autocommands, and plugin-manager setup.
- `lua/plugins/` — plugin specifications and local customizations.
- `lazy-lock.json` — pinned plugin revisions.
- `lazyvim.json` — LazyVim metadata.
- `stylua.toml` — Lua formatter settings.

## First launch
Install Neovim, then start `nvim`. The plugin manager may download plugins on first launch, so an internet connection is needed for initial setup. Review plugin specifications before running them.

## Upstream notices
This configuration uses LazyVim and other third-party plugins. Their licenses and notices remain with their respective projects. The included `LICENSE` file is retained; do not remove it when redistributing this directory.
