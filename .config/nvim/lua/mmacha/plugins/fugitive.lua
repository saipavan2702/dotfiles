return {
    {
        "tpope/vim-fugitive",
        config = function()
            vim.keymap.set("n", "<leader>gg", "<cmd>tabnew | Git | only<cr>", { desc = "Fugitive fullscreen tab" })

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("myFugitive", {}),
                pattern = "fugitive",
                callback = function(event)
                    local opts = { buffer = event.buf }
                    vim.keymap.set("n", "<leader>gP", "<cmd>Git push<cr>", opts)
                    vim.keymap.set("n", "<leader>gU", "<cmd>Git pull --rebase<cr>", opts)
                    vim.keymap.set("n", "<leader>gT", ":Git push -u origin ", opts)
                end,
            })
        end,
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            on_attach = function(bufnr)
                local gs = package.loaded.gitsigns

                local function map(mode, key, action, desc)
                    vim.keymap.set(mode, key, action, { buffer = bufnr, desc = desc })
                end

                -- Navigation
                map("n", "]h", function()
                    gs.nav_hunk("next")
                end, "Next Hunk")
                map("n", "[h", function()
                    gs.nav_hunk("prev")
                end, "Prev Hunk")

                -- Actions
                map("n", "<leader>gs", gs.stage_hunk, "Stage/unstage hunk")
                map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")

                map("v", "<leader>gs", function() -- stage selected hunk
                    gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Stage/unstage hunk")
                map("v", "<leader>gr", function() -- reset selected hunk
                    gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Reset hunk")

                map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
                map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
                map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
                map("n", "<leader>gbl", function()
                    gs.blame_line({ full = true })
                end, "Blame line")
                map("n", "<leader>gB", gs.toggle_current_line_blame, "Toggle line blame")
                map("n", "<leader>gd", gs.diffthis, "Diff this")
                map("n", "<leader>gD", function()
                    gs.diffthis("~")
                end, "Diff this ~")

                -- Text object
                map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Gitsigns select hunk")
            end,
        },
    },
    {
        "sindrets/diffview.nvim",
        cmd = {
            "DiffviewOpen",
            "DiffviewClose",
            "DiffviewFileHistory",
            "DiffviewToggleFiles",
            "DiffviewFocusFiles",
            "DiffviewRefresh",
        },
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = {
            { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Open Diffview" },
            { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
            { "<leader>gh", "<cmd>DiffviewFileHistory<cr>", desc = "Git History" },
            { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "Current File History" },
        },
        opts = {
            enhanced_diff_hl = true,
            hooks = {
                view_opened = function(view)
                    local label = "Diffview"
                    local ok, class_name = pcall(function()
                        return view.class:name()
                    end)

                    if ok and tostring(class_name):find("FileHistory") then
                        label = "History"
                    end

                    pcall(vim.api.nvim_tabpage_set_var, view.tabpage, "tab_title", label)
                end,
            },
            view = {
                default = {
                    layout = "diff2_horizontal",
                },
                file_history = {
                    layout = "diff2_horizontal",
                },
                merge_tool = {
                    layout = "diff3_horizontal",
                    disable_diagnostics = true,
                    winbar_info = true,
                },
            },
            file_panel = {
                listing_style = "tree",
                tree_options = {
                    flatten_dirs = true,
                    folder_statuses = "only_folded",
                },
                win_config = {
                    position = "left",
                    width = 36,
                },
            },
            file_history_panel = {
                win_config = {
                    position = "bottom",
                    height = 16,
                },
            },
        },
    },
}
