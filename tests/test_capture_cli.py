"""Exercise capture routing through the actual impasto command."""
import json
import os
import shutil
from pathlib import Path
import subprocess
import tempfile
import unittest
import sys

ROOT = Path(__file__).parents[1]
CLI = ROOT / "home/.local/bin/impasto"
HELPER = '''#!/usr/bin/env python3
import json
import sys
if sys.argv[1] == "grab":
    print(json.dumps({"path": "/tmp/fixture-shot.png"}))
else:
    print(json.dumps({"path": __file__, "text": __file__, "copied": False}))
'''


class CaptureConfig(unittest.TestCase):
    def test_screen_and_text_use_selected_configuration(self):
        for custom_root in (False, True):
            for name in (None, "", "eclipse", "named shell"):
                with self.subTest(custom_root=custom_root, name=name), tempfile.TemporaryDirectory() as temp:
                    base = Path(temp)
                    config = base / ("custom config" if custom_root else ".config")
                    selected = config / "quickshell" / (name or "") / "scripts/capture.py"
                    selected.parent.mkdir(parents=True)
                    selected.write_text(HELPER)
                    selected.chmod(0o755)
                    binary = base / "bin"
                    binary.mkdir()
                    hyprctl = binary / "hyprctl"
                    hyprctl.write_text('#!/bin/sh\nprintf \'{"monitor":"fixture"}\\n\'\n')
                    hyprctl.chmod(0o755)
                    qs = binary / "qs"
                    qs.write_text('#!/bin/sh\necho "no running instances" >&2\nexit 1\n')
                    qs.chmod(0o755)
                    env = dict(os.environ, HOME=temp, PATH=str(binary) + os.pathsep + os.environ["PATH"])
                    env.pop("XDG_CONFIG_HOME", None)
                    env.pop("QS_CONFIG_NAME", None)
                    if custom_root:
                        env["XDG_CONFIG_HOME"] = str(config)
                    if name is not None:
                        env["QS_CONFIG_NAME"] = name
                    for kind, field in (("screen", "path"), ("text", "text")):
                        result = subprocess.run([str(CLI), "capture", kind], env=env,
                                                capture_output=True, text=True, timeout=5)
                        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                        self.assertEqual(json.loads(result.stdout)[field], str(selected))

    def test_direct_capture_names_follow_live_setting_and_standalone_override(self):
        cases = ((True, "", None, ""), (True, "_impasto", None, "_impasto"),
                 (False, "", None, "_impasto"), (False, "", "", ""),
                 (True, "_impasto", "", ""), (False, "", "_impasto", "_impasto"))
        for running, live_suffix, override, expected in cases:
            with self.subTest(running=running, live_suffix=live_suffix, override=override), tempfile.TemporaryDirectory() as temp:
                base = Path(temp)
                script = base / ".config/quickshell/scripts/capture.py"
                script.parent.mkdir(parents=True)
                shutil.copyfile(ROOT / "home/.config/quickshell/scripts/capture.py", script)
                script.chmod(0o755)
                binary = base / "bin"
                binary.mkdir()
                (binary / "python3").symlink_to(sys.executable)
                fixtures = {
                    "hyprctl": '#!/bin/sh\nprintf \'{"monitor":"fixture"}\\n\'\n',
                    "grim": '#!/usr/bin/env python3\nimport pathlib, sys\npathlib.Path(sys.argv[-1]).write_bytes(b"fixture screenshot")\n',
                    "wl-copy": '#!/usr/bin/env python3\nimport sys\nsys.stdin.buffer.read()\n',
                    "qs": ('#!/bin/sh\nprintf \'%s\\n\' ' + "'" + json.dumps({"ok": True, "suffix": live_suffix}) + "'\n")
                          if running else '#!/bin/sh\necho "no running instances" >&2\nexit 1\n',
                }
                for name, content in fixtures.items():
                    executable = binary / name
                    executable.write_text(content)
                    executable.chmod(0o755)
                folder = base / "saved captures"
                env = dict(os.environ, HOME=temp, PATH=str(binary), XDG_CONFIG_HOME=str(base / ".config"),
                           QS_CONFIG_NAME="", XDG_RUNTIME_DIR=temp, IMPASTO_CAPTURES=str(folder))
                env.pop("IMPASTO_CAPTURE_SUFFIX", None)
                if override is not None:
                    env["IMPASTO_CAPTURE_SUFFIX"] = override
                result = subprocess.run([sys.executable, str(CLI), "capture", "screen"], env=env,
                                        capture_output=True, text=True, timeout=5)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                saved = Path(json.loads(result.stdout)["path"])
                self.assertEqual(saved.parent, folder)
                self.assertRegex(saved.name, r"^\d{4}-\d{2}-\d{2}-\d{6}" + expected + r"\.png$")
                self.assertEqual(saved.read_bytes(), b"fixture screenshot")

    def test_missing_named_script_does_not_use_default(self):
        with tempfile.TemporaryDirectory() as temp:
            config = Path(temp)
            default = config / "quickshell/scripts/capture.py"
            default.parent.mkdir(parents=True)
            default.write_text(HELPER)
            default.chmod(0o755)
            env = dict(os.environ, XDG_CONFIG_HOME=temp, QS_CONFIG_NAME="missing")
            for kind in ("screen", "text"):
                result = subprocess.run([str(CLI), "capture", kind], env=env,
                                        capture_output=True, text=True, timeout=5)
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertEqual(json.loads(result.stdout), {"error": "the shell's capture script is missing"})


if __name__ == "__main__":
    unittest.main()
