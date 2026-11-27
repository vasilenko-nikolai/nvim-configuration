return {
    {
        'nvim-telescope/telescope.nvim', tag = '0.1.8',
       dependencies = { 'nvim-lua/plenary.nvim' },
        config = function()
            local telescope = require('telescope')
            local default_ignore_patterns = { "^.git/", "__pycache__/", "%.pyc$" }
            -- VenvSelect also uses Telescope, so exclude environments only from file searches.
            local search_ignore_patterns = vim.list_extend(
                vim.deepcopy(default_ignore_patterns),
                { "%.venv/", "venv/" }
            )

            telescope.setup({
                defaults = {
                    file_ignore_patterns = default_ignore_patterns,
                },
                pickers = {
                    find_files = { file_ignore_patterns = search_ignore_patterns },
                    live_grep = { file_ignore_patterns = search_ignore_patterns },
                    grep_string = { file_ignore_patterns = search_ignore_patterns },
                },
            })
        end,
    }
}
