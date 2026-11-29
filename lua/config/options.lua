vim.g.mapleader = " "

-- Raise the V8 heap cap for node children (magenta.nvim hit the 4 GB default and aborted).
if not (vim.env.NODE_OPTIONS or ""):find("max%-old%-space%-size") then
	vim.env.NODE_OPTIONS = vim.trim((vim.env.NODE_OPTIONS or "") .. " --max-old-space-size=8192")
end

vim.scriptencoding = "utf-8"
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"

vim.opt.number = false
vim.opt.relativenumber = false

vim.opt.showcmd = true
vim.opt.cmdheight = 0 -- ui2 + tiny-cmdline float the cmdline (see config/pack.lua)
vim.opt.laststatus = 3
vim.opt.showtabline = 0

vim.opt.scrolloff = 5
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.splitkeep = "cursor"
vim.opt.signcolumn = "yes:1"
vim.opt.mouse = "a"
vim.opt.clipboard = { "unnamedplus" }
-- On WSL, reach the Windows clipboard directly through bn-clip (win32yank, else clip.exe and
-- PowerShell). Left to itself nvim picks wl-copy, which goes through the WSLg bridge; that bridge
-- stops syncing now and then, so yanks and pastes worked only sometimes. tmux uses the same script.
local bn_clip = vim.fn.expand("~/.config/bn/repo/config/workflow/bin/bn-clip")
if vim.fn.has("wsl") == 1 and vim.fn.filereadable(bn_clip) == 1 then
  vim.g.clipboard = {
    name = "bn-clip",
    copy = { ["+"] = { "sh", bn_clip, "copy" }, ["*"] = { "sh", bn_clip, "copy" } },
    paste = { ["+"] = { "sh", bn_clip, "paste" }, ["*"] = { "sh", bn_clip, "paste" } },
    cache_enabled = 0,
  }
end
vim.opt.ignorecase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.inccommand = "split"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.smarttab = true
vim.opt.backspace = { "start", "eol", "indent" }
vim.opt.shortmess:append("cFWaIT")
vim.opt.swapfile = false
vim.opt.fillchars = {
	eob = " ",
	fold = " ",
	foldopen = "▾",
	foldclose = "▸",
	foldsep = " ",
}
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup" }
vim.opt.confirm = true
vim.opt.updatetime = 250

-- Preserve viewport when jumping through the jumplist (Nvim 0.11+).
vim.opt.jumpoptions:append("view")

-- Load project-local .nvim.lua from the current dir and any ancestor (Nvim 0.12).
vim.opt.exrc = true

-- Nvim 0.12: unified float borders + native popup menu styling.
vim.opt.winborder = "rounded"
vim.opt.pumborder = "rounded"
vim.opt.pummaxwidth = 80

-- Word-level inline diff highlights (indent-heuristic + inline:char are default).
vim.opt.diffopt:append("inline:word")

-- Show LSP progress in cmdline message area.
vim.opt.messagesopt = "hit-enter,history:500,progress:c"

vim.opt.foldmethod = "indent"
vim.opt.foldlevelstart = 99

vim.opt.undofile = true

vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.showbreak = "↪ "
vim.opt.breakindent = true
vim.opt.breakindentopt = "shift:2"

-- Diagnostics: virtual lines on the current diagnostic's row is a big
-- readability win over default virtual_text. Toggle with <leader>ud.
vim.diagnostic.config({
	virtual_lines = { current_line = true },
	virtual_text = false,
	severity_sort = true,
	update_in_insert = false,
	float = { border = "rounded", source = true },
})
