return {
    "tpope/vim-sleuth", -- detect indentation from existing files
    "nvim-lua/plenary.nvim", --lua functions that many plugins use
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                {
                    path = "${3rd}/plenary.nvim/lua",
                    words = { "plenary" },
                },
            },
        },
    },
}
