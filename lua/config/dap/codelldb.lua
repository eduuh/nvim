---@diagnostic disable: undefined-global
local M = {}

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
			name = "Attach to process",
			type = "codelldb",
			request = "attach",
			pid = function()
				return require("dap.utils").pick_process()
			end,
		},
	}
	dap.configurations.c = dap.configurations.cpp
end

return M
