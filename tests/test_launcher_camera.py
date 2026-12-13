"""Exercise launcher scrolling and camera preference migration in the real QML consumers."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class LauncherCamera(unittest.TestCase):
    def test_scrolling_and_camera_preferences(self):
        for saved in (None, {}, {"cameraEnabled": True}, {"cameraEnabled": False}):
            with self.subTest(saved=saved), tempfile.TemporaryDirectory() as temp:
                base = Path(temp)
                shell = base / "quickshell"
                shutil.copytree(ROOT / "home/.config/quickshell", shell)
                shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
                shutil.copyfile(ROOT / "tests/launcher_camera.qml", shell / "launcher_camera.qml")
                applications = base / "data/applications"
                applications.mkdir(parents=True)
                for i in range(12):
                    (applications / f"fixture-{i:02}.desktop").write_text(
                        f"[Desktop Entry]\nType=Application\nName=Eclipse Scroll Fixture {i:02}\nExec=true\n")
                state = base / "state/quickshell"
                state.mkdir(parents=True)
                if saved is not None:
                    (state / "settings.json").write_text(json.dumps(saved))
                binary = base / "bin"
                binary.mkdir()
                curl = binary / "curl"
                curl.write_text("#!/bin/sh\nexit 1\n")
                curl.chmod(0o755)
                runtime = base / "runtime"
                runtime.mkdir(mode=0o700)
                env = dict(os.environ, HOME=temp, QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                           XDG_STATE_HOME=str(base / "state"), XDG_CONFIG_HOME=str(base / "config"),
                           XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                           XDG_DATA_DIRS=str(base / "empty"), XDG_RUNTIME_DIR=str(runtime),
                           EXPECTED_CAMERA=str(bool(saved and saved.get("cameraEnabled"))).lower(),
                           PATH=str(binary) + os.pathsep + os.environ["PATH"])
                for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                    env.pop(key, None)
                result = subprocess.run(["qs", "-p", str(shell / "launcher_camera.qml"), "--no-color"],
                                        env=env, text=True, capture_output=True, timeout=10)
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn("LAUNCHER_CAMERA_PASSED", output)


if __name__ == "__main__":
    unittest.main()
