"""Exercise the real workspace strip and its Applications setting in private state."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]

class WorkspaceApplications(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_application_icons_and_settings(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/workspace_apps.qml", config / "workspace_apps.qml")
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            display = Path(os.environ["WAYLAND_DISPLAY"])
            socket = display if display.is_absolute() else Path(os.environ["XDG_RUNTIME_DIR"]) / display
            (runtime / "wayland-test").symlink_to(socket)
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       XDG_RUNTIME_DIR=str(runtime), WAYLAND_DISPLAY="wayland-test",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(config / "workspace_apps.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("WORKSPACE_APPS_FINISHED", output)
            self.assertNotIn("FAIL!", output)
            for error in ("TypeError", "ReferenceError", "Binding loop"):
                self.assertNotIn(error, output)

if __name__ == "__main__":
    unittest.main()
