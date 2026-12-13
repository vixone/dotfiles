-- Run from the chezmoi source root: lua docs/tests/pi-finder-links.lua
-- Load the real callback without starting any process or loading plugins.
local handlers, calls, regular = {}, {}, true
local function identity(value) return value end
package.loaded.wezterm = {
	config_dir = "dot_config/wezterm",
	home_dir = "/tmp",
	plugin = { require = function() return { apply_to_config = function() end } end },
	action = setmetatable({}, { __index = function() return identity end }),
	action_callback = identity,
	format = identity,
	font = identity,
	default_hyperlink_rules = function() return {} end,
	on = function(name, callback) handlers[name] = callback end,
	run_child_process = function(argv)
		table.insert(calls, argv)
		if regular == "error" then error("unavailable") end
		return regular, "", ""
	end,
}
local config = dofile("dot_config/wezterm/wezterm.lua")
assert(config.bypass_mouse_reporting_modifiers == "CMD")
local pane = {}
local function click(uri, mods, selection)
	calls = {}
	local window = {
		keyboard_modifiers = function()
			if mods == "error" then error("no window") end
			return mods
		end,
		get_selection_text_for_pane = function(_, actual)
			assert(actual == pane)
			if selection == "error" then error("no selection state") end
			return selection
		end,
	}
	assert(handlers["open-uri"](window, pane, uri) == false, uri)
	return calls
end

local namespace = "/dev/null/pi-reveal/"
local tag = namespace .. "v1/"
local target = tag .. "%2Ftmp%2FP%2FA%20B%23C.txt"
local got = click(target, "SUPER", "")
assert(#got == 2 and table.concat(got[1], "|") == "/bin/test|-f|/tmp/P/A B#C.txt")
assert(table.concat(got[2], "|") == "/usr/bin/open|-R|/tmp/P/A B#C.txt")
assert(#click(target, "NONE", "") == 0 and #click(target, "SUPER", "selected") == 0)
for _, mods in ipairs({ "", "CTRL", "SUPER|SHIFT", "NOTSUPER", "error", false }) do
	assert(#click(target, mods, "") == 0)
end
assert(#click(target, nil, "") == 0 and #click(target, "SUPER", nil) == 0)
assert(#click(target, "SUPER", "error") == 0 and #click(target, "SUPER", " ") == 0)
assert(#click(namespace, "SUPER", "") == 0 and #click(namespace .. "v2/%2Fa", "SUPER", "") == 0)
for _, payload in ipairs({
	"", "relative", "/tmp/a", "%2ftmp%2Fa", "%2Ftmp%2F%61", "%2Fa%", "%2Fa%0", "%2Fa%GG",
	"%2F", "%2F%2Fhost%2Fa", "%2Fa%2F%2Fb", "%2Fa%2F", "%2Fa%2F.", "%2F..%2Fa", "%2Fa%2F.%2Fb",
	"%2Fa%00", "%2Fa%0A", "%2Fa%1B", "%2Fa%7F", "%2Fa%C2%80", "%2Fa%C2%9F", "%2Fa%5Cb",
	"%2Fa%C0%AF", "%2Fa%ED%A0%80", "%2Fa%E0", "%2Fa%FF", "%2Fa%F4%90%80%80", "%2Faé", "%2Fa?",
	"%2Fdev%2Fnull%2Fpi-reveal%2Fv1%2Ffoo", "%2F" .. string.rep("a", 8192 - #tag - 2),
}) do
	assert(#click(tag .. payload, "SUPER", "") == 0, payload)
end
assert(#click(tag .. "%2F" .. string.rep("a", 8192 - #tag - 3), "SUPER", "") == 2)
local special = click(tag .. "%2Ftmp%2F-%CE%B4%F0%9F%99%82%2520%27%3B%24%28x%29%7C~._", "SUPER", "")
assert(#special == 2 and #special[2] == 3 and special[2][3] == "/tmp/-δ🙂%20';$(x)|~._")
for _, state in ipairs({ false, "error" }) do
	regular = state
	for _, name in ipairs({ "missing", "directory" }) do
		local failed = click(tag .. "%2Ftmp%2F" .. name, "SUPER", "")
		assert(#failed == 1 and failed[1][1] == "/bin/test")
	end
end
regular = true
for _, uri in ipairs({ "https://example.com/a?b=1#c", "file:///tmp/file.txt", "/tmp/file.txt", "relative.txt" }) do
	local routed = click(uri, "SUPER", "")
	assert(#routed == 1 and table.concat(routed[1], "|") == "open|-a|Microsoft Edge|" .. uri)
end
print("Pi Finder link dispatch passed")
