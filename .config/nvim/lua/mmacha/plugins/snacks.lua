local excluded = { ".git", "node_modules", "dist", "build" }

local function current_dir()
    local name = vim.api.nvim_buf_get_name(0)
    return name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
end

local function clean_opts(opts)
    if type(opts) ~= "table" or opts.items or opts.sections then
        return {}
    end

    return opts
end

local function picker()
    return require("snacks").picker
end

local file_defaults = { hidden = true, ignored = false, exclude = excluded }

local function file_opts(opts)
    return vim.tbl_deep_extend("force", {}, file_defaults, clean_opts(opts))
end

local function find_files(opts)
    picker().files(file_opts(opts))
end

local function live_grep(opts)
    picker().grep(file_opts(opts))
end

local function recent_files(opts)
    picker().recent(clean_opts(opts))
end

local function dashboard_status()
    local ok, lazy_stats = pcall(require, "lazy.stats")
    local time = os.date("%I:%M %p")

    if not ok then
        return {
            align = "center",
            text = {
                { " " .. time, hl = "footer" },
            },
        }
    end

    local stats = lazy_stats.stats()
    local ms = math.floor(stats.startuptime * 100 + 0.5) / 100

    return {
        align = "center",
        text = {
            { " " .. time, hl = "footer" },
            { "  •  ", hl = "footer" },
            { "Neovim loaded ", hl = "footer" },
            { stats.loaded .. "/" .. stats.count, hl = "special" },
            { " plugins in ", hl = "footer" },
            { ms .. "ms", hl = "special" },
        },
    }
end

return {
    -- HACK: docs @ https://github.com/folke/snacks.nvim/blob/main/docs
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        -- NOTE: Options
        opts = {
            styles = {
                input = {
                    keys = {
                        n_esc = { "<C-c>", { "cmp_close", "cancel" }, mode = "n", expr = true },
                        i_esc = { "<C-c>", { "cmp_close", "stopinsert" }, mode = "i", expr = true },
                    },
                },
            },
            -- Snacks Modules
            bigfile = {
                enabled = true,
            },
            input = {
                enabled = true,
            },
            quickfile = {
                enabled = true,
                exclude = { "latex" },
            },
            -- HACK: read picker docs @ https://github.com/folke/snacks.nvim/blob/main/docs/picker.md
            picker = {
                enabled = true,
                ui_select = true,
                matcher = {
                    frecency = true,
                    cwd_bonus = false,
                    sort_empty = true,
                },
                formatters = {
                    file = {
                        filename_first = true,
                        filename_only = false,
                        icon_width = 2,
                    },
                },
                sources = {
                    files = vim.deepcopy(file_defaults),
                    grep = vim.deepcopy(file_defaults),
                    explorer = vim.deepcopy(file_defaults),
                },
                win = {
                    input = {
                        keys = { ["<Esc>"] = { "close", mode = { "n", "i" } } },
                    },
                },
                layout = {
                    preset = function()
                        return vim.o.columns < 120 and "vertical" or "default"
                    end,
                    cycle = false,
                },
            },
            dashboard = {
                enabled = true,
                sections = {
                    { section = "header" },
                    { section = "keys", gap = 1, padding = 1 },
                    dashboard_status,
                },
                preset = {
                    pick = function(cmd, opts)
                        if cmd == "files" then
                            find_files(opts)
                        elseif cmd == "live_grep" then
                            live_grep(opts)
                        elseif cmd == "oldfiles" then
                            recent_files(opts)
                        else
                            picker()[cmd](clean_opts(opts))
                        end
                    end,
                    keys = {
                        {
                            icon = " ",
                            key = "f",
                            desc = "Find File",
                            action = function()
                                find_files()
                            end,
                        },
                        {
                            icon = " ",
                            key = "F",
                            desc = "Find Here",
                            action = function()
                                find_files({ cwd = current_dir() })
                            end,
                        },
                        {
                            icon = " ",
                            key = "g",
                            desc = "Find Text",
                            action = function()
                                live_grep()
                            end,
                        },
                        {
                            icon = " ",
                            key = "r",
                            desc = "Recent Files",
                            action = function()
                                recent_files()
                            end,
                        },
                        {
                            icon = " ",
                            key = "c",
                            desc = "Config",
                            action = function()
                                find_files({ cwd = vim.fn.stdpath("config") })
                            end,
                        },
                        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
                        { icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy" },
                        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
                    },
                    header = [[
 ██╗  ██╗██╗██╗     ██╗     ███████╗██████╗ ███╗   ███╗ █████╗  ██████╗██╗  ██╗ █████╗
 ██║ ██╔╝██║██║     ██║     ██╔════╝██╔══██╗████╗ ████║██╔══██╗██╔════╝██║  ██║██╔══██╗
 █████╔╝ ██║██║     ██║     █████╗  ██████╔╝██╔████╔██║███████║██║     ███████║███████║
 ██╔═██╗ ██║██║     ██║     ██╔══╝  ██╔══██╗██║╚██╔╝██║██╔══██║██║     ██╔══██║██╔══██║
 ██║  ██╗██║███████╗███████╗███████╗██║  ██║██║ ╚═╝ ██║██║  ██║╚██████╗██║  ██║██║  ██║
 ╚═╝  ╚═╝╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝]],
                },
            },
        },
        config = function(_, opts)
            require("snacks").setup(opts)

            -- FileType can receive a symlink path while the buffer name is resolved.
            -- Let Snacks classify the actual buffer instead of missing big files.
            vim.filetype.add({
                pattern = {
                    [".+"] = {
                        function(path, buf)
                            if not buf or vim.bo[buf].filetype == "bigfile" then
                                return
                            end
                            local name = vim.api.nvim_buf_get_name(buf)
                            if vim.fs.normalize(path) == vim.fs.normalize(name) then
                                return
                            end
                            local resolved = vim.uv.fs_realpath(path)
                            if resolved and resolved == vim.uv.fs_realpath(name) then
                                local ft = vim.filetype.match({ buf = buf })
                                return ft == "bigfile" and ft or nil
                            end
                        end,
                        { priority = 1000 },
                    },
                },
            })

            vim.api.nvim_create_user_command("FindFiles", function()
                find_files()
            end, { desc = "Find files" })

            vim.api.nvim_create_user_command("FindFilesHere", function()
                find_files({ cwd = current_dir() })
            end, { desc = "Find files in current file directory" })

            vim.api.nvim_create_user_command("FindConfigFiles", function()
                find_files({ cwd = vim.fn.stdpath("config") })
            end, { desc = "Find Neovim config files" })

            vim.api.nvim_create_user_command("FindText", function()
                live_grep()
            end, { desc = "Live grep" })
        end,
        keys = {
            { "<leader>pf", find_files, desc = "Find files" },
            {
                "<leader>pF",
                function()
                    find_files({ cwd = current_dir() })
                end,
                desc = "Find files beside current file",
            },
            {
                "<leader>pc",
                function()
                    find_files({ cwd = vim.fn.stdpath("config") })
                end,
                desc = "Find config files",
            },
            { "<leader>ps", live_grep, desc = "Search text" },
            { "<leader>pr", recent_files, desc = "Recent files" },
            {
                "<leader>pb",
                function()
                    picker().buffers()
                end,
                desc = "Open buffers",
            },
            {
                "<leader>pg",
                function()
                    picker().git_files()
                end,
                desc = "Git files",
            },
            {
                "<leader>pR",
                function()
                    picker().resume()
                end,
                desc = "Resume picker",
            },
            {
                "<leader>pd",
                function()
                    picker().diagnostics()
                end,
                desc = "Workspace diagnostics",
            },
            {
                "<leader>pl",
                function()
                    picker().lines()
                end,
                desc = "Search current buffer",
            },
            {
                "<leader>pC",
                function()
                    picker().commands()
                end,
                desc = "Commands",
            },
            {
                "<leader>pw",
                function()
                    picker().grep_word(file_opts())
                end,
                mode = { "n", "x" },
                desc = "Search word or selection",
            },
            {
                "<leader>pW",
                function()
                    picker().grep_word(file_opts({ search = vim.fn.expand("<cWORD>") }))
                end,
                desc = "Search WORD",
            },
            {
                "<leader>pk",
                function()
                    picker().keymaps()
                end,
                desc = "Search shortcuts",
            },
            {
                "<leader>ph",
                function()
                    picker().help()
                end,
                desc = "Help pages",
            },
            {
                "<leader>gL",
                function()
                    require("snacks").lazygit()
                end,
                desc = "Lazygit",
            },
            {
                "<leader>gl",
                function()
                    require("snacks").lazygit.log()
                end,
                desc = "Lazygit log",
            },
            {
                "<leader>gbr",
                function()
                    picker().git_branches()
                end,
                desc = "Switch Git branch",
            },
            {
                "<leader>fr",
                function()
                    require("snacks").rename.rename_file()
                end,
                desc = "Rename file",
            },
            {
                "<leader>bd",
                function()
                    require("snacks").bufdelete()
                end,
                desc = "Close buffer",
            },
            {
                "<leader>th",
                function()
                    picker().colorschemes()
                end,
                desc = "Choose theme",
            },
        },
    },
}
