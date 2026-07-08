local ffi = require("@lune/ffi")
local process = require("@lune/process")

local c = ffi.c


-- Webview C API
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
		parameters = { "pointer", "buffer" },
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
		parameters = {
			"pointer",
			"buffer",
			"function",
			"pointer",
		},
		result = "void",
	},

	webview_unbind = {
		parameters = {
			"pointer",
			"buffer",
		},
		result = "void",
	},

	webview_return = {
		parameters = {
			"pointer",
			"buffer",
			"i32",
			"buffer",
		},
		result = "void",
	},
}


-- Callback type:
-- void callback(const char* seq, const char* req, void* arg)
local webview_callback = c.fn(
	{
		c.char:ptr(),
		c.char:ptr(),
		c.void:ptr(),
	},
	c.void
)


local mappings = {
	pointer = c.void:ptr(),
	buffer = c.char:ptr(),
	void = c.void,

	i32 = c.int32,
	u32 = c.uint32,

	i64 = c.int64,
	u64 = c.uint64,

	f32 = c.float,
	f64 = c.double,

	["function"] = webview_callback,
}


-- Load native library
local function load_webview()

	local path

	if process.os == "windows" then
		-- Needed by webview.dll
		ffi.open("./dlls/WebView2Loader.dll")

		path = "./dlls/webview.dll"


	elseif process.os == "linux" then

		if process.arch == "x86_64" then
			path = "./dlls/libwebview.x86_64.so"

		elseif process.arch == "aarch64" then
			path = "./dlls/libwebview.aarch64.so"

		else
			error(
				"Unsupported Linux architecture: "
				.. process.arch
			)
		end


	elseif process.os == "macos" then

		path = "./dlls/libwebview.dylib"


	else
		error(
			"Unsupported OS: "
			.. process.os
		)
	end


	return ffi.open(path)
end


local dll = load_webview()


-- Generate callable functions
local webview = {}

for name, info in webview_functions do

	local params = {}

	for _, param in info.parameters do
		table.insert(
			params,
			mappings[param]
		)
	end


	webview[name] = c.fn(
		params,
		mappings[info.result]
	):callable(dll)

end

function webview.create_callback(fn)

	return webview_callback:closure(function(seq, req, arg)

		fn(
			seq,
			req,
			arg
		)

	end)

end


return webview
