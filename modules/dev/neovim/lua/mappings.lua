local function map(mode, lhs, rhs, opts)
  local options = { noremap = true, silent = true }
  if opts then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.keymap.set(mode, lhs, rhs, options)
end

-- Neo-tree
map("n", "<leader>e", "<cmd>Neotree toggle left<cr>", { desc = "Toggle Explorer" })

-- Barbar
map("n", "<leader>nn", "<cmd>BufferNext<cr>", { desc = "Buffer Next" })
map("n", "<leader>cc", "<cmd>BufferPrevious<cr>", { desc = "Buffer Previous" })
map("n", "<leader>n", "<cmd>BufferMoveNext<cr>", { desc = "Buffer move Next" })
map("n", "<leader>v", "<cmd>BufferMovePrevious<cr>", { desc = "Buffer move Previous" })
map("n", "<leader>&", "<cmd>BufferGoto 1<cr>", { desc = "Buffer Goto 1" })
map("n", "<leader>é", "<cmd>BufferGoto 2<cr>", { desc = "Buffer Goto 2" })
map("n", '<leader>"', "<cmd>BufferGoto 3<cr>", { desc = "Buffer Goto 3" })
map("n", "<leader>4", "<cmd>BufferGoto 4<cr>", { desc = "Buffer Goto 4" })
map("n", "<leader>5", "<cmd>BufferGoto 5<cr>", { desc = "Buffer Goto 5" })
map("n", "<leader>6", "<cmd>BufferGoto 6<cr>", { desc = "Buffer Goto 6" })
map("n", "<leader>7", "<cmd>BufferGoto 7<cr>", { desc = "Buffer Goto 7" })
map("n", "<leader>8", "<cmd>BufferGoto 8<cr>", { desc = "Buffer Goto 8" })
map("n", "<leader>9", "<cmd>BufferGoto 9<cr>", { desc = "Buffer Goto 9" })
map("n", "<leader>0", "<cmd>BufferLast<cr>", { desc = "Buffer Goto last" })

-- mini.comment
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle Comment Line" })
map("v", "<leader>/", "gc", { remap = true, desc = "Toggle Comment Selection" })

-- FZF-Lua
local has_fzf, fzf = pcall(require, "fzf-lua")
if has_fzf then
  map("n", "<leader>ff", function() fzf.files() end, { desc = "Find files" })
  map("n", "<leader>fl", function() fzf.blines() end, { desc = "Find lines in current buffer" })
  map("n", "<leader>fw", function() fzf.live_grep() end, { desc = "Find words" })
  map("n", "<leader>fb", function() fzf.buffers() end, { desc = "Find buffers" })
  map("n", "<leader>fo", function() fzf.oldfiles() end, { desc = "Find old files" })
  map("n", "<leader>fc", function() fzf.grep_cword() end, { desc = "Find word under cursor" })
  map("n", "<leader>fr", function() fzf.resume() end, { desc = "Resume last search" })
  map("n", "<leader>fh", function() fzf.help_tags() end, { desc = "Find help tags" })
  map("n", "<leader>fk", function() fzf.keymaps() end, { desc = "Find keymaps" })
  -- Git dans FZF
  map("n", "<leader>fgc", function() fzf.git_commits() end, { desc = "Find Git commits" })
  map("n", "<leader>fgs", function() fzf.git_status() end, { desc = "Find Git status (changed files)" })
end

-- Grug-far
local has_grug, grug = pcall(require, "grug-far")
if has_grug then
  map("n", "<leader>sr", "<cmd>GrugFar<cr>", { desc = "Search and Replace (Grug-far)" })
  map("n", "<leader>sw", function() grug.open({ prefills = { search = vim.fn.expand("<cword>") } }) end, { desc = "Search and Replace current Word" })
  map("v", "<leader>sr", function() grug.with_visual_selection() end, { desc = "Search and Replace Selection" })
end

-- Git
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Toggle LazyGit" })
map("n", "<leader>gl", function() require("gitsigns").toggle_current_line_blame() end, { desc = "Toggle Inline Blame" })
map("n", "<leader>gbl", function() require("gitsigns").blame_line({ full = true }) end, { desc = "Blame Line (popup)" })
map("n", "<leader>gbf", function() require("gitsigns").blame() end, { desc = "Blame File" })
-- mini.diff
map("n", "]h", function() MiniDiff.goto_hunk("next") end, { desc = "Next Git Hunk" })
map("n", "[h", function() MiniDiff.goto_hunk("prev") end, { desc = "Previous Git Hunk" })
map("n", "<leader>gp", function() MiniDiff.toggle_overlay(0) end, { desc = "Toggle Git Overlay" })
-- mini.map
map("n", "<leader>mm", function() MiniMap.toggle() end, { desc = "Toggle Minimap" })
-- mini.sessions
map("n", "<leader>ss", function() MiniSessions.write() end, { desc = "Session Save" })
map("n", "<leader>sl", function() MiniSessions.read() end, { desc = "Session Load last" })
map("n", "<leader>sd", function() MiniSessions.delete() end, { desc = "Session Delete last" })

