"""Render connection panels with real services on isolated, unavailable buses."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class ConnectionLanguage(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell required")
    def test_live_language_changes(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/connection_language.qml", shell / "connection_language.qml")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"language": "en"}))
            binary = base / "bin"
            binary.mkdir()
            for name, body in {
                "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                "nmcli": '#!/bin/sh\nexit 1\n',
            }.items():
                path = binary / name
                path.write_text(body)
                path.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       DBUS_SYSTEM_BUS_ADDRESS="unix:path=" + temp + "/no-system-bus",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "connection_language.qml"), "--no-color"],
                                    env=env, text=True, capture_output=True, timeout=9)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("CONNECTION_LANGUAGE_PASSED", output)
            for error in ("TypeError", "ReferenceError", "Binding loop"):
                self.assertNotIn(error, output)


if __name__ == "__main__":
    unittest.main()
