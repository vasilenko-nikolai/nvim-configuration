vim.lsp.config("*", {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.config("pyright", {
    settings = {
        pyright = { disableOrganizeImports = true },
        python = { analysis = {
            typeCheckingMode = "basic",
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
            diagnosticMode = "openFilesOnly",
        } },
    },
    before_init = function(_, config)
        -- Prefer an activated environment, then the project's local environment.
        local env = vim.env.VIRTUAL_ENV
        if not env and config.root_dir then
            for _, name in ipairs({ ".venv", "venv" }) do
                local candidate = config.root_dir .. "/" .. name
                if vim.fn.executable(candidate .. "/bin/python") == 1 then
                    env = candidate
                    break
                end
            end
        end
        if env then
            config.settings.python.pythonPath = env .. "/bin/python"
        end
    end,
})
vim.lsp.config("ruff", {
    on_attach = function(client)
        client.server_capabilities.hoverProvider = false
    end,
})
vim.lsp.config("gopls", {
    settings = { gopls = { gofumpt = true } },
})

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})
require("config.format")
