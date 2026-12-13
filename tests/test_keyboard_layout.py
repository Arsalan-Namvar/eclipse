"""Exercise the production keyboard service, processes, card and layout editor."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]

HYPRCTL = '''#!/usr/bin/env python3
import json, os, pathlib, sys, time
home = pathlib.Path(os.environ["HOME"])
args = sys.argv[1:]
with (home / "keyboard-calls.jsonl").open("a") as log:
    log.write(json.dumps(args) + "\\n")
if args == ["devices", "-j"]:
    text = (home / "keyboard-report.json").read_text()
    try:
        report = json.loads(text)
    except ValueError:
        print(text)
        sys.exit(0)
    time.sleep(report.get("delay", 0))
    if report.get("readError"):
        sys.exit(1)
    print(text)
elif args and args[0] == "switchxkblayout":
    report = json.loads((home / "keyboard-report.json").read_text())
    if report.get("switchExit"):
        sys.exit(1)
    if report.get("switchError"):
        print("device not found")
        sys.exit(0)
    assert len(args) == 3
    main = next(device for device in report["keyboards"] if device.get("main"))
    assert args[1] == main["name"]
    index = int(args[2])
    assert 0 <= index < len(main["layout"].split(","))
    main["active_layout_index"] = index
    main["active_keymap"] = ["English (US)", "English (US, intl., with dead keys)", "Persian (Windows)"][index]
    (home / "keyboard-report.json").write_text(json.dumps(report))
    print("ok")
elif args and args[0] in ("clients", "workspaces", "monitors", "binds"):
    print("[]")
else:
    print("{}")
'''

UDEVADM = '''#!/usr/bin/env python3
import os, pathlib, time
path = pathlib.Path(os.environ["HOME"]) / "keyboard-hotplug"
while not path.exists():
    time.sleep(0.02)
print("KERNEL[1.0] add /devices/fixture/input/input99 (input)", flush=True)
time.sleep(30)
'''


class KeyboardLayoutQml(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and shutil.which("dbus-run-session"),
                         "Quickshell and private D-Bus required")
    def test_production_keyboard_module(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/keyboard_layout.qml", shell / "keyboard_layout.qml")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"language": "en"}))
            (base / "keyboard-report.json").write_text('{"keyboards": []}')
            (base / "keyboard-calls.jsonl").touch()
            binary = base / "bin"
            binary.mkdir()
            for name, source in (("hyprctl", HYPRCTL), ("udevadm", UDEVADM)):
                helper = binary / name
                helper.write_text(source)
                helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_RUNTIME_DIR="/run/user/1000",
                       WAYLAND_DISPLAY="wayland-1", QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(
                ["dbus-run-session", "--", "qs", "-p", str(shell / "keyboard_layout.qml"), "--no-color"],
                env=env, capture_output=True, text=True, timeout=14)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("KEYBOARD_LAYOUT_PASSED", output)
            self.assertNotIn("FAIL!", output)
            self.assertNotIn("Binding loop", output)


if __name__ == "__main__":
    unittest.main()
