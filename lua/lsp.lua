-- Formatters
local null_ls = require("null-ls")
null_ls.setup({
    sources = {
        null_ls.builtins.formatting.black,
        null_ls.builtins.formatting.isort,
    },
})

-- LSP
-- nvim-lspconfig ships lsp/pyright.lua with disableTaggedHints = true, which suppresses
-- the Unnecessary-tagged hints that dim unused variables/imports. Its rtp entry wins the
-- merge over our own lsp/pyright.lua, so override it here (vim.lsp.config takes priority).
vim.lsp.config('pyright', {
    settings = { pyright = { disableTaggedHints = false } },
})

vim.lsp.config('yamlls', {
    settings = {
        yaml = {
            customTags = {
                "!include scalar",
                "!include_text scalar",
                "!include_concat sequence",
                "!rel_path scalar",
            },
        },
    },
})

-- TypeScript: respect the project's own node_modules/typescript version.
-- - TS >= 7 (or none installed): tsgo, via the native LSP built into `tsc`
-- - TS < 7: ts_ls, which runs the project's tsserver.js (removed in TS 7)

---@return integer|nil major, string|nil tsc_path
local function local_typescript(path)
    for dir in vim.fs.parents(path .. '/_') do
        local pkg = dir .. '/node_modules/typescript/package.json'
        if vim.uv.fs_stat(pkg) then
            local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), '\n'))
            local major = ok and tonumber((data.version or ''):match('^(%d+)')) or nil
            return major, dir .. '/node_modules/.bin/tsc'
        end
    end
end

local function uses_legacy_ts(bufnr)
    local major = local_typescript(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
    return major ~= nil and major < 7
end

local tsgo_root_dir = vim.lsp.config.tsgo.root_dir
vim.lsp.config('tsgo', {
    cmd = function(dispatchers, config)
        local major, local_tsc = local_typescript(config.root_dir or vim.fn.getcwd())
        local tsc = (major and major >= 7) and local_tsc or 'tsc'
        return vim.lsp.rpc.start({ tsc, '--lsp', '--stdio' }, dispatchers)
    end,
    root_dir = function(bufnr, on_dir)
        if not uses_legacy_ts(bufnr) then
            tsgo_root_dir(bufnr, on_dir)
        end
    end,
})

local ts_ls_root_dir = vim.lsp.config.ts_ls.root_dir
vim.lsp.config('ts_ls', {
    root_dir = function(bufnr, on_dir)
        if uses_legacy_ts(bufnr) then
            ts_ls_root_dir(bufnr, on_dir)
        end
    end,
})

vim.lsp.enable({
    'pyright',
    'tsgo',
    'ts_ls',
    'hls',
    'lua_ls',
    'jsonls',
    'purescriptls',
    'yamlls',
})

if os.getenv("JAMIE_USES_RUST") == "TRUE" then
    vim.lsp.enable({ 'rust_analyzer' })
end
