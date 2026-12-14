-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.api.nvim_set_keymap("n", "<SPACE>", "<Nop>", { noremap = true, silent = true }) 

-- Enable filetype detection, plugin, and indenting
vim.cmd([[filetype plugin indent on]])

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "gruvbox-material" } },
  -- Background checker disabled: config.auto-update checks and updates on
  -- startup, reporting through fidget toasts instead of a focus-stealing buffer.
  checker = { enabled = false },
  change_detection = { enabled = false },
})

require("config.auto-update").setup()

-- Pick colorscheme based on launch mode: bare `nvim` is project mode,
-- `nvim <file>` is a one-off edit.
if vim.fn.argc() == 0 then
  vim.cmd.colorscheme("gruvbox-material")
else
  vim.cmd.colorscheme("tokyonight-night")
end
