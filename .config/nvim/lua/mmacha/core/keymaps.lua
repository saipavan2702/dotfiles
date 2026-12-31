local map = vim.keymap.set
local silent = { silent = true }

vim.g.mapleader = " "
vim.g.maplocalleader = " "

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "moves lines down in visual selection" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "moves lines up in visual selection" })

map("n", "J", "mzJ`z")
map("n", "<C-d>", "<C-d>zz", { desc = "move down in buffer with cursor centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "move up in buffer with cursor centered" })
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Move through wrapped prose by screen line; counts still address real lines.
for _, key in ipairs({ "j", "k" }) do
    map({ "n", "x" }, key, function()
        return vim.v.count == 0 and "g" .. key or key
    end, { expr = true, silent = true, desc = "Move " .. (key == "j" and "down" or "up") .. " a screen line" })
end

map("v", "<", "<gv", silent)
map("v", ">", ">gv", silent)

-- Replace a visual selection without overwriting the yank register.
map("v", "p", '"_dp', silent)

map("n", "<leader>Y", [["+Y]], { desc = "Copy line to system clipboard" })

-- Some terminals send Cmd-C after a mouse drag. Ignore it so the trailing
-- "c" doesn't replace the selection and enter Insert mode.
map("x", "<D-c>", "<Nop>", {
    desc = "Ignore automatic terminal copy event",
    silent = true,
})

-- Delete without overwriting the yank register.
map({ "n", "v" }, "<leader>cd", [["_d]], { desc = "Delete without replacing yank" })

-- Escape Insert mode and clear search highlighting.
map("i", "<C-c>", "<Esc>")
map("n", "<C-c>", ":nohl<CR>", { desc = "Clear search hl", silent = true })
map("n", "Q", "<nop>")

-- Move between Neovim splits without a terminal multiplexer.
map("n", "<C-h>", "<C-w>h", { desc = "Focus left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right split" })

-- Keep the last yank when deleting one character.
map("n", "x", '"_x', silent)

map(
    "n",
    "<leader>cR",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
    { desc = "Replace word cursor is on globally" }
)

-- Make the current file executable without interpolating its name into a shell command.
map("n", "<leader>cx", function()
    local path = vim.api.nvim_buf_get_name(0)
    if path == "" then
        vim.notify("Save the file before making it executable", vim.log.levels.WARN)
        return
    end

    local function report_result(result)
        if result.code == 0 then
            vim.notify("Made executable: " .. vim.fn.fnamemodify(path, ":~"))
            return
        end

        local detail = vim.trim(result.stderr or "")
        vim.notify(detail ~= "" and detail or "chmod failed", vim.log.levels.ERROR)
    end

    vim.system({ "chmod", "+x", path }, { text = true }, vim.schedule_wrap(report_result))
end, { desc = "Make current file executable" })

-- Highlight yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        if vim.hl.hl_op then
            vim.hl.hl_op()
        else
            vim.hl.on_yank()
        end
    end,
})

-- Tabs and splits.
map("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>tn", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<leader>tp", "<cmd>tabprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>tf", "<cmd>tab split<CR>", { desc = "Current buffer in new tab" })
map("n", "<leader>sv", "<C-w>v", { desc = "Vertical split" })
map("n", "<leader>sh", "<C-w>s", { desc = "Horizontal split" })
map("n", "<leader>se", "<C-w>=", { desc = "Equal split sizes" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

map("n", "<leader>cp", function()
    local path = vim.fn.expand("%:~")
    vim.fn.setreg("+", path)
    print("File path copied to clipboard: " .. path)
end, { desc = "Copy file path to clipboard" })

-- Toggles
map("n", "<leader>lx", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })

map("n", "<leader>tw", function()
    vim.wo.wrap = not vim.wo.wrap
    vim.wo.linebreak = vim.wo.wrap
end, { desc = "Toggle word wrap" })

map("n", "<leader>ts", function()
    vim.wo.spell = not vim.wo.spell
end, { desc = "Toggle spelling" })

map("n", "<leader>cw", function()
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
end, { desc = "Trim trailing whitespace" })

-- Load the built-in undo tree on first use.
vim.api.nvim_create_user_command("UndotreeToggle", function()
    vim.cmd.packadd("nvim.undotree")
    vim.cmd.Undotree()
end, { desc = "Toggle native undo tree" })
map("n", "<leader>u", "<cmd>UndotreeToggle<CR>", { desc = "Toggle undo tree" })
