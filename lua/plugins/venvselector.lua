return {
    {
      "linux-cultist/venv-selector.nvim",
      dependencies = {
        { "nvim-telescope/telescope.nvim", branch = "0.1.x", dependencies = { "nvim-lua/plenary.nvim" } },
      },
      ft = "python",
      opts = {},
      keys = {
        { "<leader>sv", "<cmd>VenvSelect<cr>", desc = "Select Virtualenv", mode = "n" },
      },
    }
}
