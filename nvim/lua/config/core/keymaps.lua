--set leader key to space
vim.g.mapleader = " "
local keymap = vim.keymap -- variable declaration

local function telescopeLiveFuzzyFind()
  require("telescope.builtin").grep_string({
    shorten_path = true,
    word_match = "-w",
    only_sort_text = true,
    search = "",
  })
end

function toggle_netrw()
  local netrw_buf = nil

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "netrw" then
      netrw_buf = buf
      break
    end
  end

  if netrw_buf then
    vim.cmd("bd! " .. netrw_buf)
  else
    vim.cmd("Explore")
  end
end

keymap.set("x", "<leader>p", '"_dP') -- past without overriding the register
keymap.set("n", "<C-up>", ":m .+1<CR>==") -- move line up(n)
keymap.set("n", "<C-down>", ":m .-2<CR>==") -- move line down(n)
keymap.set("v", "<C-j>", ":m '>+1<CR>gv=gv") -- move line up(v)
keymap.set("v", "<C-k>", ":m '<-2<CR>gv=gv") -- move line down(v)
-- window management
keymap.set("n", "sv", "<C-w>v") -- split window vertically
keymap.set("n", "sh", "<C-w>s") -- split window horizontally
keymap.set("n", "se", "<C-w>=") -- make split windows equal width & height
keymap.set("n", "sx", ":close<CR>") -- close current split window

keymap.set("n", "<leader>to", ":tabnew<CR>") -- open new tab
keymap.set("n", "<leader>tx", ":tabclose<CR>") -- close current tab
keymap.set("n", "<leader>tn", ":tabn<CR>") -- go to next tab
keymap.set("n", "<leader>tp", ":tabp<CR>") -- go to previous tab

keymap.set("n", "<leader>h", ":nohl<CR>", { silent = true, desc = "no highlight" })

-- file-tree
keymap.set("n", "<leader>e", ":lua toggle_netrw()<CR>", { silent = true }) -- toggle file explorer

-- telescope
keymap.set("n", "<leader>ff", "<cmd>Telescope find_files hidden=true<cr>") -- find files within current working directory, respects .gitignore
keymap.set("n", "<leader>fs", "<cmd>Telescope live_grep<cr>")
keymap.set("n", "<leader>fw", telescopeLiveFuzzyFind)
keymap.set("n", "<leader>fc", "<cmd>Telescope grep_string<cr>") -- find string under cursor in current working directory
keymap.set("n", "<leader>b", "<cmd>Telescope buffers<cr>") -- list open buffers in current neovim instance
keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>") -- list available help tags
keymap.set("n", "<leader>ft", "<cmd>TodoTelescope<cr>") -- list TODOs comments
-- buffers
keymap.set({ "n", "v", "i" }, "<A-l>", "<CMD>bnext<CR>") -- cycle through buffers
keymap.set({ "n", "v", "i" }, "<A-h>", "<CMD>bprevious<CR>") -- cycle through buffers
keymap.set({ "n", "v", "i" }, "<A-a>", function() -- close all other buffers, keep the current one untouched
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted then
			pcall(vim.api.nvim_buf_delete, buf, {})
		end
	end
end)
keymap.set({ "n", "v", "i" }, "<leader>q", ":bdelete<CR>")

-- harpoon
keymap.set("n", "<leader>a", function()
  require("harpoon"):list():add()
end, { desc = "Mark file with harpoon" })
keymap.set("n", "<leader>nn", function()
  require("harpoon"):list():next()
end, { desc = "Go to next harpoon mark" })
keymap.set("n", "<leader>pp", function()
  require("harpoon"):list():prev()
end, { desc = "Go to previous harpoon mark" })
keymap.set("n", "<leader>y", function()
  require("harpoon"):list():select(1)
end, { desc = "Navigate to harpoon file 1" })
keymap.set("n", "<leader>u", function()
  require("harpoon"):list():select(2)
end, { desc = "Navigate to harpoon file 2" })
keymap.set("n", "<leader>i", function()
  require("harpoon"):list():select(3)
end, { desc = "Navigate to harpoon file 3" })
keymap.set("n", "<leader>o", function()
  require("harpoon"):list():select(4)
end, { desc = "Navigate to harpoon file 4" })
keymap.set("n", "<leader>hh", function()
  local harpoon = require("harpoon")
  harpoon.ui:toggle_quick_menu(harpoon:list())
end, { desc = "Show harpoon menu" })

-- file
keymap.set("n", "n", "nzzzv") -- search down and center the view
keymap.set("n", "N", "Nzzzv") -- search up center the view
keymap.set({ "n", "v", "i" }, "<C-d>", "<C-d>zz") -- move half page up and center the view
keymap.set({ "n", "v", "i" }, "<C-u>", "<C-u>zz") -- move half page down and center the view
keymap.set({ "n", "v", "i" }, "<C-s>", "<ESC>:w<CR>") -- save the file
keymap.set({ "n", "v", "i" }, "<C-w>", "<ESC>:q!<CR>") -- close the file

-- debugger
keymap.set("n", "<leader>db", ":lua require'dap'.toggle_breakpoint()<CR>", { desc = "Toggle breakpoint" })
keymap.set("n", "<leader>du", ":lua require'dapui'.toggle()<CR>", { desc = "Toggle breakpoint" })
keymap.set("n", "<leader>dn", ":lua require'dap'.continue()<CR>", { desc = "Continue debugging" })
keymap.set("n", "<leader>do", ":lua require'dap'.step_over()<CR>", { desc = "Step over" })
keymap.set("n", "<leader>di", ":lua require'dap'.step_into()<CR>", { desc = "Step into" })
keymap.set("n", "<leader>de", ":lua require'dap'.step_out()<CR>", { desc = "Step out" })
keymap.set("n", "<leader>dr", ":lua require'dap'.repl.open()<CR>", { desc = "Open REPL" })
keymap.set("n", "<leader>dl", ":lua require'dap'.run_last()<CR>", { desc = "Run last" })

-- code base wide
keymap.set("n", "<leader>xw", function()
  vim.diagnostic.setqflist() -- Collects all LSP diagnostics into the quickfix list
  require("trouble").open("qflist") -- Opens Trouble in quickfix mode
end, { desc = "Workspace Diagnostics (Trouble)" })

-- custom
keymap.set(
  "n",
  "<leader>g",
  ":CreateCleanArchitectureFeature<CR>",
  { desc = "Generate Clean Architecture Folder Structure" }
)

-- Create BLoC quickly
vim.keymap.set("n", "<Leader>fb", "<cmd>lua require('flutter-bloc').create_bloc()<cr>", {
  desc = "[C]reate [F]lutter [B]loc",
})

-- Create Cubit quickly
-- NOTE: <leader>fc is taken by "Telescope grep_string" above, so cubit lives on <leader>fu.
vim.keymap.set("n", "<Leader>fu", "<cmd>lua require('flutter-bloc').create_cubit()<cr>", {
  desc = "[C]reate [F]lutter C[u]bit",
})

-- wrapped lines: move by visual line unless a count is given
keymap.set({ "n", "v" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
keymap.set({ "n", "v" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
