local M = {}
local servers = { python = "ruff", go = "gopls", gomod = "gopls", gowork = "gopls" }

function M.organize_imports(bufnr)
    local name = servers[vim.bo[bufnr].filetype]
    if not name then return end
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, name = name })) do
        if client:supports_method("textDocument/codeAction") then
            local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
            params.context = { only = { "source.organizeImports" }, diagnostics = {} }
            local response = client:request_sync("textDocument/codeAction", params, 2000, bufnr)
            for _, action in ipairs(response and response.result or {}) do
                if not action.disabled then
                    if not action.edit and client:supports_method("codeAction/resolve") then
                        local resolved = client:request_sync("codeAction/resolve", action, 2000, bufnr)
                        action = resolved and resolved.result or action
                    end
                    if action.edit then
                        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                    end
                    if action.command then
                        local command = type(action.command) == "table" and action.command or action
                        client:request_sync("workspace/executeCommand", command, 2000, bufnr)
                    end
                end
            end
        end
    end
end

function M.format(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    local name = servers[vim.bo[bufnr].filetype]
    if not name then return end
    vim.lsp.buf.format({ bufnr = bufnr, name = name, async = false, timeout_ms = 2000 })
end

return M
