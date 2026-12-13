"""Changing tray icons recover through themed, fallback, and missing images."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class TrayIcons(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_changing_icons_do_not_loop_and_recover_after_missing_icon(self):
        if not Path("/usr/share/icons/Papirus-Dark/22x22/panel/audio-volume-high.svg").exists():
            self.skipTest("Papirus-Dark panel icons are required")
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copyfile(ROOT / "tests/tray_icon.qml", config / "tray_icon.qml")
            (config / "tray-fixture.svg").write_text(
                '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24">'
                '<rect width="24" height="24" fill="white"/></svg>')
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_RUNTIME_DIR=str(runtime),
                       QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8")
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(config / "tray_icon.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("TRAY_ICON_PASSED", output)
            self.assertNotIn("Binding loop", output)


if __name__ == "__main__":
    unittest.main()
