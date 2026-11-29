return {
    {
        "Amansingh-afk/milli.nvim",
        enabled = false, -- Saved for later; no dashboard or screensaver integration.
    },
    {
        "Bekaboo/dropbar.nvim",
        lazy = false,
        opts = {},
        keys = {
            {
                "<leader>;",
                function()
                    require("dropbar.api").pick()
                end,
                desc = "Pick breadcrumb",
            },
        },
    },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            win = { border = "rounded" },
            spec = {
                { "<leader>b", group = "buffers" },
                { "<leader>c", group = "code / competitive programming" },
                { "<leader>f", group = "files" },
                { "<leader>g", group = "git" },
                { "<leader>gb", group = "blame / branches" },
                { "<leader>h", group = "bookmarks" },
                { "<leader>l", group = "language tools" },
                { "<leader>p", group = "pick / search / paste" },
                { "<leader>s", group = "splits" },
                { "<leader>t", group = "tabs / toggles / theme" },
                { "<leader>w", group = "sessions" },
            },
        },
    },
}
