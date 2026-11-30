package.path = "./lua/?.lua;" .. package.path

-- clangd must be in the natively enabled server list; nothing else starts it.
local enabled = {}
local original_enable, original_config = vim.lsp.enable, vim.lsp.config
vim.lsp.enable = function(names)
	vim.list_extend(enabled, type(names) == "table" and names or { names })
end
vim.lsp.config = function() end
package.loaded["config.tsgo"] = { setup = function() end }
dofile("lua/config/lsp.lua")
vim.lsp.enable, vim.lsp.config = original_enable, original_config
assert(vim.tbl_contains(enabled, "clangd"), "clangd must be passed to vim.lsp.enable")

-- C and C++ get a codelldb launch configuration when no launch.json exists.
local dap = { adapters = {}, configurations = {} }
package.loaded.dap = dap
-- dofile, not require: the runtimepath loader would pick ~/.config/nvim's copy first.
dofile("lua/config/dap/codelldb.lua").register_codelldb_dap()
assert(dap.adapters.codelldb, "codelldb adapter must be registered")
for _, ft in ipairs({ "c", "cpp" }) do
	local configs = dap.configurations[ft]
	assert(configs and #configs > 0, ft .. " needs a default DAP configuration")
	assert(configs[1].type == "codelldb", ft .. " configuration must use the codelldb adapter")
	assert(configs[1].request == "launch")
	assert(type(configs[1].args) == "function", ft .. " launch must prompt for arguments")
	local attach = vim.iter(configs):find(function(c)
		return c.request == "attach"
	end)
	assert(attach and attach.type == "codelldb" and attach.pid, ft .. " needs an attach-to-process configuration")
	local build = vim.iter(configs):find(function(c)
		return c.name == "Build and launch"
	end)
	assert(build and build.type == "codelldb" and type(build.program) == "function", ft .. " needs a build-then-launch configuration")
end

-- cmake-tools debugs through an adapter that actually exists.
local cmake
for _, spec in ipairs(dofile("lua/plugins/cpp.lua")) do
	if spec[1] == "Civitasv/cmake-tools.nvim" then
		cmake = spec
	end
end
assert(cmake, "cmake-tools spec not found")
local adapter = cmake.opts.cmake_dap_configuration.type
assert(dap.adapters[adapter], "cmake-tools debugs with unregistered adapter: " .. adapter)

print("CPP_RUST_CONFIG_OK")
