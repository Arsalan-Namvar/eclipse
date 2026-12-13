"""Exercise real panel key dispatch without network, audio or power side effects."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class PanelShortcuts(unittest.TestCase):
    def test_panel_keys_and_confirmation(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            stubs = {
                "AudioService": '''property bool ready: false
property var sink: null
property var source: null
property var inputs: []
property var outputs: []
property var streams: []
property string icon: ""
property int volume: 42
property int ceiling: 100
property bool muted: false
function outputName(node) { return node ? node.name : "" }
function choose(node) { sink = node }
function chooseInput(node) { source = node }
''',
                "NetworkService": '''property bool radioOn: true
property bool wiredConnected: false
property bool scanning: false
property string stateLine: ""
property string connectionName: "Fixture"
property string icon: ""
property string busySsid: ""
property var networks: []
property var calls: []
function scan(rescan) {}
function strengthIcon(signal) { return "" }
function connect(ssid, password = "") { calls = calls.concat([["connect", ssid, password]]) }
function disconnect(ssid) { calls = calls.concat([["disconnect", ssid]]) }
''',
                "VpnService": '''property int watchers: 0
property var profiles: []
property string error: ""
function refresh() {}
''',
                "SessionService": '''property var calls: []
readonly property var actions: [
    {id: "lock", icon: "", label: "Lock", destructive: false},
    {id: "suspend", icon: "", label: "Suspend", destructive: false},
    {id: "logout", icon: "", label: "Log out", destructive: true},
    {id: "reboot", icon: "", label: "Restart", destructive: true},
    {id: "shutdown", icon: "", label: "Shut down", destructive: true}]
function run(id) { calls = calls.concat([id]) }
''',
                "BluetoothService": '''property bool enabled: true
property bool available: true
property bool busy: false
property bool blocked: false
property string summary: "Fixture"
property string icon: ""
property string error: ""
property var connectionDevice: null
property var listedDevices: []
property var calls: []
function connecting(device) { return !!device.working }
function deviceStatus(device) { return "Paired" }
function deviceIcon(device) { return "" }
function toggleConnection(device) {
    if (!enabled || busy || connectionDevice !== null || connecting(device)) return
    calls = calls.concat([device.name])
}
''',
            }
            for name, body in stubs.items():
                (shell / "services" / (name + ".qml")).write_text(
                    "pragma Singleton\nimport QtQuick\nQtObject {\n" + body + "}\n")
            shutil.copyfile(ROOT / "tests/panel_shortcuts.qml", shell / "panel_shortcuts.qml")
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8")
            env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
            env.pop("WAYLAND_DISPLAY", None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p",
                                     str(shell / "panel_shortcuts.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=10)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("PANEL_SHORTCUTS_PASSED", output)


if __name__ == "__main__":
    unittest.main()
