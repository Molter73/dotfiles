local utils = require('lsp.utils')

local function project_venv_python()
    local root = vim.fs.root(vim.fn.getcwd(), '.git') or vim.fn.getcwd()
    local name = vim.fn.fnamemodify(root, ':t')

    local worktrees = vim.fn.expand('~/worktrees/')
    if root:sub(1, #worktrees) == worktrees then
        name = vim.fn.fnamemodify(vim.fn.fnamemodify(root, ':h'), ':t')
    end

    local python = vim.fn.expand('~/venvs/' .. name .. '/bin/python')
    if vim.fn.executable(python) == 1 then
        return python
    end
end

vim.lsp.config('basedpyright', {
    on_attach = utils.on_attach,
    cmd = { 'uvx', '--from', 'basedpyright', 'basedpyright-langserver', '--stdio' },
    settings = {
        basedpyright = {
            analysis = {
                typeCheckingMode = 'standard',
            }
        },
        python = {
            pythonPath = project_venv_python(),
        },
    },
})

vim.lsp.config('ruff', {
    on_attach = function(_, bufnr)
        local opts = { noremap = true, silent = true, buffer = bufnr }

        opts['desc'] = 'Code Action'
        vim.keymap.set({ 'n', 'v' }, '<Leader>ca', vim.lsp.buf.code_action, opts)
        opts['desc'] = 'Format buffer'
        vim.keymap.set({ 'n', 'v' }, '<Leader>fr', function() utils.format({ async = false }) end, opts)
    end,
})

local group = utils.get_formatter_group()
vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'python',
    callback = function()
        vim.api.nvim_create_autocmd('BufWritePre', {
            group = group,
            buffer = 0,
            callback = function()
                utils.format({
                    async = false,
                    filter = function(client) return client.name ~= 'basedpyright' end,
                })
            end,
        })
    end,
})

vim.lsp.enable({ 'basedpyright', 'ruff' })
