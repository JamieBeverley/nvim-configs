vim.opt.title = true
vim.opt.titlestring = jamie_utils.project_title()

vim.o.number = true
-- Relative numbers within 12 lines of the cursor, absolute beyond (and on the cursor line)
-- - relativenumber stays on so the column redraws as the cursor moves
vim.o.relativenumber = true
vim.o.statuscolumn = "%s%=%{v:virtnum ? '' : (v:relnum && v:relnum <= 9 ? v:relnum : v:lnum)} "
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.smartindent = true
vim.o.termguicolors = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.cmd('syntax enable')
vim.cmd('filetype plugin indent on')
vim.opt.fileformat = "unix"
vim.opt.splitright = true

-- folding
vim.opt.foldmethod = "indent"
vim.opt.foldlevelstart = 99 -- don't fold close all by default

-- required for bufferline
vim.opt.termguicolors = true

-- advised for nvim-tree
vim.g.loaded_netrw = 1

-- all yank/delete/put commands to use clipboard
vim.cmd('set clipboard=unnamedplus')

-- auto-format on save
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    callback = function()
        vim.lsp.buf.format()
    end,
})

vim.filetype.add({
    pattern = {
        ['.*%.py%.j2'] = 'python',
        ['.*%.sql%.j2'] = 'sql',
    }
})

vim.filetype.add({
    extension = {
        tidal = "haskell",
    }
})

vim.filetype.add({
    extension = {
        todo = "markdown",
    }
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function()
        vim.opt_local.colorcolumn = "79"
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function()
        vim.opt_local.shiftwidth = 2
        vim.opt_local.tabstop = 2
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "text", "gitcommit", "rst" },
    callback = function()
        vim.opt_local.spell = true
        vim.opt_local.spelllang = "en_us,en_gb"
    end,
})



-- disable copilot by default
vim.g.copilot_enabled = 0
