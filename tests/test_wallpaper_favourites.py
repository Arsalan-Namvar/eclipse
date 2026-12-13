"""Exercise real wallpaper/settings services across isolated shell restarts."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class WallpaperFavourites(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and a Wayland session are required")
    def test_persistence_unstar_missing_and_filtered_folders(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/wallpaper_favourites.qml", shell / "wallpaper_favourites.qml")
            # Keep WallpaperService, SettingsService and the picker real; only
            # replace external wallpaper application/discovery and theme I/O.
            helper = shell / "scripts/theme_manager.py"
            helper.write_text('''#!/usr/bin/env python3
import json
import sys
responses = {
    "list-wallpapers": [
        {"name": "Sky", "path": "/sky.png", "folder": "nature/night"},
        {"name": "Root", "path": "/root.png", "folder": ""}],
    "list-animated": [{"name": "Loop", "path": "/loop.webm", "poster": "/poster.png", "folder": "clips"}],
    "get-state": {"currentWallpaper": "/root.png", "currentMotion": ""}
}
print(json.dumps(responses.get(sys.argv[1], {})))
''')
            helper.chmod(0o755)
            (shell / "services/ThemeService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property string activeId: "adaptive"
    property var dynamicColors: null
    property var availableThemes: [{id: "adaptive", name: "Adaptive", badge: "From Wallpaper", adaptive: true}]
    function setTheme(id) { activeId = id }
}
''')
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            settings = state / "settings.json"
            settings.write_text(json.dumps({"clipboardHistory": False, "language": "en"}))
            binary = base / "bin"
            binary.mkdir()
            for name, body in {
                "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                "curl": "#!/bin/sh\nexit 1\n",
                "wl-paste": "#!/bin/sh\nexit 1\n",
            }.items():
                command = binary / name
                command.write_text(body)
                command.chmod(0o755)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            display = os.environ["WAYLAND_DISPLAY"]
            socket = Path(display) if Path(display).is_absolute() else Path(os.environ["XDG_RUNTIME_DIR"]) / display
            (runtime / "wayland-test").symlink_to(socket)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_RUNTIME_DIR=str(runtime),
                       WAYLAND_DISPLAY="wayland-test", QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            for stage, marker in (("save", "SAVED"), ("restart", "PASSED")):
                result = subprocess.run(
                    ["dbus-run-session", "--", "qs", "-p", str(shell / "wallpaper_favourites.qml"), "--no-color"],
                    env=dict(env, FAVOURITES_STAGE=stage), text=True, capture_output=True, timeout=9)
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn("WALLPAPER_FAVOURITES_" + marker, output)
                expected = ["/sky.png", "/loop.webm", "/absent.png"] if stage == "save" else ["/absent.png"]
                self.assertEqual(json.loads(settings.read_text())["wallpaperFavourites"], expected)


if __name__ == "__main__":
    unittest.main()
