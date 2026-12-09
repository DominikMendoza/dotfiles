# nvim

Link: `ln -s ~/Tools/dotfiles/nvim ~/.config/nvim`

## External dependencies

- Neovim 0.12 or later.
- `gcc` and the `tree-sitter` CLI, to compile the nvim-treesitter parsers (`main` branch):
  `npm i -g tree-sitter-cli`
  Do not use pnpm. It blocks the install script, so the binary is not downloaded.
- `node`, for the TypeScript, CSS, JSON and HTML language servers. Mason installs them automatically.
- `ripgrep`, for fzf-lua search.

## First start

```
nvim --headless "+Lazy! sync" +qa
```
