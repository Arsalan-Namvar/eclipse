"""Run actual backend consumers with isolated state, applications and no network."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).parents[1]
spec = importlib.util.spec_from_file_location("backend_fixtures", ROOT / "tests/test_upstream_backends.py")
fixtures = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fixtures)


class BackendConsumers(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_launcher_weather_and_lyrics_consume_fixed_reports(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            config = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", config)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/backend_services.qml", config / "backend_services.qml")
            applications = base / "data/applications"
            applications.mkdir(parents=True)
            (applications / "fixture.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Old\nName=Eclipse Fixture\nExec=old\nExec=fixture --new\n")
            # The service queries once at initialization; keep that request offline.
            binary = base / "bin"
            binary.mkdir()
            curl = binary / "curl"
            curl.write_text("#!/bin/sh\nexit 1\n")
            curl.chmod(0o755)
            with patch.object(fixtures.weather, "fetch", return_value=fixtures.weather_fixture()):
                weather = fixtures.weather.report("Fixture City")
            with patch.dict(os.environ, {"XDG_STATE_HOME": temp}), \
                    patch.object(fixtures.lyrics, "lookup", return_value={"syncedLyrics": "[00:01]First line"}):
                lyrics = fixtures.lyrics.report("Artist", "Song", "", 180)
            (config / "backend-reports.json").write_text(json.dumps({"weather": weather, "lyrics": lyrics}))
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       XDG_DATA_DIRS=str(base / "empty"), XDG_RUNTIME_DIR=str(runtime),
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(config / "backend_services.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=15)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("BACKEND_SERVICES_PASSED", output)


if __name__ == "__main__":
    unittest.main()
