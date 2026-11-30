---@diagnostic disable: undefined-global
local M = {}

-- lldb-server is the process that ptraces the target.
M.lldb_server = vim.fs.joinpath(
	vim.fn.stdpath("data"),
	"mason",
	"packages",
	"codelldb",
	"extension",
	"lldb",
	"bin",
	"lldb-server"
)

--- With yama ptrace_scope >= 1, attaching to a process nvim did not start needs
--- CAP_SYS_PTRACE on lldb-server. A Mason update of codelldb replaces the binary and drops it.
function M.warn_if_attach_blocked()
	local ok, scope = pcall(vim.fn.readfile, "/proc/sys/kernel/yama/ptrace_scope")
	if not ok or scope[1] == nil or scope[1] == "0" or vim.fn.executable("getcap") == 0 then
		return
	end
	if vim.fn.system({ "getcap", M.lldb_server }):find("cap_sys_ptrace") then
		return
	end
	vim.notify(
		("Attach will be refused: ptrace_scope is %s and lldb-server lacks CAP_SYS_PTRACE.\nRun: sudo setcap cap_sys_ptrace+ep %s"):format(
			scope[1],
			M.lldb_server
		),
		vim.log.levels.WARN
	)
end

--- Build before launching: `make` when the cwd has a Makefile, else compile the current file
--- with debug info. Returns a thread, so nvim-dap waits for the build without blocking the UI.
--- On failure the compiler output goes to the quickfix list and the run is aborted.
function M.build_and_get_program()
	local file = vim.api.nvim_buf_get_name(0)
	local cwd = vim.fn.getcwd()
	local use_make = vim.uv.fs_stat(vim.fs.joinpath(cwd, "Makefile")) ~= nil
	local out = vim.fn.fnamemodify(file, ":r")
	local compiler = vim.bo.filetype == "c" and "cc" or "c++"
	local cmd = use_make and { "make" } or { compiler, "-g", "-O0", file, "-o", out }
	return coroutine.create(function(dap_co)
		vim.notify("Building: " .. table.concat(cmd, " "))
		vim.system(cmd, { cwd = cwd, text = true }, function(res)
			vim.schedule(function()
				if res.code ~= 0 then
					vim.fn.setqflist({}, " ", {
						title = table.concat(cmd, " "),
						lines = vim.split(res.stdout .. res.stderr, "\n", { trimempty = true }),
					})
					vim.cmd("copen")
					vim.notify("Build failed; see the quickfix list", vim.log.levels.ERROR)
					coroutine.resume(dap_co, require("dap").ABORT)
				elseif use_make then
					coroutine.resume(dap_co, vim.fn.input("Path to executable: ", cwd .. "/", "file"))
				else
					coroutine.resume(dap_co, out)
				end
			end)
		end)
	end)
end

M.register_codelldb_dap = function()
	local dap = require("dap")

	dap.adapters.codelldb = {
		type = "server",
		host = "127.0.0.1",
		port = "${port}",
		executable = {
			command = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "codelldb", "codelldb"),
			args = { "--port", "${port}" },
		},
	}

	-- Fallback for C/C++ projects without .vscode/launch.json (rustaceanvim owns Rust).
	dap.configurations.cpp = {
		{
			name = "Launch executable",
			type = "codelldb",
			request = "launch",
			program = function()
				return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
			end,
			args = function()
				return require("dap.utils").splitstr(vim.fn.input("Arguments: "))
			end,
			cwd = "${workspaceFolder}",
			stopOnEntry = false,
		},
		{
			name = "Build and launch",
			type = "codelldb",
			request = "launch",
			program = M.build_and_get_program,
			args = function()
				return require("dap.utils").splitstr(vim.fn.input("Arguments: "))
			end,
			cwd = "${workspaceFolder}",
			stopOnEntry = false,
		},
		{
			name = "Attach to process",
			type = "codelldb",
			request = "attach",
			pid = function()
				M.warn_if_attach_blocked()
				return require("dap.utils").pick_process()
			end,
		},
	}
	dap.configurations.c = dap.configurations.cpp
end

return M
