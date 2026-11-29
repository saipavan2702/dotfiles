local vault = vim.fs.normalize(vim.fn.expand("~/killermacha"))

local function in_vault()
    local note = vim.api.nvim_buf_get_name(0)
    note = vim.uv.fs_realpath(note) or vim.fs.normalize(note)
    return note:sub(1, #vault + 1) == vault .. "/"
end

return {
    -- requires pngpaste ( brew install pngpaste )
    "HakonHarnes/img-clip.nvim",
    cmd = "PasteImage",
    keys = {
        -- suggested keymap
        { "<leader>pi", "<cmd>PasteImage<cr>", desc = "Paste image from system clipboard" },
    },
    opts = {
        default = {
            dir_path = function()
                if in_vault() then
                    return vault .. "/attachments"
                end
                return "assets"
            end,
            insert_mode_after_paste = true,
            url_encode_path = true,
            template = "$FILE_PATH",
            use_cursor_in_template = true,

            prompt_for_file_name = true,
            show_dir_path_in_prompt = true,

            use_absolute_path = false,
            relative_to_current_file = function()
                return not in_vault()
            end,

            embed_image_as_base64 = false,
            max_base64_size = 10,

            drag_and_drop = {
                enabled = true,
                insert_mode = true,
                copy_images = true,
                download_images = true,
            },
        },
    },
}
