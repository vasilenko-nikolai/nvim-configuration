-- Debounce normal-mode edits; never write halfway through insert-mode input.
local pending = {}
local group = vim.api.nvim_create_augroup("AutoSave", { clear = true })
vim.g.autosave = true

vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave" }, {
    group = group,
    callback = function(event)
        local buf = event.buf
        local token = {}
        pending[buf] = token
        vim.defer_fn(function()
            if pending[buf] ~= token then return end
            pending[buf] = nil
            if not vim.g.autosave or not vim.api.nvim_buf_is_valid(buf)
                or not vim.api.nvim_buf_is_loaded(buf) then return end
            local opts = vim.bo[buf]
            if vim.b[buf].autosave == false or opts.buftype ~= ""
                or not opts.modified or not opts.modifiable or opts.readonly
                or vim.api.nvim_buf_get_name(buf) == "" then return end
            if vim.api.nvim_get_mode().mode ~= "n" then return end

            -- Use the normal write path so save hooks still run.
            local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
                vim.cmd("silent update")
            end)
            if not ok then
                vim.notify("AutoSave: " .. tostring(err), vim.log.levels.WARN)
            end
        end, 800)
    end,
})

vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event) pending[event.buf] = nil end,
})

vim.api.nvim_create_user_command("AutoSaveToggle", function()
    vim.g.autosave = not vim.g.autosave
    vim.notify("AutoSave " .. (vim.g.autosave and "enabled" or "disabled"))
end, { desc = "Toggle automatic saving" })
