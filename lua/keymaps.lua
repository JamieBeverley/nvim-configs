local telescope_builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', function() telescope_builtin.find_files({ hidden = true }) end,
    { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', function() telescope_builtin.live_grep({ additional_args = { "--hidden" } }) end,
    { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', telescope_builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', telescope_builtin.help_tags, { desc = 'Telescope help tags' })

vim.keymap.set({ 'n', 'i', 'v', 'x', 't' }, '<C-P>', function() telescope_builtin.find_files({ hidden = true }) end,
    { noremap = true, silent = false })
-- rg always searches directories passed explicitly, even if gitignored, so this
-- surfaces ./worktree-* while still respecting each worktree's own .gitignore
local function grep_search_dirs()
    local worktrees = vim.tbl_filter(function(p) return vim.fn.isdirectory(p) == 1 end,
        vim.fn.glob('worktree-*', false, true))
    if #worktrees == 0 then
        return nil
    end
    table.insert(worktrees, 1, '.')
    return worktrees
end

local last_grep_query = ""
vim.keymap.set({ 'n', 'i', 'v', 'x', 't' }, '<C-G>', function()
    telescope_builtin.live_grep({
        additional_args = { "--hidden" },
        search_dirs = grep_search_dirs(),
        default_text = last_grep_query,
        attach_mappings = function(prompt_bufnr, _)
            local action_state = require('telescope.actions.state')
            vim.api.nvim_create_autocmd("BufLeave", {
                buffer = prompt_bufnr,
                once = true,
                callback = function()
                    last_grep_query = action_state.get_current_line()
                end,
            })
            return true
        end,
    })
end, { noremap = true, silent = false })

vim.keymap.set('n', '<leader>yp', function()
    local abs = vim.fn.expand('%:p')
    local cwd = vim.fn.getcwd()
    local rel = abs:sub(#cwd + 2) -- strip cwd + trailing slash
    vim.fn.setreg('+', '@' .. rel)
end, { desc = 'Yank relative file path with @ prefix' })

-- Jump-to diagnostic (lsp errors)
vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })

-- toggle tree
vim.keymap.set('n', '<leader>tree', function()
    vim.fn.feedkeys(':NvimTreeToggle\n', 'n')
end, { noremap = true, silent = true, desc = "NvimTreeToggle" })

-- code companion chat
-- vim.keymap.set('n', '<leader>ccc', function()
--     vim.fn.feedkeys(':CodeCompanionChat toggle\n', 'n')
-- end, { noremap = true, silent = true, desc = "CodeCompanionChat toggle" })
--
-- vim.keymap.set('n', '<leader>cca', function()
--     vim.fn.feedkeys(':CodeCompanionActions \n', 'n')
-- end, { noremap = true, silent = true, desc = "CodeCompanionActions" })
--

-- :Q aliases
vim.api.nvim_create_user_command('Q', 'q', { bang = true, nargs = '?' })
vim.api.nvim_create_user_command('Qa', 'qa', { bang = true })

-- :Bd — delete buffer without closing window (works with nvim-tree split)
vim.api.nvim_create_user_command('Bd', function(opts)
    local cur = vim.fn.bufnr()
    local listed = vim.fn.getbufinfo({ buflisted = 1 })
    if #listed > 1 then
        vim.cmd('bnext')
    end
    local bang = opts.bang and '!' or ''
    vim.cmd('bdelete' .. bang .. ' ' .. cur)
end, { bang = true, desc = 'Delete buffer without closing window' })

vim.cmd('cnoreabbrev bd Bd')

-- copy/paste: when in vis mode, don't yank vis selection when pasting
vim.keymap.set("v", "p", '"_dP')

-- Visual selection utils
vim.keymap.set('v', '<leader>slw', function()
        vim.fn.feedkeys(':s/\\s*\\(.*\\)/\\1/g', 'n')
    end,
    { desc = "sed leading whitespace" }
)
-- Append to the end of the line
vim.keymap.set('v', '<leader>sa', function()
        vim.fn.feedkeys(':s/\\(.*\\)/\\1', 'n')
    end,
    { desc = "sed append to all lines" }
)

-- copy first workd of each line
vim.keymap.set('v', '<leader>fw', function()
    local start_line = vim.fn.line("v")
    local end_line = vim.fn.line(".")
    if start_line > end_line then
        start_line, end_line = end_line, start_line
    end

    local words = {}
    for i = start_line, end_line do
        local line = vim.fn.getline(i)
        local word = line:match("([^%s:=,;{}()%[%]<>]+)")
        if word then table.insert(words, word) end
    end

    vim.fn.setreg("+", table.concat(words, "\n"))
    print("Copied first word(s) to clipboard")
end, { desc = "Copy first word of each line to clipboard" })

-- doc string generation

vim.keymap.set('n', '<leader>nf', function() require('neogen').generate({ type = "func" }) end,
    { desc = "Document function" })
vim.keymap.set('n', '<leader>nc', function() require('neogen').generate({ type = "class" }) end,
    { desc = "Document class" })
vim.keymap.set('n', '<leader>nl', function() require('neogen').generate({ type = "file" }) end,
    { desc = "Document file" })
vim.keymap.set('n', '<leader>nt', function() require('neogen').generate({ type = "type" }) end,
    { desc = "Document type" })

-- LSP commands feedback
vim.keymap.set('n', '<leader>le', vim.diagnostic.open_float, { desc = "Show diagnostic at cursor" })
vim.keymap.set('n', '<leader>lh', vim.lsp.buf.hover, { desc = "LSP hover to show types etc..." })
vim.keymap.set('n', '<leader>lrf', function()
        telescope_builtin.lsp_references({
            layout_strategy = 'vertical',
            layout_config = {
                anchor = "E",
                width = 0.5,
                height = 0.9,
                prompt_position = "bottom",
            },
        })
    end, -- vim.lsp.buf.references,
    { desc = "Show references" })
vim.keymap.set('n', '<leader>lrn', vim.lsp.buf.rename, { desc = "Rename", noremap = true, silent = false })

vim.keymap.set('n', '<leader>lrr', require('telescope.builtin').resume, { desc = "Resume last Telescope search" })
vim.keymap.set('n', '<leader>lci', vim.lsp.buf.incoming_calls, { desc = "LSP incoming calls" })
vim.keymap.set('n', '<leader>lco', vim.lsp.buf.outgoing_calls, { desc = "LSP outgoing calls" })

function _G.set_terminal_keymaps()
    local opts = { buffer = 0 }
    vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
    -- vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)
    vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
    vim.keymap.set('t', '<C-j>', [[<Cmd>wincmd j<CR>]], opts)
    vim.keymap.set('t', '<C-k>', [[<Cmd>wincmd k<CR>]], opts)
    vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
    -- go to insert mode by default
    -- vim.api.nvim_input('i')
    -- ctrl + W to enter window mode (skip the ctrl \ + ctrl n)
    vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-W>]], { noremap = true, silent = true })
end

vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')

-- Hack so terminal renders 'right' of tree... probably doesn't belong here...
vim.api.nvim_create_autocmd({ "VimEnter" }, {
    callback = function()
        local Terminal = require('toggleterm.terminal').Terminal
        local terminal = Terminal:new()
    end
})

-- Black formatter
--vim.api.nvim_set_keymappp('n', '<Leader>fmt', ':!black %<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>fmt', function()
    vim.lsp.buf.format(
        {
            async = false,
            filter = function(client) return client.name == "null-ls" end,
        })
end, { noremap = true, silent = false })

-- remapped from <C-L> so that can us <C-h/j/k/l> to move windows without going into window mode...
-- vim.keymap.set('n', '<C-R>', '<Cmd>nohlsearch|diffupdate|normal! <C-L><CR>', { noremap = true, silent = true })
vim.keymap.set({ 'i', 'n' }, '<C-H>', [[<C-W><C-H>]], { noremap = true, silent = true })
vim.keymap.set({ 'i', 'n' }, '<C-J>', [[<C-W><C-J>]], { noremap = true, silent = true })
vim.keymap.set({ 'i', 'n' }, '<C-K>', [[<C-W><C-K>]], { noremap = true, silent = true })
vim.keymap.set({ 'i', 'n' }, '<C-L>', [[<C-W><C-L>]], { noremap = true, silent = true })

-- Resize mode: <leader>r to enter, hjkl/arrows to resize, Esc to exit
-- local function enter_resize_mode()
--     local step = 3
--     local resize_keys = {
--         ['>'] = 'vertical resize +',
--         ['<lt>'] = 'vertical resize -',
--         ['+'] = 'resize +',
--         ['-'] = 'resize -',
--     }
--
--     local function exit_resize_mode()
--         for key in pairs(resize_keys) do pcall(vim.keymap.del, 'n', key) end
--         pcall(vim.keymap.del, 'n', '<Esc>')
--         vim.cmd('echo ""')
--     end
--
--     local msg = { { '-- RESIZE MODE -- (>/< width, +/- height, Esc: exit)', 'ModeMsg' } }
--     for key, cmd in pairs(resize_keys) do
--         vim.keymap.set('n', key, function()
--             vim.cmd(cmd .. step)
--             vim.api.nvim_echo(msg, false, {})
--         end, { nowait = true, silent = true })
--     end
--     vim.keymap.set('n', '<Esc>', exit_resize_mode, { nowait = true, silent = true })
--     vim.api.nvim_echo(msg, false, {})
-- end
--
-- vim.keymap.set('n', '<leader>r', enter_resize_mode, { desc = "Enter resize mode" })
--
-- shift l/h for tabbing between buffers
vim.keymap.set("n", "<S-l>", ":bnext<CR>", { silent = true })
vim.keymap.set("n", "<S-h>", ":bprev<CR>", { silent = true })

local tidal = require("nvim-tidal")
vim.keymap.set({ "i", "n" }, "<M-e>", function()
    tidal.evaluate_block()
end, { desc = "Tidal Evaluate Block" })
vim.keymap.set("n", "<leader>ts", function()
    tidal.start()
end, { desc = "Tidal Evaluate Block" })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "haskell",
    callback = function()
        vim.keymap.set({ "i", "n" }, "<C-S>", function()
            require("nvim-tidal").evaluate_block()
        end, { buffer = true, desc = "Tidal Evaluate Block" })
    end,
})


-- Disabled for now -> possibly use in place of toggleterm
-- function _G.set_terminal_keymaps()
--     local opts = {buffer = 0}
--     -- esc key to enter normal mode
--     vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
--     -- ctrl + W to enter window mode (skip the ctrl \ + ctrl n)
--     vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-W>]], { noremap=true, silent=true })
--     -- go to insert mode by default
--     vim.api.nvim_input('i')
-- end
-- vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')
--
-- -- auto-set to insert mode when switching to a terminal buffer
-- -- for some reason TermEnter doesn't seem to work
-- vim.cmd("autocmd BufWinEnter,WinEnter term://* startinsert")
--
-- local last_non_terminal_buf = nil
-- local last_terminal_buf = nil
-- vim.api.nvim_create_autocmd("BufEnter", {
--     callback = function()
--         local buftype = vim.bo.buftype
--         if buftype ~= "terminal" then
--             last_non_terminal_buf = vim.fn.bufnr()
--             print("terminal buf set to " .. vim.fn.bufnr()) else last_terminal_buf = vim.fn.bufnr() print("non-term buf set to " .. vim.fn.bufnr()) end end, }) function SwitchToLastNonTerminalBuffer()
--     print("switch to buffer: " .. last_non_terminal_buf)
--     if last_non_terminal_buf then
--         vim.cmd("buffer " .. last_non_terminal_buf)
--     end
-- end
-- function SwitchToLastTerminal()
--     print("switch to term: " .. last_terminal_buf)
--     if last_terminal_buf then
--         vim.cmd("buffer " .. last_terminal_buf)
--     end
-- end
--
--
-- vim.keymap.set({'n', 'i', 'v', 'x', 't'}, '<C-B>', SwitchToLastNonTerminalBuffer, { noremap = true, silent = false })
-- vim.keymap.set({'n', 'i', 'v', 'x', 't'}, '<C-T>', SwitchToLastTerminal, { noremap = true, silent = false })
--

-- <leader>bc "buffer clean": close every file buffer that git doesn't report as
-- staged or unstaged. Modified, unnamed and special (terminal, help, ...) buffers are kept.
local function clean_buffers()
    local root = vim.fn.systemlist('git -C ' .. vim.fn.shellescape(vim.fn.getcwd()) .. ' rev-parse --show-toplevel')
    if vim.v.shell_error ~= 0 or #root == 0 then
        vim.notify("bc: not in a git repository", vim.log.levels.WARN)
        return
    end
    root = root[1]

    local keep = {}
    for _, line in ipairs(vim.fn.systemlist('git -C ' .. vim.fn.shellescape(root) .. ' status --porcelain')) do
        local path = line:sub(4)
        -- renames are reported as "old -> new"; keep the destination
        path = path:match('%s%->%s(.*)$') or path
        path = path:gsub('^"(.*)"$', '%1')
        keep[vim.fn.fnamemodify(root .. '/' .. path, ':p')] = true
    end

    local closed = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local name = vim.api.nvim_buf_get_name(buf)
        if vim.api.nvim_buf_is_loaded(buf)
            and vim.bo[buf].buftype == ''
            and not vim.bo[buf].modified
            and name ~= ''
            and not keep[vim.fn.fnamemodify(name, ':p')]
        then
            vim.cmd('bdelete ' .. buf)
            closed = closed + 1
        end
    end
    vim.notify(string.format("bc: closed %d buffer(s)", closed))
end

vim.keymap.set('n', '<leader>bc', clean_buffers,
    { noremap = true, silent = true, desc = "Close buffers not in git status" })
