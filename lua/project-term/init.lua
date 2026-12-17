local M = {}
local term_buf
local width = 55

local function configure_window()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.winfixwidth = true
end

local function terminal_window()
    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            if vim.api.nvim_win_get_buf(win) == term_buf then
                return win
            end
        end
    end
end

local function full_terminal_window()
    if not term_buf or not vim.api.nvim_buf_is_valid(term_buf) then
        return
    end
    for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
        local wins = vim.api.nvim_tabpage_list_wins(tabpage)
        if #wins == 1 and vim.api.nvim_win_get_buf(wins[1]) == term_buf then
            return tabpage, wins[1]
        end
    end
end

local function open_terminal(split, new)
    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        vim.cmd(split)
        vim.api.nvim_win_set_buf(0, term_buf)
    else
        vim.cmd(new)
        vim.cmd.terminal()
        term_buf = vim.api.nvim_get_current_buf()
        vim.bo.buflisted = false
        vim.bo.bufhidden = "hide"
    end
    configure_window()
end

function M.toggle()
    local win = terminal_window()
    if win then
        if #vim.api.nvim_tabpage_list_wins(0) > 1 then
            vim.api.nvim_win_close(win, false)
            return
        end
        vim.api.nvim_set_current_win(win)
    else
        open_terminal("botright " .. width .. "vsplit", "botright " .. width .. "vnew")
    end
    vim.cmd.startinsert()
end

function M.open_full()
    local tabpage, win = full_terminal_window()
    if win then
        vim.api.nvim_set_current_tabpage(tabpage)
        vim.api.nvim_set_current_win(win)
    else
        open_terminal("tab split", "tabnew")
    end
    vim.cmd.startinsert()
end

function M.setup(opts)
    opts = opts or {}
    width = opts.width or 55

    local group = vim.api.nvim_create_augroup("ProjectTerm", { clear = true })
    vim.api.nvim_create_autocmd("TermClose", {
        group = group,
        callback = function(ev)
            if ev.buf ~= term_buf then
                return
            end
            term_buf = nil
            vim.schedule(function()
                if vim.api.nvim_buf_is_valid(ev.buf) then
                    vim.api.nvim_buf_delete(ev.buf, { force = true })
                end
            end)
        end,
    })

    if opts.mappings == false then
        return
    end
    local mappings = opts.mappings or {}
    local function map(mode, action, default, rhs, desc)
        local keys = mappings[mode] or {}
        local lhs = keys[action]
        if lhs ~= false then
            vim.keymap.set(mode, lhs or default, rhs, { desc = desc })
        end
    end

    map("n", "toggle", "<leader>t", M.toggle, "Toggle terminal")
    map("n", "open_full", "<leader>T", M.open_full, "Open terminal in a full tab")
    map("t", "exit_insert", "<Esc>", [[<C-\><C-n>]], "Enter terminal-normal mode")
    for direction, key in pairs({ left = "h", down = "j", up = "k", right = "l" }) do
        local default = "<C-" .. key .. ">"
        local desc = "Focus window to the " .. direction
        map("n", direction, default, "<C-w>" .. key, desc)
        map("t", direction, default, [[<C-\><C-n><C-w>]] .. key, desc)
    end
end

return M
