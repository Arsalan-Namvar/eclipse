"""Exercise peripheral aggregation, battery chips and bounded detail rows."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class DeviceBatteries(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and Wayland required")
    def test_collection_and_surfaces(self):
        for mode in ("collect", "surface"):
            with self.subTest(mode=mode), tempfile.TemporaryDirectory() as temp:
                base = Path(temp)
                shell = base / "quickshell"
                shutil.copytree(ROOT / "home/.config/quickshell", shell)
                shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
                shutil.copyfile(ROOT / "tests/device_batteries.qml", shell / "device_batteries.qml")
                if mode == "surface":
                    # Only the hardware boundary is replaced; chips, grouping,
                    # detail card, scrolling and activation are production.
                    (shell / "services/DeviceService.qml").write_text('''pragma Singleton
import QtQuick
QtObject { property var devices: [] }
''')
                state = base / "state/quickshell"
                state.mkdir(parents=True)
                (state / "settings.json").write_text(json.dumps({"language": "en", "clipboardHistory": False}))
                binary = base / "bin"
                binary.mkdir()
                for name, body in {
                    "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                    "curl": '#!/bin/sh\nexit 1\n',
                    "wl-paste": '#!/bin/sh\nexit 1\n',
                }.items():
                    path = binary / name
                    path.write_text(body)
                    path.chmod(0o755)
                env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                           XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                           XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                           ECLIPSE_BATTERY_TEST=mode, PATH=str(binary) + os.pathsep + os.environ["PATH"])
                for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                    env.pop(key, None)
                result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "device_batteries.qml"), "--no-color"],
                                        env=env, text=True, capture_output=True, timeout=9)
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn("DEVICE_BATTERIES_PASSED", output)
                self.assertNotIn("Binding loop", output)
                self.assertNotIn("TypeError", output)
                self.assertNotIn("ReferenceError", output)


if __name__ == "__main__":
    unittest.main()
