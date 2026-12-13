"""Playback amplification and real slider/wheel boundaries, without audio hardware."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class AudioLimits(unittest.TestCase):
    def test_playback_capture_and_slider_limits(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/audio_limits.qml", shell / "audio_limits.qml")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text('{"language":"en"}')
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\necho "[]"\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p",
                                     str(shell / "audio_limits.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("AUDIO_LIMITS_PASSED", output)
            self.assertNotIn("TypeError", output)
            self.assertNotIn("Binding loop", output)


if __name__ == "__main__":
    unittest.main()
