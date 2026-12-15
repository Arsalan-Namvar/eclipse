-- Behavior boundaries for profile migration; run from the repository root.
package.path = "home/.config/hypr/?.lua;" .. package.path
local keymap = require("modules.keymap")

local legacy = {
    ["Shell · Open the notes"] = "SUPER + S",
    ["Shell · Open the capture surface"] = "SUPER + SHIFT + S",
    ["Utilities · Restart the shell"] = "SUPER + CTRL + R",
    ["Applications · Open a terminal"] = "control + meta + t",
    ["Shell · Capture a region"] = "",
    ["Personal · Unrelated command"] = "SUPER + ALT + Z",
    ["Shell · Open the games"] = "SUPER + ALT + G",
}
local migrated = keymap.migrate(legacy, 0)
assert(migrated["Shell · Open the notes"] == nil, "inherited Notes key must follow the new default")
assert(migrated["Shell · Open the capture surface"] == nil, "inherited Capture key must not collide with scratchpad send")
assert(migrated["Utilities · Restart the shell"] == nil, "inherited restart chord must be released for recording")
assert(migrated["Applications · Open a terminal"] == "control + meta + t", "custom binding must survive")
assert(migrated["Shell · Open the palette"] == "", "custom wins over the new palette default regardless modifier spelling")
assert(migrated["Shell · Capture a region"] == "", "explicitly unbound action must stay unbound")
assert(migrated["Personal · Unrelated command"] == legacy["Personal · Unrelated command"], "unrelated custom action must survive")
assert(migrated["Shell · Open the games"] == nil, "retired action must disappear")
assert(legacy["Shell · Open the notes"] == "SUPER + S", "migration must not mutate input")

local current = keymap.migrate({ ["Shell · Open the notes"] = "SUPER + S" }, keymap.version)
assert(current["Shell · Open the notes"] == "SUPER + S", "post-migration customization must not be remigrated")

local path = os.tmpname()
local file = assert(io.open(path, "w"))
file:write("Shell · Open the notes\tSUPER + S\nShell · Open the capture surface\tSUPER + SHIFT + S\n")
file:close()
local effective = keymap.load(path)
os.remove(path)
assert(effective["Shell · Open the notes"] == "SUPER + CTRL + N")
assert(effective["Shell · Open the capture surface"] == "SUPER + CTRL + C")
assert(effective["Workspaces · Toggle the scratchpad"] == "SUPER + S")
assert(effective["Workspaces · Move the window to the scratchpad"] == "SUPER + SHIFT + S")

local revised = keymap.migrate({
    ["Shell · Open settings"] = "SUPER + CTRL + S",
    ["Applications · Open the browser"] = "SUPER + B",
}, 1)
assert(revised["Shell · Open settings"] == nil, "old Settings default must adopt comma")
assert(revised["Applications · Open the browser"] == "SUPER + B", "version 2 must not remigrate unrelated customized chords")
assert(keymap.migrate({ ["Shell · Open settings"] = "SUPER + ALT + S" }, 1)["Shell · Open settings"] == "SUPER + ALT + S")
assert(keymap.migrate({ ["Shell · Open settings"] = "" }, 1)["Shell · Open settings"] == "")
local collision = keymap.migrate({ ["Personal · Command"] = "SUPER + comma" }, 1)
assert(collision["Shell · Open settings"] == "", "custom comma action must win without firing Settings too")
assert(keymap.defaults()["Shell · Open settings"] == "SUPER + comma")

local customized = { ["Shell · Open the notes"] = "alt + meta + left",
    ["Shell · Capture a region"] = "", ["Shell · Open settings"] = "SUPER + ALT + S" }
local resolved = keymap.migrate(customized, keymap.version)
assert(resolved["Screens · Focus the screen left"] == "", "current profiles must release colliding defaults")
assert(resolved["Shell · Open the notes"] == customized["Shell · Open the notes"], "saved chord must win")
assert(resolved["Shell · Capture a region"] == "", "explicit unbinding must survive collision resolution")
assert(resolved["Shell · Open settings"] == customized["Shell · Open settings"], "current customization must not be remigrated")
assert(customized["Screens · Focus the screen left"] == nil, "collision resolution must not mutate input")
local plain = keymap.load("/dev/null")
assert(plain["Screens · Focus the screen left"] == "SUPER + ALT + left", "no profile must retain default focus chord")
assert(plain["Screens · Move the window to the screen left"] == "SUPER + ALT + SHIFT + left", "no profile must retain default move chord")
local explicit = keymap.migrate({ ["Shell · Open the notes"] = "SUPER + ALT + left",
    ["Screens · Focus the screen left"] = "SUPER + ALT + left" }, keymap.version)
assert(explicit["Screens · Focus the screen left"] == "SUPER + ALT + left", "explicit saved assignments must not be silently discarded")

local v2 = keymap.migrate({ ["Shell · Open settings"] = "SUPER + CTRL + S",
    ["Shell · Open the clipboard history"] = "SUPER + CTRL + V",
    ["Shell · Open Wi-Fi"] = "" }, 2)
assert(v2["Shell · Open settings"] == "SUPER + CTRL + S", "v2 Settings customization is not a legacy default")
assert(v2["Shell · Open the development servers"] == "", "saved Settings takes precedence over Servers")
assert(v2["Shell · Open the clipboard history"] == "SUPER + CTRL + V", "explicit history shortcut must survive")
assert(v2["Shell · Open the virtual machines"] == "", "saved clipboard history takes precedence over VMs")
assert(v2["Shell · Open Wi-Fi"] == "", "explicitly unbound Wi-Fi must stay unbound")
assert(plain["Shell · Open Wi-Fi"] == "SUPER + CTRL + I", "Wi-Fi is bound for a fresh profile")

print("Keyboard migration: legacy cutover, custom precedence, retirement, version and first-boot TSV passed")
