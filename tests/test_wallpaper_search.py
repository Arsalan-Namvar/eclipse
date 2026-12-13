"""Exercise production appearance panel searches and keyboard event propagation."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class WallpaperSearch(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and a Wayland session are required")
    def test_search_keys_and_async_selection(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/wallpaper_search.qml", shell / "wallpaper_search.qml")
            # Replace only service/transport boundaries. The panel, carousels,
            # delegates, footer editor, focus and key handlers are production.
            (shell / "services/WallpaperService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property var wallpapers: []
    property var animated: []
    property string chosen: "/ocean.png"
    property bool scanning: false
    readonly property var favourites: []
    function isMotion(path) { return /\\.(mp4|webm|mkv|mov|gif)$/i.test(path) }
    function isFavourite(path) { return false }
    property var calls: []
    function scan() {
        Qt.callLater(() => {
            wallpapers = [
                {name: "Night Lake", path: "/lake.png"},
                {name: "Ocean", path: "/ocean.png"},
                {name: "Northern Lights", path: "/north.png"},
                {name: "NL Observatory", path: "/observatory.png"}
            ]
            animated = [
                {name: "Night Loop", path: "/loop.webm", poster: "/loop.png"},
                {name: "Ocean Motion", path: "/ocean.webm", poster: "/ocean.png"},
                {name: "NL Motion", path: "/nl.webm", poster: "/nl.png"}
            ]
        })
    }
    function apply(path) { calls = calls.concat([path]); chosen = path }
}
''')
            (shell / "services/ThemeService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property string activeId: "adaptive"
    property var dynamicColors: null
    property var availableThemes: [
        {id: "adaptive", name: "Adaptive", badge: "From Wallpaper", adaptive: true},
        {id: "fixed", name: "Fixed", badge: "Palette", adaptive: true}
    ]
    property var calls: []
    function setTheme(id) { calls = calls.concat([id]); activeId = id }
}
''')
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"clipboardHistory": False, "language": "en"}))
            binary = base / "bin"
            binary.mkdir()
            for name, body in {
                "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                "curl": "#!/bin/sh\nexit 1\n",
                "wl-paste": "#!/bin/sh\nexit 1\n",
            }.items():
                helper = binary / name
                helper.write_text(body)
                helper.chmod(0o755)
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
            result = subprocess.run(
                ["dbus-run-session", "--", "qs", "-p", str(shell / "wallpaper_search.qml"), "--no-color"],
                env=env, text=True, capture_output=True, timeout=9)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("WALLPAPER_SEARCH_PASSED", output)


if __name__ == "__main__":
    unittest.main()
