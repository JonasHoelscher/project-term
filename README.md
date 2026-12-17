# project-term

A Neovim 0.11+ plugin with one interactive shell per Neovim instance. Each tab can open or close its own right-hand view of the shell. The shell keeps its working directory, state, and scrollback even when every view is closed.

## Installation

### lazy.nvim

Add this spec to your lazy.nvim plugin list:

```lua
{
    "JonasHoelscher/project-term",
    opts = {},
}
```

Restart Neovim and run `:Lazy sync`. Set `vim.g.mapleader` before loading the plugin if you use a custom leader.

## Default keys

| Key | Action |
| --- | --- |
| Normal `<leader>t` | Toggle the right-hand split. Press `Esc` first if you are typing in the shell |
| Normal `<leader>T` | Open the same shell in a full tab, or focus its existing full tab. Use `Esc` then `:tabclose` to return |
| Terminal `Esc` | Enter terminal-normal mode |
| `Ctrl-h/j/k/l` | Move between windows |

## Customize keybindings

Use `mappings.n` for opening and toggling the terminal from normal mode. Use `mappings.t` to customize the escape and window navigation keys while typing in the shell. Set a key to a Neovim key notation string to override it or to `false` to disable it. Omitted keys keep their defaults.

```lua
require("project-term").setup({
    width = 40, -- Default split width is 55 columns.
    mappings = {
        n = {
            toggle = "<leader>t",
            open_full = "<leader>T",
        },
        t = {
            exit_insert = false,
        },
    },
})
```

| Action name | Modes | Default |
| --- | --- | --- |
| `toggle` | `n` | `<leader>t` |
| `open_full` | `n` | `<leader>T` |
| `exit_insert` | `t` | `<Esc>` |
| `left`, `down`, `up`, `right` | `n`, `t` | `<C-h>`, `<C-j>`, `<C-k>`, `<C-l>` |

With `exit_insert = false`, use Neovim's built-in `Ctrl-\` followed by `Ctrl-n` to enter terminal-normal mode. To define all mappings yourself, set `mappings = false` and bind the functions directly.

```lua
local term = require("project-term")
term.setup({ mappings = false })
vim.keymap.set("n", "<leader>tt", term.toggle)
vim.keymap.set("n", "<leader>tf", term.open_full)
```
