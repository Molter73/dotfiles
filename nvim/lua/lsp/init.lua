local utils = require('lsp.utils')

local group = utils.get_formatter_group()
vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = {
        'lua',
        'rust',
        'html',
        'c',
        'cpp',
    },
    callback = function()
        vim.api.nvim_create_autocmd('BufWritePre', {
            group = group,
            buffer = 0,
            callback = function()
                utils.format({ async = false })
            end
        })
    end,
})

require('lsp.ansiblels')
require('lsp.clangd')
require('lsp.go')
require('lsp.lua')
require('lsp.python')
require('lsp.rust')

-- LSPs with simple configurations
vim.lsp.config('cssls', { capabilities = utils.capabilities.snippetSupport })
vim.lsp.config('html', { capabilities = utils.capabilities.snippetSupport })
vim.lsp.config('neocmake', { capabilities = utils.capabilities.snippetSupport })

vim.lsp.config('yamlls', {
    settings = {
        yaml = {
            schemas = {
                ["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*"
            }
        }
    },
    init_options = { sessionToken = "" },
})

vim.lsp.config('gh_actions_ls', {
    cmd = {
        'actions-languageserver',
        '--stdio',
    },
})


vim.lsp.enable({
    'bashls',
    'gh_actions_ls',
    'ocamllsp',
    'yamlls',
})
