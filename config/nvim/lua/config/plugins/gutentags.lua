return   { "ludovicchabant/vim-gutentags",
    init = function()
      vim.g.gutentags_cache_dir = vim.fn.stdpath("cache") .. "/tags"
      vim.g.gutentags_ctags_exclude = { ".git", "node_modules", "build", "dist" }
    end,
  }
