-- Breakpoints that survive restarts, stored per working directory.
-- Restoring only loads nvim-dap for a buffer that actually has saved breakpoints.
local M = {}

local function store_path()
	local name = vim.fn.getcwd():gsub("[/\\:]", "%%")
	return vim.fs.joinpath(vim.fn.stdpath("state"), "dap-breakpoints", name .. ".json")
end

local function read()
	local ok, lines = pcall(vim.fn.readfile, store_path())
	if not ok or #lines == 0 then
		return {}
	end
	local decoded_ok, data = pcall(vim.json.decode, table.concat(lines, "\n"))
	return decoded_ok and type(data) == "table" and data or {}
end

--- Write the current breakpoints of loaded buffers, keeping entries for files not open now.
function M.save()
	if not package.loaded.dap then
		return
	end
	local data = read()
	local by_buf = require("dap.breakpoints").get()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		local file = vim.api.nvim_buf_get_name(buf)
		if file ~= "" and vim.api.nvim_buf_is_loaded(buf) then
			local entries = {}
			for _, bp in ipairs(by_buf[buf] or {}) do
				table.insert(entries, {
					line = bp.line,
					condition = bp.condition,
					hit_condition = bp.hitCondition,
					log_message = bp.logMessage,
				})
			end
			data[file] = #entries > 0 and entries or nil
		end
	end
	local path = store_path()
	if vim.tbl_isempty(data) then
		vim.fn.delete(path)
		return
	end
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	vim.fn.writefile({ vim.json.encode(data) }, path)
end

--- Re-place saved breakpoints in `buf`.
function M.restore(buf)
	local entries = read()[vim.api.nvim_buf_get_name(buf)]
	if not entries then
		return
	end
	local breakpoints = require("dap.breakpoints")
	local line_count = vim.api.nvim_buf_line_count(buf)
	for _, bp in ipairs(entries) do
		if bp.line <= line_count then
			breakpoints.set({
				condition = bp.condition,
				hit_condition = bp.hit_condition,
				log_message = bp.log_message,
			}, buf, bp.line)
		end
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("DapPersistBreakpoints", {})
	vim.api.nvim_create_autocmd("BufReadPost", {
		group = group,
		callback = function(args)
			M.restore(args.buf)
		end,
	})
	vim.api.nvim_create_autocmd({ "BufWritePost", "VimLeavePre" }, { group = group, callback = M.save })
end

return M
