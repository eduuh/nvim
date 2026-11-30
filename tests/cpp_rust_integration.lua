-- End-to-end: this checkout's config, real clangd / rust-analyzer / codelldb.
-- Run from the repo root: `nvim -l tests/cpp_rust_integration.lua`.
-- Uses the installed plugins (stdpath("data")); skips a language when its tools are missing.

if vim.env.CPP_RUST_CHILD then
	-- Child: runs inside a full config session, writes a JSON result and quits.
	local result = {}
	local function finish()
		result.messages = vim.fn.execute("messages")
		vim.fn.writefile({ vim.json.encode(result) }, vim.env.CPP_RUST_RESULT)
		vim.cmd("qa!")
	end
	local function check()
		vim.cmd("edit " .. vim.env.CPP_RUST_FILE)
		local buf = vim.api.nvim_get_current_buf()
		local client
		vim.wait(60000, function()
			client = vim.lsp.get_clients({ bufnr = buf, name = vim.env.CPP_RUST_SERVER })[1]
			return client ~= nil
		end, 200)
		result.attached = client ~= nil
		if not client then
			return
		end

		-- Hover on the call to add() until the server has indexed the file.
		vim.api.nvim_win_set_cursor(0, { tonumber(vim.env.CPP_RUST_CALL_LINE), tonumber(vim.env.CPP_RUST_CALL_COL) })
		local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
		vim.wait(60000, function()
			local res = client:request_sync("textDocument/hover", params, 5000, buf)
			result.hover = res and res.result and res.result.contents and res.result.contents.value or nil
			return result.hover ~= nil
		end, 1000)

		local dap = require("dap")
		local stopped, exited
		dap.listeners.after.event_stopped.cpp_rust_test = function(_, body)
			stopped = body
		end
		dap.listeners.after.event_exited.cpp_rust_test = function(_, body)
			exited = body.exitCode
		end
		vim.api.nvim_win_set_cursor(0, { tonumber(vim.env.CPP_RUST_BP_LINE), 0 })
		dap.toggle_breakpoint()
		if vim.bo[buf].filetype == "rust" then
			vim.api.nvim_win_set_cursor(0, { tonumber(vim.env.CPP_RUST_MAIN_LINE), 3 })
			-- Hover answers before the Cargo workspace loads; runnables only appear after.
			local runnable_params = vim.lsp.util.make_position_params(0, client.offset_encoding)
			vim.wait(60000, function()
				local res = client:request_sync("experimental/runnables", runnable_params, 5000, buf)
				return res and res.result and #res.result > 0
			end, 1000)
			vim.cmd("RustLsp debug")
		else
			vim.fn.input = function()
				return ""
			end
			-- Build and launch compiles main.cpp itself, so this also covers the build step.
			dap.run(vim.iter(dap.configurations.cpp):find(function(c)
				return c.name == "Build and launch"
			end))
		end
		if not vim.wait(60000, function()
			return stopped ~= nil
		end, 200) then
			return
		end
		local session = dap.session()
		vim.wait(5000, function()
			return session.current_frame ~= nil
		end, 50)
		result.stopped_line = session.current_frame.line
		local function request(command, args)
			local body, done
			session:request(command, args, function(err, res)
				body, done = res or err, true
			end)
			vim.wait(5000, function()
				return done
			end, 50)
			return body
		end
		local scopes = request("scopes", { frameId = session.current_frame.id })
		local vars = request("variables", { variablesReference = scopes.scopes[1].variablesReference })
		result.locals = {}
		for _, var in ipairs(vars.variables) do
			result.locals[var.name] = var.value
		end
		dap.continue()
		vim.wait(20000, function()
			return exited ~= nil
		end, 200)
		result.exit_code = exited
	end
	vim.defer_fn(function()
		local ok, err = pcall(check)
		result.error = not ok and tostring(err) or nil
		finish()
	end, 1000)
	return
end

local repo = vim.fn.getcwd()
local root = vim.fn.tempname()
local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")
local function tool(name)
	return vim.fn.executable(name) == 1 or vim.fn.executable(vim.fs.joinpath(mason_bin, name)) == 1
end
local function sh(cmd, cwd)
	local res = vim.system(cmd, { cwd = cwd, text = true }):wait()
	assert(res.code == 0, table.concat(cmd, " ") .. " failed:\n" .. res.stderr)
end

-- XDG_CONFIG_HOME/nvim -> this checkout, so the child loads it and not ~/.config/nvim.
vim.fn.mkdir(root .. "/config", "p")
vim.uv.fs_symlink(repo, root .. "/config/nvim")

local source = {
	cpp = {
		"#include <cstdio>",
		"int add(int a, int b) {",
		"  int s = a + b;",
		"  return s;",
		"}",
		"int main() {",
		"  int r = add(2, 3);",
		'  std::printf("%d\\n", r);',
		"  return 0;",
		"}",
	},
	rust = {
		"fn add(a: i32, b: i32) -> i32 {",
		"    let s = a + b;",
		"    s",
		"}",
		"fn main() {",
		"    let r = add(2, 3);",
		'    println!("{}", r);',
		"}",
	},
}

local cases = {
	{
		name = "cpp",
		tools = { "g++", "clangd", "codelldb" },
		server = "clangd",
		setup = function(dir)
			vim.fn.writefile(source.cpp, dir .. "/main.cpp")
			vim.fn.writefile({
				vim.json.encode({ { directory = dir, command = "g++ -g main.cpp", file = "main.cpp" } }),
			}, dir .. "/compile_commands.json")
			return { file = dir .. "/main.cpp", call = { 7, 11 }, bp = 3, main = 6 }
		end,
		locals = { a = "2", b = "3" },
	},
	{
		name = "rust",
		tools = { "cargo", "codelldb" },
		server = "rust-analyzer",
		setup = function(dir)
			vim.fn.mkdir(dir .. "/src", "p")
			vim.fn.writefile({ "[package]", 'name = "demo"', 'version = "0.1.0"', 'edition = "2021"' }, dir .. "/Cargo.toml")
			vim.fn.writefile(source.rust, dir .. "/src/main.rs")
			sh({ "cargo", "build", "-q" }, dir)
			return { file = dir .. "/src/main.rs", call = { 6, 13 }, bp = 2, main = 5 }
		end,
		-- The rustup proxy exists without the component; run it to be sure.
		available = function()
			return vim.fn.executable("rust-analyzer") == 1
				and vim.system({ "rust-analyzer", "--version" }):wait().code == 0
		end,
		locals = { a = "2", b = "3" },
	},
}

local ran = 0
for _, case in ipairs(cases) do
	local missing = vim.tbl_filter(function(name)
		return not tool(name)
	end, case.tools)
	if case.available and not case.available() then
		table.insert(missing, case.server)
	end
	if #missing > 0 then
		print(("SKIP %s: missing %s"):format(case.name, table.concat(missing, ", ")))
	else
		local dir = root .. "/" .. case.name
		vim.fn.mkdir(dir, "p")
		local fx = case.setup(dir)
		local result_file = root .. "/" .. case.name .. ".json"
		local res = vim.system({ vim.v.progpath, "--headless", "-c", "luafile " .. repo .. "/tests/cpp_rust_integration.lua" }, {
			cwd = dir,
			text = true,
			env = {
				XDG_CONFIG_HOME = root .. "/config",
				-- Persisted breakpoints must not land in the real state dir.
				XDG_STATE_HOME = root .. "/state",
				CPP_RUST_CHILD = "1",
				CPP_RUST_RESULT = result_file,
				CPP_RUST_FILE = fx.file,
				CPP_RUST_SERVER = case.server,
				CPP_RUST_CALL_LINE = tostring(fx.call[1]),
				CPP_RUST_CALL_COL = tostring(fx.call[2]),
				CPP_RUST_BP_LINE = tostring(fx.bp),
				CPP_RUST_MAIN_LINE = tostring(fx.main),
			},
		}):wait(240000)
		assert(vim.fn.filereadable(result_file) == 1, case.name .. ": child wrote no result\n" .. (res.stderr or ""))
		local r = vim.json.decode(table.concat(vim.fn.readfile(result_file), "\n"))
		local label = case.name .. ": "
		assert(not r.error, label .. "child error: " .. tostring(r.error))
		assert(r.attached, label .. case.server .. " did not attach")
		assert(r.hover and r.hover:find("add"), label .. "hover on add() returned " .. tostring(r.hover))
		assert(r.stopped_line == fx.bp, label .. "expected stop on line " .. fx.bp .. ", got " .. tostring(r.stopped_line) .. "\n" .. r.messages)
		for name, value in pairs(case.locals) do
			assert(r.locals[name] == value, label .. ("local %s = %s, expected %s"):format(name, tostring(r.locals[name]), value))
		end
		assert(r.exit_code == 0, label .. "debuggee exit code " .. tostring(r.exit_code))
		print(("PASS %s: %s attached, breakpoint line %d, locals ok"):format(case.name, case.server, r.stopped_line))
		ran = ran + 1
	end
end

vim.fn.delete(root, "rf")
print(("CPP_RUST_INTEGRATION_OK (%d ran)"):format(ran))
