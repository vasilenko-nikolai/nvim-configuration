return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            ts.setup({})
            if vim.fn.executable("tree-sitter") == 1 then
                ts.install({ "python", "go", "gomod", "gowork", "gosum", "lua", "bash",
                    "markdown", "markdown_inline", "json", "toml", "yaml" })
            else
                vim.schedule(function()
                    vim.notify("Install tree-sitter-cli >= 0.26.1 to install/update parsers", vim.log.levels.WARN)
                end)
            end
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
                callback = function(event)
                    -- Parser installation is asynchronous; use syntax fallback until available.
                    pcall(vim.treesitter.start, event.buf)
                end,
            })
        end,
    },
}
