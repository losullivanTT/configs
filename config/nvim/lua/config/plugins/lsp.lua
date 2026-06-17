return {
    {
        "neovim/nvim-lspconfig",
        config = function()
            -- Servers to enable. nvim-lspconfig ships the default config for
            -- each of these under vim.lsp.config; Mason installs the binaries.
            vim.lsp.enable({
                "clangd",     -- C / C++
                "pyright",    -- Python
                "lua_ls",     -- Lua
                "elixirls",   -- Elixir
                "ts_ls",      -- JavaScript / TypeScript
                "html",       -- HTML
            })

            -- Keymaps, set per-buffer once a language server attaches.
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(args)
                    local opts = { buffer = args.buf, silent = true }
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)      -- go to definition
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)     -- go to declaration
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)  -- go to implementation
                    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)      -- list references
                    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)            -- hover docs
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)  -- rename symbol
                    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- code action
                end,
            })
        end,
    },
}
