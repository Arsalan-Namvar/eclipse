"""Exercise the real shortcut grouping and both reference surfaces in private state."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]

class KeySheet(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and shutil.which("dbus-run-session"), "Quickshell required")
    def test_grouped_search_and_window(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/key_sheet.qml", shell / "key_sheet.qml")
            (shell / "services/HyprlandService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property var binds: []
    property var clients: []
    function loadBinds() {}
    function spell(bind) { return bind.key }
}
''')
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\necho "[]"\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "key_sheet.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("KEY_SHEET_PASSED", output)
            self.assertNotIn("ReferenceError", output)
            self.assertNotIn("TypeError", output)
            self.assertNotIn("Binding loop", output)

if __name__ == "__main__":
    unittest.main()
