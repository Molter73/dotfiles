local utils = require('lsp.utils')

local group = utils.get_formatter_group()
vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = { 'go' },
    callback = function()
        vim.api.nvim_create_autocmd('BufWritePre', {
            group = group,
            buffer = 0,
            callback = function()
                local params = vim.lsp.util.make_range_params()
                params.context = { only = { "source.organizeImports" } }
                -- Taken from https://github.com/golang/tools/blob/master/gopls/doc/vim.md#neovim-imports
                --
                -- buf_request_sync defaults to a 1000ms timeout. Depending on your
                -- machine and codebase, you may want longer. Add an additional
                -- argument after params if you find that you have to write the file
                -- twice for changes to be saved.
                -- E.g., vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
                local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params)
                for cid, res in pairs(result or {}) do
                    for _, r in pairs(res.result or {}) do
                        if r.edit then
                            local enc = (vim.lsp.get_clients({ id = cid }) or {}).offset_encoding or "utf-16"
                            vim.lsp.util.apply_workspace_edit(r.edit, enc)
                        end
                    end
                end
                utils.format({ async = false })
            end
            ,
        })
    end,
})

local opts = {
    on_attach = function(client, bufnr)
        if client.server_capabilities.inlayHintProvider then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end
        utils.on_attach(client, bufnr)
    end,
    settings = {
        gopls = {
            ['ui.inlayhint.hints'] = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                ignoredError = true,
                parameterNames = true,
                rangeVariableTypes = true,
            }
        }
    }
}

vim.lsp.config('gopls', opts)
vim.lsp.enable('gopls')
