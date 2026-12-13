"""Exercise launcher results, pointer activation and argv without launching commands."""
import collections
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).parents[1]
COMMAND = '''printf '%s\\n' "a & b"; $(touch "$HOME/SHOULD_NOT_EXIST")'''


class LauncherActions(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_results_and_activation(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/launcher_actions.qml", shell / "launcher_actions.qml")
            applications = base / "data/applications"
            applications.mkdir(parents=True)
            (applications / "math.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Arithmetic Fixture\n"
                "Keywords=12 * 34;\nExec=never-start-this-fixture\n")
            (applications / "other.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Other Fixture\nExec=never-start-this-fixture\n")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"clipboardHistory": False, "language": "en"}))
            binary = base / "bin"
            binary.mkdir()
            captures = base / "captures"
            captures.mkdir()
            # Capture the actual execDetached boundary. In particular, the sh
            # entry never evaluates the command and kitty never opens a window.
            helper = binary / "capture"
            helper.write_text(f"#!{sys.executable}\n" + '''import json
import os
from pathlib import Path
import sys
import tempfile
# Other imported services probe optional tools through sh. Report those as
# unavailable without mixing them into launcher activation captures.
if Path(sys.argv[0]).name == "sh" and sys.argv[1:] in (
        ["-c", "command -v hyprsunset"], ["-c", "command -v hyprpicker"]):
    sys.exit(1)
folder = Path(os.environ["LAUNCHER_CAPTURES"])
fd, name = tempfile.mkstemp(dir=folder, suffix=".pending")
with os.fdopen(fd, "w") as stream:
    json.dump([Path(sys.argv[0]).name, *sys.argv[1:]], stream)
os.replace(name, name + ".json")
''')
            helper.chmod(0o755)
            for name in ("xdg-open", "sh", "kitty", "wl-copy", "gtk-launch"):
                (binary / name).symlink_to(helper)
            for name, body in {
                "curl": "#!/bin/sh\nexit 1\n",
                "wl-paste": "#!/bin/sh\nexit 1\n",
                "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
            }.items():
                stub = binary / name
                stub.write_text(body)
                stub.chmod(0o755)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       XDG_STATE_HOME=str(base / "state"), XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       XDG_DATA_DIRS=str(base / "empty"), XDG_RUNTIME_DIR=str(runtime),
                       LAUNCHER_CAPTURES=str(captures), LAUNCHER_COMMAND=COMMAND,
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(shell / "launcher_actions.qml"), "--no-color"],
                                    env=env, text=True, capture_output=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("LAUNCHER_ACTIONS_PASSED", output)
            expected = [
                ["wl-copy", "--", "408"],
                ["xdg-open", "https://www.google.com/search?q=caf%C3%A9%20%26%20tea%20%231%20%2B%202%3F"],
                ["xdg-open", "https://example.com:8443/path?q=a&b=two#part"],
                ["sh", "-c", COMMAND],
                ["kitty", "--hold", "sh", "-c", COMMAND],
                ["gtk-launch", "math.desktop"],
            ]
            deadline = time.monotonic() + 2
            files = list(captures.glob("*.json"))
            while len(files) < len(expected) and time.monotonic() < deadline:
                time.sleep(0.02)
                files = list(captures.glob("*.json"))
            actual = [json.loads(path.read_text()) for path in files]
            self.assertEqual(collections.Counter(map(tuple, actual)), collections.Counter(map(tuple, expected)), output)
            self.assertFalse((base / "SHOULD_NOT_EXIST").exists(), "Launcher evaluated a command outside the isolated helper")


if __name__ == "__main__":
    unittest.main()
