vim.g.netrw_banner = 0

-- line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- editing behavior
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.confirm = true
vim.opt.showmode = false
vim.opt.timeoutlen = 300

-- indentation
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false

-- backup and undo
vim.opt.swapfile = false
vim.opt.backup = false
local undodir = vim.fn.stdpath("state") .. "/undo"
if vim.fn.isdirectory(undodir) == 0 then
    vim.fn.mkdir(undodir, "p")
end
-- Keep old Vim undo files readable. New history goes in Neovim’s state directory.
vim.opt.undodir = { undodir, vim.fn.expand("~/.vim/undodir") }
vim.opt.undofile = true

-- search
vim.opt.inccommand = "split"
vim.opt.hlsearch = true

-- UI
vim.opt.background = "dark"
vim.opt.laststatus = 3
vim.opt.showtabline = 1
vim.opt.pumheight = 12
vim.opt.winborder = "rounded"
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

local function tabpage_title(tab)
    local ok, title = pcall(vim.api.nvim_tabpage_get_var, tab, "tab_title")
    if ok and type(title) == "string" and title ~= "" then
        return title
    end

    local win = vim.api.nvim_tabpage_get_win(tab)
    local buf = vim.api.nvim_win_get_buf(win)
    local name = vim.api.nvim_buf_get_name(buf)

    if name == "" then
        return "[No Name]"
    end

    local tail = vim.fn.fnamemodify(name, ":t")
    if tail ~= "" then
        return tail
    end

    return vim.fn.fnamemodify(name, ":h:t")
end

function _G.mmacha_tabline()
    local items = {}
    local current = vim.api.nvim_get_current_tabpage()

    for index, tab in ipairs(vim.api.nvim_list_tabpages()) do
        items[#items + 1] = "%" .. index .. "T"
        items[#items + 1] = tab == current and "%#TabLineSel#" or "%#TabLine#"
        local title = tabpage_title(tab):gsub("%%", "%%%%")
        items[#items + 1] = " " .. index .. ":" .. title .. " "
    end

    items[#items + 1] = "%#TabLineFill#%T"
    return table.concat(items)
end

vim.opt.tabline = "%!v:lua.mmacha_tabline()"

-- Start with all manual folds open.
vim.opt.foldenable = true
vim.opt.foldmethod = "manual"
vim.opt.foldlevel = 99
vim.opt.foldcolumn = "0"

-- window splits
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "screen"
vim.opt.sessionoptions =
    { "blank", "buffers", "curdir", "folds", "help", "tabpages", "winsize", "winpos", "terminal", "localoptions" }

-- misc
vim.opt.guicursor = ""
vim.opt.isfname:append("@-@")
vim.opt.updatetime = 250
vim.opt.colorcolumn = ""
vim.opt.mouse = "a"

local core_options_group = vim.api.nvim_create_augroup("UserCoreOptions", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermClose" }, {
    group = core_options_group,
    desc = "Refresh files changed by external tools",
    callback = function()
        if vim.bo.buftype == "" and vim.fn.getcmdwintype() == "" then
            vim.cmd.checktime()
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    group = core_options_group,
    pattern = { "gitcommit", "markdown", "text" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
        vim.opt_local.spell = true
        vim.opt_local.textwidth = 80
    end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    group = core_options_group,
    desc = "Return to the last cursor position",
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local line_count = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= line_count then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
