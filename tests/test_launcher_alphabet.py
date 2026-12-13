"""Exercise the production launcher alphabet, selection and refresh transitions."""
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


class LauncherAlphabet(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_alphabet_and_selection(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/launcher_alphabet.qml", shell / "launcher_alphabet.qml")
            applications = base / "data/applications"
            applications.mkdir(parents=True)
            for identity, name in [
                ("alpha-3", "álpha"), ("alpha-2", "Alpha"), ("alpha-1", "alpha"),
                ("bravo", "Bravo"), ("charlie", "Charlie"), ("delta", "Delta"),
                ("echo", "Echo"), ("foxtrot", "Foxtrot"), ("golf", "Golf"),
                ("zulu", "Zulu"), ("digits", "123 Tool"), ("tokyo", "東京"),
            ]:
                (applications / f"{identity}.desktop").write_text(
                    f"[Desktop Entry]\nType=Application\nName={name}\nExec=never-start-this-fixture\n")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"clipboardHistory": False, "language": "en"}))
            binary = base / "bin"
            binary.mkdir()
            captures = base / "captures"
            captures.mkdir()
            helper = binary / "gtk-launch"
            helper.write_text(f"#!{sys.executable}\n" + '''import json
import os
from pathlib import Path
import sys
import tempfile
fd, name = tempfile.mkstemp(dir=os.environ["LAUNCHER_CAPTURES"], suffix=".pending")
with os.fdopen(fd, "w") as stream:
    json.dump(sys.argv[1:], stream)
os.replace(name, name + ".json")
''')
            helper.chmod(0o755)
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
                       LAUNCHER_CAPTURES=str(captures),
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "launcher_alphabet.qml"), "--no-color"],
                                    env=env, text=True, capture_output=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("LAUNCHER_ALPHABET_PASSED", output)
            expected = [[name + ".desktop"] for name in ("zulu", "digits", "tokyo", "alpha-2")]
            deadline = time.monotonic() + 2
            files = list(captures.glob("*.json"))
            while len(files) < len(expected) and time.monotonic() < deadline:
                time.sleep(0.02)
                files = list(captures.glob("*.json"))
            actual = [json.loads(path.read_text()) for path in files]
            self.assertEqual(collections.Counter(map(tuple, actual)), collections.Counter(map(tuple, expected)), output)


if __name__ == "__main__":
    unittest.main()
