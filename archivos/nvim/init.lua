-- Neovim para Termux: liviano, tema Catppuccin, buscador fzf, barra de estado y ayuda de teclas.
vim.g.mapleader = " "
local o = vim.opt
o.number = true
o.relativenumber = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.termguicolors = true
o.signcolumn = "yes"
o.wrap = false
o.scrolloff = 6
o.undofile = true
o.updatetime = 300

-- lazy.nvim (gestor de plugins)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { "catppuccin/nvim", name = "catppuccin", priority = 1000,
    config = function() vim.cmd.colorscheme("catppuccin-mocha") end },
  { "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = { options = { theme = "catppuccin", globalstatus = true } } },
  { "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>f", "<cmd>FzfLua files<cr>", desc = "Buscar archivos" },
      { "<leader>g", "<cmd>FzfLua live_grep<cr>", desc = "Buscar texto" },
      { "<leader>b", "<cmd>FzfLua buffers<cr>", desc = "Archivos abiertos" },
      { "<leader>r", "<cmd>FzfLua oldfiles<cr>", desc = "Recientes" },
    } },
  { "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {},
    keys = { { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Árbol de archivos" } } },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  { "lewis6991/gitsigns.nvim", opts = {} },
}, { checker = { enabled = false }, change_detection = { notify = false } })

vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Guardar" })
vim.keymap.set("n", "<leader>q", "<cmd>q<cr>", { desc = "Salir" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>")
