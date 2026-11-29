-- nvim-dap must not load at startup; it loads on a dap keymap or a restored breakpoint.
if vim.env.DAP_LAZY_CHILD then
	vim.api.nvim_create_autocmd("VimEnter", {
		once = true,
		callback = function()
			-- Headless has no UIEnter, so lazy never fires VeryLazy; fire it to load those plugins too.
			vim.schedule(function()
				vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
				vim.defer_fn(function()
					vim.fn.writefile({ tostring(package.loaded.dap ~= nil) }, vim.env.DAP_LAZY_RESULT)
					vim.cmd("qa!")
				end, 1000)
			end)
		end,
	})
	return
end

local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/config", "p")
-- XDG_CONFIG_HOME/nvim -> this checkout, so the child loads it and not ~/.config/nvim.
vim.uv.fs_symlink(vim.fn.getcwd(), root .. "/config/nvim")
local file = root .. "/note.txt"
vim.fn.writefile({ "hello" }, file)
local result = root .. "/result"
local res = vim.system({
	vim.v.progpath,
	"--headless",
	"--cmd",
	"luafile " .. vim.fn.getcwd() .. "/tests/dap_lazy.lua",
	file,
}, {
	text = true,
	env = {
		XDG_CONFIG_HOME = root .. "/config",
		XDG_STATE_HOME = root .. "/state",
		DAP_LAZY_CHILD = "1",
		DAP_LAZY_RESULT = result,
	},
}):wait(60000)
assert(vim.fn.filereadable(result) == 1, "child wrote no result\n" .. (res.stderr or ""))
assert(vim.fn.readfile(result)[1] == "false", "nvim-dap loaded at startup")
vim.fn.delete(root, "rf")
print("DAP_LAZY_OK")
