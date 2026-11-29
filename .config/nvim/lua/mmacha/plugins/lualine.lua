return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    config = function()
        local lualine = require("lualine")
        local lazy_status = require("lazy.status")

        local function hide_in_width()
            return vim.fn.winwidth(0) > 80
        end

        local mode = {
            "mode",
            fmt = function(str)
                return " " .. str
            end,
            padding = { left = 1, right = 1 },
        }

        local branch = {
            "branch",
            icon = "",
        }

        local diff = {
            "diff",
            symbols = { added = " ", modified = " ", removed = " " },
            cond = hide_in_width,
        }

        local diagnostics = {
            "diagnostics",
            sources = { "nvim_diagnostic" },
            symbols = { error = " ", warn = " ", info = " ", hint = "󰠠 " },
            cond = hide_in_width,
        }

        local filename = {
            "filename",
            file_status = true,
            path = 1,
            symbols = {
                modified = " ●",
                readonly = " 󰌾",
                unnamed = "[No Name]",
            },
        }

        local lazy_updates = {
            lazy_status.updates,
            cond = lazy_status.has_updates,
        }

        local lazy_extension = {
            sections = {
                lualine_a = {
                    function()
                        return "lazy 💤"
                    end,
                },
                lualine_b = {
                    {
                        function()
                            local stats = require("lazy").stats()
                            return "loaded: " .. stats.loaded .. "/" .. stats.count
                        end,
                        separator = { right = "" },
                        color = function()
                            if (vim.g.colors_name or ""):match("^tokyonight") then
                                local colors = require("tokyonight.colors").setup()
                                return { fg = colors.fg_dark, bg = colors.bg_popup }
                            end
                        end,
                    },
                },
                lualine_c = { lazy_updates },
                lualine_z = {
                    {
                        function()
                            return os.date("%H:%M")
                        end,
                        icon = "",
                    },
                },
            },
            filetypes = { "lazy" },
        }

        lualine.setup({
            options = {
                icons_enabled = true,
                theme = "auto",
                globalstatus = true,
                component_separators = { left = "|", right = "|" },
                section_separators = { left = "", right = "" },
                disabled_filetypes = {
                    statusline = { "snacks_dashboard", "dashboard", "alpha" },
                },
            },
            sections = {
                lualine_a = { mode },
                lualine_b = { branch, diff },
                lualine_c = { filename },
                lualine_x = { diagnostics, lazy_updates, "filetype" },
                lualine_y = { "progress" },
                lualine_z = { "location" },
            },
            inactive_sections = {
                lualine_a = {},
                lualine_b = {},
                lualine_c = { filename },
                lualine_x = { "location" },
                lualine_y = {},
                lualine_z = {},
            },
            extensions = { lazy_extension, "mason", "quickfix", "fugitive", "oil" },
        })
    end,
}
