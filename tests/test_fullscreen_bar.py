"""Fullscreen OSD stacking must not promote panels or notifications."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class FullscreenBar(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_readout_stacking_and_interruption(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/fullscreen_bar.qml", config / "fullscreen_bar.qml")
            # Keep watcher ownership and IPC discovery away from the live shell.
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            display = os.environ["WAYLAND_DISPLAY"]
            socket = Path(display)
            if not socket.is_absolute():
                socket = Path(os.environ["XDG_RUNTIME_DIR"]) / socket
            (runtime / "wayland-test").symlink_to(socket)
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       XDG_RUNTIME_DIR=str(runtime), WAYLAND_DISPLAY="wayland-test",
                       QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(config / "fullscreen_bar.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("FULLSCREEN_BAR_PASSED", output)
            self.assertNotIn("FAIL!", output)
            self.assertNotIn("TypeError", output)
            self.assertNotIn("Type QVariant cannot be used across IPC", output)


if __name__ == "__main__":
    unittest.main()
