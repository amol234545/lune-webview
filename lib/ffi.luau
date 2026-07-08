local ffi = require("@lune/ffi")
local c = ffi.c

local webview_functions = {
	webview_create = {
		parameters = { "i32", "pointer" },
		result = "pointer",
	},

	webview_destroy = {
		parameters = { "pointer" },
		result = "void",
	},

	webview_run = {
		parameters = { "pointer" },
		result = "void",
	},

	webview_terminate = {
		parameters = { "pointer" },
		result = "void",
	},

	-- webview_dispatch = {
	-- 	parameters = {
	-- 		"pointer",
	-- 		{
	-- 			["function"] = {
	-- 				parameters = { "pointer", "pointer" },
	-- 				result = "void",
	-- 			},
	-- 		},
	-- 		"pointer",
	-- 	},
	-- 	result = "void",
	-- },

	webview_get_window = {
		parameters = { "pointer" },
		result = "pointer",
	},

	webview_set_title = {
		parameters = { "pointer", "buffer" },
		result = "void",
	},

	webview_set_size = {
		parameters = { "pointer", "i32", "i32", "i32" },
		result = "void",
	},

	webview_navigate = {
		parameters = { "pointer", "buffer" },
		result = "void",
	},

	webview_set_html = {
		parameters = { "pointer", "pointer" },
		result = "void",
	},

	webview_init = {
		parameters = { "pointer", "buffer" },
		result = "void",
	},

	webview_eval = {
		parameters = { "pointer", "buffer" },
		result = "void",
	},

	webview_bind = {
		parameters = { "pointer", "buffer", "function", "pointer" },
		result = "void",
	},

	webview_unbind = {
		parameters = { "pointer", "buffer" },
		result = "void",
	},

	webview_return = {
		parameters = { "pointer", "buffer", "i32", "buffer" },
		result = "void",
	},
}

local mappings = {
	["pointer"] = c.void:ptr(),
	["buffer"] = c.char:ptr(),
	["void"] = c.void,

	["i32"] = c.int32,
	["u32"] = c.uint32,
	["i64"] = c.int64,
	["u64"] = c.uint64,

	["f32"] = c.float,
	["f64"] = c.double,
}

local webview_callables = {}

for name, func in webview_functions do
	local params = {}

	for _, param in func.parameters do
		table.insert(params, mappings[param])
	end

	webview_callables[name] = c.fn(params, mappings[func.result])
end
print(webview_callables)
