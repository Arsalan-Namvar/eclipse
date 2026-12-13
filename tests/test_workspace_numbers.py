"""Exercise workspace numbering and the real settings control in private state."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class WorkspaceNumbers(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_presentation_and_machine_preference(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/workspace_numbers.qml", config / "workspace_numbers.qml")
            # Supply three connectors without altering the real compositor or routing logic.
            service = config / "services/HyprlandService.qml"
            source = service.read_text()
            start = source.index("    readonly property var screenOrder: {")
            end = source.index("\n    }", start) + len("\n    }")
            service.write_text(source[:start] + '    readonly property var screenOrder: ["left", "right", "third"]' + source[end:])
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(config / "workspace_numbers.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("WORKSPACE_NUMBERS_FINISHED", output)
            self.assertNotIn("FAIL!", output)
            # Read the durable state after the debounce, then reload the real service.
            settings = base / "quickshell/settings.json"
            self.assertEqual(json.loads(settings.read_text())["workspaceNumbers"], "real")
            reload = config / "reload.qml"
            reload.write_text('import QtQuick\nimport Quickshell\nimport "services"\nShellRoot { Timer { interval: 10; running: true; repeat: true; onTriggered: { if (!SettingsService.arrived) return; if (SettingsService.workspaceNumbers !== "real") Qt.exit(1); else { console.log("WORKSPACE_PREFERENCE_RELOADED"); Qt.quit() } } } }\n')
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(reload), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("WORKSPACE_PREFERENCE_RELOADED", output)


if __name__ == "__main__":
    unittest.main()
