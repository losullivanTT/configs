vim.g.mapleader = " "
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)
function insertFullPath()
    local filepath = vim.fn.expand('%')
    -- write to clippoard
end

vim.keymap.set('n', '<leader>pc', insertFullPath, { noremap = true, silent = true })
