local luasnip = require("luasnip")
luasnip.filetype_extend("javascript", { "javascriptreact" })

local npairs = require("nvim-autopairs")
local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")

npairs.setup({})

npairs.add_rules({
  Rule("$", "$", { "tex", "latex" })
    :with_pair(cond.not_after_regex("%%"))
    :with_pair(cond.not_before_regex("xxx", 3))
    :with_move(cond.none())
    :with_del(cond.not_after_regex("xx"))
    :with_cr(cond.none()),
})

local wk = require("which-key")
wk.setup({
  delay = 300,
})

require("fzf-lua").setup({})
-- Treesitter
local ts_group = vim.api.nvim_create_augroup("ts_autostart", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = ts_group,
  callback = function(ev)
    if vim.bo[ev.buf].ft == "eruby.yaml" then
      return
    end
    local ok = pcall(vim.treesitter.start)
    if ok then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Configuration LSP
local lspconfig = require("lspconfig")
local cmp_nvim_lsp = require("cmp_nvim_lsp")

local capabilities = cmp_nvim_lsp.default_capabilities(vim.lsp.protocol.make_client_capabilities())

local function map(mode, lhs, rhs, opts)
  local options = { noremap = true, silent = true }
  if opts then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.keymap.set(mode, lhs, rhs, options)
end

local on_attach = function(client, bufnr)
  map("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "LSP: Go to Definition" })
  map("n", "K", vim.lsp.buf.hover, { buffer = bufnr, desc = "LSP: Hover Documentation" })
  map("n", "gi", vim.lsp.buf.implementation, { buffer = bufnr, desc = "LSP: Go to Implementation" })
  map("n", "gr", vim.lsp.buf.references, { buffer = bufnr, desc = "LSP: Show References" })
  map("n", "<leader>rn", vim.lsp.buf.rename, { buffer = bufnr, desc = "LSP: Rename" })
  map("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "LSP: Code Action" })
  map("n", "gl", vim.diagnostic.open_float, { buffer = bufnr, desc = "LSP: Show Line Diagnostics" })
  map("n", "[d", vim.diagnostic.goto_prev, { buffer = bufnr, desc = "LSP: Previous Diagnostic" })
  map("n", "]d", vim.diagnostic.goto_next, { buffer = bufnr, desc = "LSP: Next Diagnostic" })

  if client.server_capabilities.documentFormattingProvider then
    map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, { buffer = bufnr, desc = "LSP: Format" })
  end
end

--  LSP Servers
local servers = { "bashls", "gopls", "jsonls", "terraformls", "yamlls" }
for _, lsp in ipairs(servers) do
  vim.lsp.config(lsp, { install = false, on_attach = on_attach, capabilities = capabilities })
  vim.lsp.enable(lsp)
end

vim.lsp.config("pyright", {
  on_attach = on_attach,
  capabilities = capabilities,
  settings = {
    python = {
      pythonPath = vim.fn.exepath("python"),
      analysis = { autoSearchPaths = true, useLibraryCodeForTypes = true, typeCheckingMode = "basic" },
    },
  },
})
vim.lsp.enable("pyright")

vim.lsp.config("nixd", {
  on_attach = on_attach,
  capabilities = capabilities,
  settings = { nixd = { formatting = { command = { "alejandra" } } } },
})
vim.lsp.enable("nixd")

vim.lsp.config("lua_ls", {
  on_attach = on_attach,
  capabilities = capabilities,
  settings = {
    Lua = {
      workspace = { library = vim.api.nvim_get_runtime_file("", true) },
      diagnostics = { globals = { "vim" } },
      format = { enable = true },
      hint = { enable = true },
    },
  },
})
vim.lsp.enable("lua_ls")

local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
  snippet = {
    expand = function(args) luasnip.lsp_expand(args.body) end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-k>"] = cmp.mapping.select_prev_item(),
    ["<C-j>"] = cmp.mapping.select_next_item(),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-e>"] = cmp.mapping.abort(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  }),
})

cmp.setup.cmdline("/", {
  mapping = cmp.mapping.preset.cmdline(),
  sources = { { name = "buffer" } },
})

cmp.setup.cmdline(":", {
  mapping = cmp.mapping.preset.cmdline(),
  sources = cmp.config.sources({
    { name = "path" },
    { name = "cmdline" },
  }),
})


-- Neo-Tree
require("neo-tree").setup({
  close_if_last_window = true,
  popup_border_style = "rounded",
  filesystem = {
    filtered_items = {
      visible = true,
    },
    follow_current_file = {
      enabled = true,
      leave_dirs_open = false,
    },
    use_libuv_file_watcher = true,
  },
})

-- blame --
require("gitsigns").setup({
  signcolumn = false,
  current_line_blame = false,
  current_line_blame_opts = { delay = 100, virtual_text_pos = "eol" },
  current_line_blame_formatter = "<author>, <author_time:%d/%m/%Y> · <summary>",
})
-- mini
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
require("mini.git").setup()
require("mini.comment").setup()
require("mini.statusline").setup()
require("mini.diff").setup({
  view = {
    style = "sign",
    signs = {
      add = "┃",
      change = "┃",
      delete = "_"
    },
  },
})
local minimap = require("mini.map")
minimap.setup({
  integrations = {
    minimap.gen_integration.builtin_search(),
    minimap.gen_integration.diagnostic({
      error = "DiagnosticFloatingError",
      warn  = "DiagnosticFloatingWarn",
      info  = "DiagnosticFloatingInfo",
      hint  = "DiagnosticFloatingHint",
    }),
  },
})
require("mini.indentscope").setup()
require("mini.starter").setup()
require("mini.sessions").setup()
-- Barbar
require("barbar").setup({
  icons = { buffer_number = true },
})
-- Grug-far
require("grug-far").setup({
  keymaps = {
    close = { n = "q" },
  },
})

