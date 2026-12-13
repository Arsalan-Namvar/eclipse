"""Exercise lock-background privacy and temporary idle inhibition without locking the session."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class LockIdle(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and a Wayland session are required")
    def test_wallpaper_privacy_and_keep_awake(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/lock_idle.qml", shell / "lock_idle.qml")
            # Replace only authentication and external state. Keep the actual
            # lock state machine, idle monitors, controls catalogue and tile.
            service = shell / "services/LockService.qml"
            service.write_text(service.read_text().replace(
                "import Quickshell.Services.Pam", 'import "../pamfixture"'))
            fixture = shell / "pamfixture"
            fixture.mkdir()
            (fixture / "qmldir").write_text(
                "PamContext 1.0 PamContext.qml\nsingleton PamResult 1.0 PamResult.qml\n")
            (fixture / "PamResult.qml").write_text('''pragma Singleton
import QtQuick
QtObject { enum Result { Success, MaxTries } }
''')
            (fixture / "PamContext.qml").write_text('''import QtQuick
QtObject {
    property string config: ""
    property bool active: false
    property bool responseRequired: true
    signal completed(int result)
    signal error(string error)
    signal pamMessage()
    function start() { active = true }
    function abort() { active = false }
    function respond(password) { completed(PamResult.Success) }
}
''')
            (shell / "services/WallpaperService.qml").write_text('''pragma Singleton
import QtQuick
QtObject { property string currentWallpaper: "" }
''')
            (shell / "services/FaceService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool listed: true
    property var faces: []
    function refresh() {}
}
''')
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"lyrics": False}))
            binary = base / "bin"
            binary.mkdir()
            for name, script in {
                "hyprctl": '#!/bin/sh\ncase "$1" in devices) echo \'{"keyboards":[{"name":"main","main":true,"layout":"us,ir","active_keymap":"English (US)","capsLock":true}]}\';; clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                "grim": '#!/bin/sh\necho captured >> "$HOME/captures"\n',
                "cava": '#!/bin/sh\nsleep 10\n',
            }.items():
                helper = binary / name
                helper.write_text(script)
                helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(
                ["dbus-run-session", "--", "qs", "-p", str(shell / "lock_idle.qml"), "--no-color"],
                env=env, capture_output=True, text=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("LOCK_IDLE_PASSED", output)
            self.assertNotIn("Binding loop", output)
            self.assertEqual((base / "captures").read_text().splitlines(), ["captured"])
            saved = json.loads((state / "settings.json").read_text())
            self.assertNotIn("keepAwake", saved)


if __name__ == "__main__":
    unittest.main()
