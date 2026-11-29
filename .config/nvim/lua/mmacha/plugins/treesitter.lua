local parsers = {
    "astro",
    "bash",
    "c",
    "cpp",
    "css",
    "dockerfile",
    "gitignore",
    "go",
    "gomod",
    "gosum",
    "graphql",
    "html",
    "http",
    "java",
    "javascript",
    "json",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "prisma",
    "python",
    "query",
    "regex",
    "ron",
    "rust",
    "sql",
    "svelte",
    "tsx",
    "typescript",
    "vim",
    "vimdoc",
    "vue",
    "yaml",
}

local function start_treesitter(args)
    if vim.bo[args.buf].buftype ~= "" or vim.bo[args.buf].filetype == "bigfile" then
        return
    end

    local filetype = vim.bo[args.buf].filetype
    local language = vim.treesitter.language.get_lang(filetype)

    if not language then
        return
    end

    -- `vim.treesitter.highlighter.active` is an internal implementation detail
    -- and changed across Neovim releases. `vim.treesitter.start` is idempotent
    -- for an attached buffer, so avoid depending on that private table.
    local ok = pcall(vim.treesitter.start, args.buf, language)
    if not ok then
        return
    end

    local has_indents, indent_query = pcall(vim.treesitter.query.get, language, "indents")
    if has_indents and indent_query then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local treesitter = require("nvim-treesitter")

            treesitter.setup()
            vim.treesitter.language.register("bash", "zsh")

            vim.api.nvim_create_user_command("TSInstallConfigured", function()
                if vim.fn.executable("tree-sitter") == 0 then
                    vim.notify("tree-sitter CLI is required; run brew install tree-sitter", vim.log.levels.WARN)
                    return
                end

                treesitter.install(parsers, { summary = true })
            end, { desc = "Install configured Treesitter parsers" })

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                pattern = "*",
                callback = start_treesitter,
            })
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        lazy = false,
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = {
                    lookahead = true,
                    selection_modes = {
                        ["@function.outer"] = "V",
                        ["@class.outer"] = "V",
                    },
                },
                move = { set_jumps = true },
            })

            for key, capture in pairs({
                af = "@function.outer",
                ["if"] = "@function.inner",
                ac = "@class.outer",
                ic = "@class.inner",
                aa = "@parameter.outer",
                ia = "@parameter.inner",
            }) do
                vim.keymap.set({ "x", "o" }, key, function()
                    require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
                end, { desc = "Select " .. capture:sub(2) })
            end

            for key, method in pairs({
                ["]f"] = "goto_next_start",
                ["[f"] = "goto_previous_start",
                ["]F"] = "goto_next_end",
                ["[F"] = "goto_previous_end",
            }) do
                vim.keymap.set({ "n", "x", "o" }, key, function()
                    require("nvim-treesitter-textobjects.move")[method]("@function.outer", "textobjects")
                end, { desc = method:gsub("_", " ") .. " of function" })
            end
        end,
    },
    {
        "windwp/nvim-ts-autotag",
        ft = { "html", "xml", "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte" },
        opts = {
            opts = {
                enable_close = true,
                enable_rename = true,
                enable_close_on_slash = false,
            },
        },
    },
}
