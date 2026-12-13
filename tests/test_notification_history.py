"""History actions and sender reopening use private state and a private D-Bus."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class NotificationHistory(unittest.TestCase):
    def test_history_actions_and_sender_reopening_survive_restart(self):
        if not all(shutil.which(command) for command in ("qs", "dbus-run-session", "gdbus")):
            self.skipTest("Quickshell, dbus-run-session and gdbus are required")
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            name = "notification_history.qml"
            shutil.copyfile(ROOT / "tests" / name, config / name)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            binary = base / "bin"
            binary.mkdir()
            hyprctl = binary / "hyprctl"
            hyprctl.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            hyprctl.chmod(0o755)
            launches = base / "launches"
            launches.write_text("")
            launcher = binary / "notification-sender"
            launcher.write_text('#!/bin/sh\nprintf "sender\\n" >> "$ECLIPSE_NOTIFICATION_LAUNCHES"\n')
            launcher.chmod(0o755)
            icon = base / "sender.svg"
            icon.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><rect width="16" height="16" fill="gold"/></svg>')
            applications = base / "data/applications"
            applications.mkdir(parents=True)
            (applications / "org.eclipse.NotifySender.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Eclipse Regression Sender\n"
                f"Exec={launcher}\nIcon={icon}\nStartupWMClass=NotifySenderWindow\n")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            store = state / "notifications.json"
            store.write_text(json.dumps({"history": [{
                "id": 1, "live": True, "time": 1, "summary": "Restored sender",
                "body": "Private fixture", "appName": "Unregistered label",
                "desktopEntry": "org.eclipse.NotifySender", "icon": "", "image": "", "urgency": 1,
            }]}))
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_DATA_DIRS=str(base / "data"),
                       XDG_RUNTIME_DIR=str(runtime), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"],
                       ECLIPSE_NOTIFICATION_LAUNCHES=str(launches),
                       ECLIPSE_NOTIFICATION_ICON=icon.as_uri())
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            for restore, marker in (("0", "NOTIFICATION_HISTORY_SAVED"),
                                    ("1", "NOTIFICATION_HISTORY_RESTORED")):
                env["ECLIPSE_NOTIFICATION_RESTORE"] = restore
                result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(config / name), "--no-color"],
                                        env=env, capture_output=True, text=True, timeout=8)
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn(marker, output)
                self.assertNotIn("TypeError", output)
                if restore == "0":
                    entries = json.loads(store.read_text())["history"]
                    self.assertEqual(len(entries), 1)
                    self.assertEqual(entries[0]["desktopEntry"], "org.eclipse.NotifySender")
                    self.assertNotIn("live", entries[0])
                    self.assertEqual(launches.read_text().splitlines(), ["sender", "sender"])
            self.assertEqual(json.loads(store.read_text())["history"], [])
            self.assertEqual(launches.read_text().splitlines(), ["sender", "sender", "sender"])


if __name__ == "__main__":
    unittest.main()
