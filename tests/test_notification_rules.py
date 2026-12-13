"""Per-app delivery policies and temporary history images, on a private D-Bus."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).parents[1]


class NotificationPolicies(unittest.TestCase):
    def test_delivery_lifetimes_and_picture_restart_cleanup(self):
        if not all(shutil.which(command) for command in ("qs", "dbus-run-session", "gdbus")):
            self.skipTest("Quickshell and D-Bus tools are required")
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            name = "notification_rules.qml"
            shutil.copyfile(ROOT / "tests" / name, config / name)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            image = base / "temporary picture.svg"
            image.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40"><!-- notification fixture --><circle cx="20" cy="20" r="18" fill="gold"/></svg>')
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_RUNTIME_DIR=str(runtime),
                       QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       ECLIPSE_NOTIFICATION_IMAGE=str(image))
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            for restore, marker in (("0", "NOTIFICATION_RULES_PASSED"),
                                    ("1", "NOTIFICATION_PICTURES_RESTORED")):
                env["ECLIPSE_NOTIFICATION_RESTORE"] = restore
                result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(config / name), "--no-color"],
                                        env=env, capture_output=True, text=True, timeout=12)
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn(marker, output)
                self.assertNotIn("TypeError", output)
                if restore == "0":
                    self.assertFalse(image.exists())
                    pictures = list((base / "state/quickshell/notification-pictures").glob("*"))
                    self.assertEqual(len(pictures), 1)
                    self.assertIn("notification fixture", pictures[0].read_text())
            deadline = time.monotonic() + 1
            while list((base / "state/quickshell/notification-pictures").glob("*")) and time.monotonic() < deadline:
                time.sleep(0.02)
            self.assertEqual(list((base / "state/quickshell/notification-pictures").glob("*")), [])


if __name__ == "__main__":
    unittest.main()
