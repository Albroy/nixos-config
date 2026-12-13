-- Global variables
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Neovim options
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.undofile = true
vim.opt.updatetime = 300
vim.opt.signcolumn = "yes"
vim.opt.completeopt = { "menu", "menuone" }
vim.opt.cmdheight = 0
vim.opt.statuscolumn = "%s %=%l │ "
vim.g.mkdp_browser = "firefox" -- set firefox as default browser

if vim.fn.has("clipboard") == 1 then
  vim.opt.clipboard = "unnamedplus"
end

vim.diagnostic.config({
  virtual_lines = true,
  signs = true,
})

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight_yank", {}),
  pattern = "*",
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

require("theme")
require("plugins")
require("mappings")
if vim.fn.filereadable(vim.fn.stdpath("config") .. "/lua/random.lua") == 1 then
  require("random")
end

-- Filetypes
vim.filetype.add({
  extension = {
    j2 = "jinja",
  },
  pattern = {
    [".*/templates/.*%.yaml"] = "helm",
    [".*/templates/.*%.tpl"] = "helm",
    ["helmfile.*%.yaml"] = "helm",
    [".*/tmuxinator/.*%.ya?ml"] = "eruby.yaml",
    [".*/conf/tmux/.*%.ya?ml"] = "eruby.yaml",
  },
})

