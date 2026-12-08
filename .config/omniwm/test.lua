-- Run from the repository root: lua .config/omniwm/test.lua
local handlers, actions = {}, {}
omniwm = {
    on = function(name, handler) handlers[name] = handler end,
    dispatch = function(...) actions[#actions + 1] = { ... } end,
}
dofile(".config/omniwm/init.luau.symlink")

local meet = { id = "meet", workspace = "1", column = 1, columnSize = 1 }
local t3 = { id = "t3", bundleId = "com.t3tools.t3code", workspace = "10", column = 3 }
local event = { id = meet.id, windows = { meet, t3 }, title = "Meet - Standup — Little Zen" }

handlers["window.title"](event)
assert(#actions == 0, "leave existing windows in place")
meet.title = "Pull request — Little Zen"
handlers["window.open"](event)
assert(#actions == 0, "leave other Little Zen windows in place")
handlers["window.title"](event)
assert(#actions == 3, "route and focus when the Meet title arrives")
assert(table.concat(actions[1], " ") == "window move-to-workspace meet 10")
assert(table.concat(actions[2], " ") == "window place-in-own-column meet 4")
assert(table.concat(actions[3], " ") == "window focus meet")
handlers["window.title"](event)
assert(#actions == 3, "only route and focus once")

meet.title, meet.workspace = event.title, t3.workspace
handlers["window.open"](event)
assert(#actions == 5 and actions[4][4] == 3, "account for the anchor shifting left")
assert(table.concat(actions[5], " ") == "window focus meet")

meet.column = t3.column + 1
handlers["window.open"](event)
assert(#actions == 6 and table.concat(actions[6], " ") == "window focus meet", "focus even if it is already beside T3 Code")

event.windows = { meet }
handlers["window.open"](event)
assert(#actions == 6, "leave Meet in place without T3 Code")
