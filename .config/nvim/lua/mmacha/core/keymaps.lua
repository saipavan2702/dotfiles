local opts = { noremap = true, silent = true }

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "moves lines down in visual selection" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "moves lines up in visual selection" })

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "move down in buffer with cursor centered" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "move up in buffer with cursor centered" })
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Move through wrapped prose by screen line; counts still address real lines.
for _, key in ipairs({ "j", "k" }) do
    vim.keymap.set({ "n", "x" }, key, function()
        return vim.v.count == 0 and "g" .. key or key
    end, { expr = true, silent = true, desc = "Move " .. (key == "j" and "down" or "up") .. " a screen line" })
end

vim.keymap.set("v", "<", "<gv", opts)
vim.keymap.set("v", ">", ">gv", opts)

-- Replace a visual selection without overwriting the yank register.
vim.keymap.set("v", "p", '"_dp', opts)

-- Copies or Yank to system clipboard
vim.keymap.set("n", "<leader>Y", [["+Y]], { desc = "Copy line to system clipboard" })

-- The terminal input path can deliver Command-C after a mouse drag. Without an
-- explicit mapping Neovim treats the trailing `c` as the Visual change command,
-- deleting the selection and entering Insert mode. Ignore that automatic event
-- so the selection stays active and the user can choose y, "*y, or "+y.
vim.keymap.set("x", "<D-c>", "<Nop>", {
    desc = "Ignore automatic terminal copy event",
    silent = true,
})

-- Delete without overwriting the yank register.
vim.keymap.set({ "n", "v" }, "<leader>cd", [["_d]], { desc = "Delete without replacing yank" })

-- Escape Insert mode and clear search highlighting.
vim.keymap.set("i", "<C-c>", "<Esc>")
vim.keymap.set("n", "<C-c>", ":nohl<CR>", { desc = "Clear search hl", silent = true })
-- Unmaps Q in normal mode
vim.keymap.set("n", "Q", "<nop>")

-- Move between Neovim splits without a terminal multiplexer.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focus left split" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focus lower split" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focus upper split" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus right split" })

-- prevent x delete from registering when next paste
vim.keymap.set("n", "x", '"_x', opts)

-- Replace the word cursor is on globally
vim.keymap.set(
    "n",
    "<leader>cR",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
    { desc = "Replace word cursor is on globally" }
)

-- Make the current file executable without interpolating its name into a shell command.
vim.keymap.set("n", "<leader>cx", function()
    local path = vim.api.nvim_buf_get_name(0)
    if path == "" then
        vim.notify("Save the file before making it executable", vim.log.levels.WARN)
        return
    end

    vim.system({ "chmod", "+x", path }, { text = true }, function(result)
        vim.schedule(function()
            if result.code == 0 then
                vim.notify("Made executable: " .. vim.fn.fnamemodify(path, ":~"))
                return
            end

            local detail = vim.trim(result.stderr or "")
            vim.notify(detail ~= "" and detail or "chmod failed", vim.log.levels.ERROR)
        end)
    end)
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
vim.keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<leader>tn", "<cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set("n", "<leader>tp", "<cmd>tabprevious<CR>", { desc = "Previous tab" })
vim.keymap.set("n", "<leader>tf", "<cmd>tab split<CR>", { desc = "Current buffer in new tab" })
vim.keymap.set("n", "<leader>sv", "<C-w>v", { desc = "Vertical split" })
vim.keymap.set("n", "<leader>sh", "<C-w>s", { desc = "Horizontal split" })
vim.keymap.set("n", "<leader>se", "<C-w>=", { desc = "Equal split sizes" })
vim.keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

-- Copy filepath to the clipboard
vim.keymap.set("n", "<leader>cp", function()
    local filePath = vim.fn.expand("%:~") -- Gets the file path relative to the home directory
    vim.fn.setreg("+", filePath) -- Copy the file path to the clipboard register
    print("File path copied to clipboard: " .. filePath)
end, { desc = "Copy file path to clipboard" })

-- Preserve diagnostic styling while toggling all diagnostic decorations.
vim.keymap.set("n", "<leader>lx", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })

vim.keymap.set("n", "<leader>tw", function()
    vim.wo.wrap = not vim.wo.wrap
    vim.wo.linebreak = vim.wo.wrap
end, { desc = "Toggle word wrap" })

vim.keymap.set("n", "<leader>ts", function()
    vim.wo.spell = not vim.wo.spell
end, { desc = "Toggle spelling" })

vim.keymap.set("n", "<leader>cw", function()
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
end, { desc = "Trim trailing whitespace" })

-- Neovim 0.12 ships an undo-tree viewer. Keep the existing command and shortcut.
vim.api.nvim_create_user_command("UndotreeToggle", function()
    vim.cmd.packadd("nvim.undotree")
    vim.cmd.Undotree()
end, { desc = "Toggle native undo tree" })
vim.keymap.set("n", "<leader>u", "<cmd>UndotreeToggle<CR>", { desc = "Toggle undo tree" })
