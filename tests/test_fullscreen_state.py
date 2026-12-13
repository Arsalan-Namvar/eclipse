"""Fullscreen events refresh the model consumed by edge decorations."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]
HYPRCTL = '''#!/usr/bin/env python3
import json
from pathlib import Path
import sys
state = Path(__file__).with_name("reads")
if sys.argv[1] == "clients":
    n = int(state.read_text()) if state.exists() else 0
    state.write_text(str(n + 1))
    print(json.dumps([{"mapped": True, "address": "0xfixture", "workspace": {"id": 1}, "fullscreen": 2 if n == 1 else 0}]))
elif sys.argv[1] in ("workspaces", "monitors", "binds"):
    print("[]")
else:
    print("{}")
'''


class FullscreenState(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_enter_and_exit_refresh_edge_coverage(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/fullscreen_state.qml", config / "fullscreen_state.qml")
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text(HYPRCTL)
            helper.chmod(0o755)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       XDG_RUNTIME_DIR=str(runtime), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(config / "fullscreen_state.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=10)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("FULLSCREEN_STATE_PASSED", output)


if __name__ == "__main__":
    unittest.main()
