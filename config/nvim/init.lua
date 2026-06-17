vim.cmd("set number")
require("config.lazy")
require("liam")
--vim.cmd("set cursorcolumn")
vim.o.tabstop = 4 -- A TAB character looks like 4 spaces
vim.o.expandtab = true -- Pressing the TAB key will insert spaces instead of a TAB character
vim.o.softtabstop = 4 -- Number of spaces inserted instead of a TAB character
vim.o.shiftwidth = 4 -- Number of spaces inserted when indenting
vim.o.foldlevel = 99

-- Route the system clipboard through OSC 52 so yanking works over SSH/TTY
-- (no xclip/wl-copy needed; the terminal emulator receives the copy).
local osc52 = require("vim.ui.clipboard.osc52")
vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = osc52.paste("+"), ["*"] = osc52.paste("*") },
}
-- Make plain y/d/p use the system clipboard so no special register is needed.
vim.o.clipboard = "unnamedplus"
