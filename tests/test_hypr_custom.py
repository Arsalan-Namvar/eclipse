"""Run the shipped entrypoint against isolated module and override files."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]
MODULES = ["monitors", "autostart", "env", "look", "animations", "input", "keybinds", "windowrules"]

class HyprCustom(unittest.TestCase):
    @unittest.skipUnless(shutil.which("lua"), "Lua is required")
    def test_absent_and_present_overrides(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            (base / "modules").mkdir()
            for name in MODULES:
                (base / "modules" / (name + ".lua")).write_text(
                    'table.insert(order, "' + name + '"); value = "' + name + '"\n')
            entry = ROOT / "home/.config/hypr/hyprland.lua"
            def run(expected, final):
                script = 'order = {}; dofile(' + repr(str(entry)) + ')\n'
                script += 'assert(table.concat(order, ",") == "' + ','.join(expected) + '")\n'
                script += 'assert(value == "' + final + '")\n'
                result = subprocess.run(["lua", "-e", script], cwd=base, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            run(MODULES, "windowrules")
            (base / "custom").mkdir()
            for name in ("input", "windowrules"):
                (base / "custom" / (name + ".lua")).write_text(
                    'assert(value == "' + name + '"); table.insert(order, "custom-' + name + '"); value = "custom-' + name + '"\n')
            expected = []
            for name in MODULES:
                expected.append(name)
                if name in ("input", "windowrules"):
                    expected.append("custom-" + name)
            run(expected, "custom-windowrules")
            (base / "custom/input.lua").unlink()
            (base / "custom/windowrules.lua").unlink()
            run(MODULES, "windowrules")

if __name__ == "__main__":
    unittest.main()
