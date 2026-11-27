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

Restart Neovim and run `:Lazy sync`. To customize the plugin, put the same options shown below inside `opts`.

### Local checkout

If you already have the plugin files locally, add the checkout to your runtime path in `init.lua` and call `setup()`:

```lua
vim.opt.runtimepath:prepend("/path/to/project-term")
require("project-term").setup()
```

Remove your old terminal mappings when switching to the plugin. If you use a custom leader, set `vim.g.mapleader` before loading the plugin. Your existing Super-T binding can continue to send `<leader>t`.

## Default keys

| Key | Action |
| --- | --- |
| Normal `<leader>t`, terminal `Ctrl-t` | Toggle the interactive shell in the current tab |
| Normal `<leader>T` | Open the same shell in a full tab. Use `Esc` then `:tabclose` to return |
| Terminal `Esc` | Enter terminal-normal mode |
| `Ctrl-h/j/k/l` | Move between windows |

## Customize keybindings

Use `mappings.n` for normal mode and `mappings.t` for terminal mode. Set a key to a Neovim key notation string to override it or to `false` to disable it. Omitted keys keep their defaults.

```lua
require("project-term").setup({
    width = 40, -- Default split width is 55 columns.
    mappings = {
        n = {
            toggle = "<leader>tt",
            open_full = "<leader>tf",
        },
        t = {
            toggle = "<C-g>",
            exit_insert = false,
        },
    },
})
```

| Action name | Modes | Default |
| --- | --- | --- |
| `toggle` | `n`, `t` | `<leader>t` in normal mode and `<C-t>` in terminal mode |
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
