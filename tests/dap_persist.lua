-- Breakpoints saved by config.dap.persist come back in a fresh buffer.
vim.opt.rtp:append(vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "nvim-dap"))
local state = vim.fn.tempname()
local original_stdpath = vim.fn.stdpath
vim.fn.stdpath = function(what)
	return what == "state" and state or original_stdpath(what)
end

-- dofile, not require: the runtimepath loader would pick ~/.config/nvim's copy first.
local persist = dofile("lua/config/dap/persist.lua")
local breakpoints = require("dap.breakpoints")
-- nvim-dap defines its signs in plugin/, which `nvim -l` does not source.
for _, sign in ipairs({ "DapBreakpoint", "DapBreakpointCondition", "DapLogPoint", "DapBreakpointRejected" }) do
	vim.fn.sign_define(sign, { text = "B" })
end
package.loaded.dap = package.loaded.dap or {}

local file = vim.fn.tempname() .. ".cpp"
vim.fn.writefile({ "int main() {", "  int x = 1;", "  return x;", "}" }, file)
vim.cmd("edit " .. file)
local buf = vim.api.nvim_get_current_buf()
breakpoints.set({}, buf, 2)
breakpoints.set({ condition = "x > 0", log_message = "x={x}" }, buf, 3)
persist.save()
assert(#vim.fn.glob(state .. "/dap-breakpoints/*.json", false, true) == 1, "save must write one store file")

breakpoints.clear()
vim.cmd("bwipeout! " .. buf)
vim.cmd("edit " .. file)
buf = vim.api.nvim_get_current_buf()
persist.restore(buf)
local restored = {}
for _, bp in ipairs(breakpoints.get()[buf] or {}) do
	restored[bp.line] = bp
end
assert(restored[2], "plain breakpoint on line 2 must be restored")
assert(restored[3] and restored[3].condition == "x > 0", "condition must survive")
assert(restored[3].logMessage == "x={x}", "log message must survive")

-- Removing every breakpoint in the only file deletes the store.
breakpoints.clear()
persist.save()
assert(#vim.fn.glob(state .. "/dap-breakpoints/*.json", false, true) == 0, "empty store must be removed")

vim.fn.stdpath = original_stdpath
vim.fn.delete(state, "rf")
vim.fn.delete(file)
print("DAP_PERSIST_OK")
