return {
    "obsidian-nvim/obsidian.nvim",
    version = "v3.16.10",
    event = {
        "BufReadPre " .. vim.fn.expand("~/killermacha") .. "/*.md",
        "BufNewFile " .. vim.fn.expand("~/killermacha") .. "/*.md",
    },
    cmd = "Obsidian",
    dependencies = { "folke/snacks.nvim" },
    opts = {
        legacy_commands = false,
        workspaces = {
            { name = "killermacha", path = "~/killermacha" },
        },
        picker = { name = "snacks.picker" },
        templates = { folder = "Templates", date_format = "YYYY-MM-DD", time_format = "HH:mm" },
        attachments = { folder = "attachments" },
        -- Preserve catalog properties; render-markdown already handles note styling.
        frontmatter = { enabled = false },
        ui = { enable = false },
    },
}
