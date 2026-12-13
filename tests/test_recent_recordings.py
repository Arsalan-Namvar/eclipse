"""Exercise the real recorder service and detail with disposable capture tools."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from urllib.parse import unquote, urlparse

ROOT = Path(__file__).parents[1]


class RecentRecordings(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_browser_and_watched_directory(self):
        self.run_browser(False)

    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_existing_recordings_at_startup(self):
        self.run_browser(True)

    def run_browser(self, existing):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/recent_recordings.qml", shell / "recent_recordings.qml")
            folder = base / "Videos with spaces" / "Recordings"
            if existing:
                folder.mkdir(parents=True)
                (folder / "2026-01-06-120000.mp4").write_bytes(b"x" * 6144)
            binary = base / "bin"
            binary.mkdir()
            log = base / "opened.jsonl"
            helper = binary / "recording-fixture"
            helper.write_text('''#!/usr/bin/env python3
import json, os, sys, time
from pathlib import Path
folder = Path(os.environ["FIXTURE_FOLDER"])
log = Path(os.environ["FIXTURE_OPENED"])
name = Path(sys.argv[0]).name
if name == "xdg-user-dir":
    print(os.environ.get("FIXTURE_XDG_VIDEOS", str(folder)))
elif name == "xdg-open":
    with log.open("a") as out:
        out.write(json.dumps({"argument": sys.argv[1], "exists": folder.is_dir()}) + "\\n")
elif name in ("wl-screenrec", "wf-recorder"):
    raise SystemExit("The regression must never start an encoder")
elif name == "pactl":
    raise SystemExit(1)
elif name == "hyprctl":
    print("[]" if sys.argv[1] in ("clients", "workspaces", "monitors", "binds") else "{}")
else:
    command = sys.argv[1]
    if command == "populate":
        for attempt in range(100):
            if folder.is_dir():
                break
            time.sleep(0.01)
        else:
            raise SystemExit("Folder action did not create its destination")
        for day in range(1, 7):
            suffix = "_impasto" if day % 2 else ""
            path = folder / f"2026-01-{day:02d}-120000{suffix}.mp4"
            path.write_bytes(b"x" * (day * 1024))
            os.utime(path, (1767268800 + (day - 1) * 86400,) * 2)
        (folder / "ignore.txt").write_text("not a recording")
        (folder / "2026-01-09-120000.mp4").mkdir()
    elif command == "create":
        path = folder / "2026-01-07-120000_impasto.mp4"
        path.write_bytes(b"x" * 7168)
        os.utime(path, (1767787200,) * 2)
    elif command == "remove":
        (folder / "2026-01-07-120000_impasto.mp4").unlink()
    elif command == "grow":
        path = folder / "2026-01-06-120000.mp4"
        path.write_bytes(b"x" * 9216)
        os.utime(path, (1767700800,) * 2)
    elif command == "clear":
        for path in folder.glob("*.mp4"):
            if path.is_file():
                path.unlink()
    print("ready")
''')
            helper.chmod(0o755)
            for name in ("xdg-user-dir", "xdg-open", "wl-screenrec", "wf-recorder", "pactl", "hyprctl"):
                (binary / name).symlink_to(helper)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            display = os.environ["WAYLAND_DISPLAY"]
            if not os.path.isabs(display):
                (runtime / display).symlink_to(Path(os.environ["XDG_RUNTIME_DIR"]) / display)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_RUNTIME_DIR=str(runtime),
                       QT_QPA_PLATFORM="wayland", LANG="C.UTF-8", TZ="UTC",
                       FIXTURE_FOLDER=str(folder), FIXTURE_OPENED=str(log), FIXTURE_EXISTING="1" if existing else "0",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "IMPASTO_RECORDINGS"):
                env.pop(key, None)
            if existing:
                # The desktop's capture override can differ from SSH's XDG
                # directory. Probe and browser must share the shell's choice.
                env["IMPASTO_RECORDINGS"] = str(folder)
                env["FIXTURE_XDG_VIDEOS"] = str(base / "Other XDG videos")
            try:
                result = subprocess.run(
                    ["dbus-run-session", "--", "qs", "-p", str(shell / "recent_recordings.qml"), "--no-color"],
                    env=env, capture_output=True, text=True, timeout=20)
            except subprocess.TimeoutExpired as error:
                self.fail(f"QML regression timed out: {error.stdout!r}\n{error.stderr!r}")
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("RECENT_RECORDINGS_PASSED", output)
            if existing:
                return
            opened = [json.loads(line) for line in log.read_text().splitlines()]
            self.assertEqual(len(opened), 2, opened)
            self.assertEqual(opened[0], {"argument": str(folder), "exists": True})
            argument = opened[1]["argument"]
            path = unquote(urlparse(argument).path) if argument.startswith("file:") else argument
            self.assertEqual(path, str(folder / "2026-01-06-120000.mp4"))


if __name__ == "__main__":
    unittest.main()
