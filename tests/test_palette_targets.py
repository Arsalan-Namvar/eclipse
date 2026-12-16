"""Per-application opt-outs leave files alone and setup retries unapplied work."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).parents[1]
SCRIPTS = ROOT / "home/.config/quickshell/scripts"
with patch.object(sys, "path", [str(SCRIPTS), *sys.path]):
    spec = importlib.util.spec_from_file_location("palette_targets", SCRIPTS / "theme_manager.py")
    theme = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(theme)

PALETTE = dict(background="#161821", surface="#24283b", text="#e0e6f0", textMuted="#a0a6b0",
               accent="#7aa2f7", accentText="#111111", red="#f7768e", green="#9ece6a",
               yellow="#e0af68", blue="#7aa2f7", border="#34384b", accentHover="#8ab2ff")


class PaletteTargets(unittest.TestCase):
    def test_defaults_and_live_snapshot_override_unwritten_settings(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "settings.json"
            with patch.object(theme, "SHELL_SETTINGS_FILE", str(path)), patch.dict(os.environ, {}, clear=True):
                for value in ({}, {"themeTargets": None}, {"themeTargets": "invalid"}):
                    path.write_text(json.dumps(value))
                    self.assertTrue(theme.target_enabled("terminal"))
                path.write_text('{"themeTargets": []}')
                self.assertFalse(theme.target_enabled("terminal"))
                with patch.dict(os.environ, {"IMPASTO_THEME_SETTINGS": '{"themeTargets":["terminal"],"fontMono":"New Font"}'}):
                    self.assertTrue(theme.target_enabled("terminal"))
                    self.assertFalse(theme.target_enabled("strata"))
                    self.assertEqual(theme.theme_settings()["fontMono"], "New Font")

    def test_all_retained_writers_and_separate_folder_icon_target(self):
        with tempfile.TemporaryDirectory() as temp, patch.object(theme, "STATE_DIR", temp), \
                patch.object(theme, "APP_PALETTE_FILE", str(Path(temp) / "palette.json")), \
                patch.object(theme, "push_app_settings"):
            calls = []
            registry = tuple((target, lambda colors, target=target: calls.append(target))
                             for target, _ in theme.PALETTE_WRITERS)
            with patch.object(theme, "PALETTE_WRITERS", registry):
                theme.push_palette(PALETTE, {})
                self.assertEqual(calls, [target for target, _ in registry])
                for enabled in ([], ["gtk"], ["nautilus"], ["omp", "strata", "telegram"]):
                    calls.clear()
                    theme.push_palette(PALETTE, {"themeTargets": enabled})
                    self.assertEqual(calls, [target for target, _ in registry if target in enabled])

    def test_disabled_native_font_and_background_files_are_untouched(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            config, state = root / "config", root / "state"
            state.mkdir()
            strata = config / "strata"
            strata.mkdir(parents=True)
            css = strata / "style.css"
            css.write_text("/* personal rules */")
            for name in ("kitty-ground.conf", "file-manager-ground.json", "kitty-font.conf", "kitty-palette.conf"):
                (state / name).write_text("personal")
            writers = (("terminal", theme.push_terminal_palette), ("strata", theme.write_strata_theme))
            with patch.object(theme, "STATE_DIR", str(state)), patch.object(theme, "XDG_CONFIG_HOME", str(config)), \
                    patch.object(theme, "APP_PALETTE_FILE", str(state / "app-palette.json")), \
                    patch.object(theme, "TERMINAL_FONT_FILE", str(state / "kitty-font.conf")), \
                    patch.object(theme, "TERMINAL_PALETTE_FILE", str(state / "kitty-palette.conf")), \
                    patch.object(theme, "PALETTE_WRITERS", writers), patch.object(theme.shutil, "which", return_value=None):
                theme.push_palette(PALETTE, {"themeTargets": [], "fontMono": "Disabled Font"})
                self.assertEqual(css.read_text(), "/* personal rules */")
                for name in ("kitty-ground.conf", "file-manager-ground.json", "kitty-font.conf", "kitty-palette.conf"):
                    self.assertEqual((state / name).read_text(), "personal")
                latest = dict(PALETTE, accent="#ea9944")
                theme.push_palette(latest, {"themeTargets": None, "fontMono": "Current Font"})
                self.assertIn("font_family Current Font", (state / "kitty-font.conf").read_text())
                self.assertEqual((state / "kitty-palette.conf").read_text(), theme.build_terminal_palette(latest))
                self.assertIn("personal rules", css.read_text())
                self.assertIn("Eclipse material begin", css.read_text())
                self.assertFalse((state / "kitty-ground.conf").exists())
                self.assertFalse((state / "file-manager-ground.json").exists())
                self.assertEqual(json.loads((state / "app-palette.json").read_text()), latest)

    def test_explicit_disabled_commands_skip_without_calling_writer(self):
        for action, writer in (("prepare-telegram", "prepare_telegram_theme"),
                               ("prepare-strata", "prepare_strata_theme"),
                               ("push-terminal-font", "push_terminal_font"),
                               ("prepare-app-backgrounds", "prepare_app_backgrounds")):
            with self.subTest(action=action), patch.dict(os.environ, {"IMPASTO_THEME_SETTINGS": '{"themeTargets":[]}'}), \
                    patch.object(sys, "argv", ["theme_manager.py", action, "Private Font"]), \
                    patch.object(theme, writer) as write:
                with self.assertRaises(SystemExit) as result:
                    theme.main()
                self.assertEqual(result.exception.code, 3)
                write.assert_not_called()

    def test_settings_change_mid_push_cannot_mix_target_and_font_snapshots(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "settings.json"
            path.write_text('{"themeTargets":["terminal"],"fontMono":"Captured Font"}')
            def change_settings(colors):
                path.write_text('{"themeTargets":["strata"],"fontMono":"Later Font"}')
            registry = (("terminal", change_settings), ("strata", lambda colors: self.fail("Mixed target snapshots")))
            with patch.dict(os.environ, {}, clear=True), patch.object(theme, "STATE_DIR", temp), \
                    patch.object(theme, "SHELL_SETTINGS_FILE", str(path)), \
                    patch.object(theme, "APP_PALETTE_FILE", str(Path(temp) / "palette.json")), \
                    patch.object(theme, "PALETTE_WRITERS", registry), \
                    patch.object(theme, "push_terminal_font") as font, \
                    patch.object(theme, "prepare_app_backgrounds") as backgrounds:
                theme.push_palette(PALETTE)
                font.assert_called_once_with("Captured Font")
                self.assertEqual(backgrounds.call_args.args[0],
                                 {"themeTargets": ["terminal"], "fontMono": "Captured Font"})

    def test_explicit_enabled_commands_call_writer_and_succeed(self):
        for action, writer in (("prepare-telegram", "prepare_telegram_theme"),
                               ("prepare-strata", "prepare_strata_theme")):
            with self.subTest(action=action), patch.dict(os.environ, {"IMPASTO_THEME_SETTINGS": '{"themeTargets":null}'}), \
                    patch.object(sys, "argv", ["theme_manager.py", action]), \
                    patch.object(theme, writer, return_value=True) as write:
                with self.assertRaises(SystemExit) as result:
                    theme.main()
                self.assertEqual(result.exception.code, 0)
                write.assert_called_once_with()

    def test_explicit_writer_failure_does_not_report_success(self):
        for action, writer in (("prepare-strata", "prepare_strata_theme"),
                               ("prepare-telegram", "prepare_telegram_theme")):
            with self.subTest(action=action), patch.dict(os.environ, {"IMPASTO_THEME_SETTINGS": '{"themeTargets":null}'}), \
                    patch.object(sys, "argv", ["theme_manager.py", action]), patch.object(theme, writer, return_value=False):
                with self.assertRaises(SystemExit) as result:
                    theme.main()
                self.assertEqual(result.exception.code, 1)


class PaletteUpdates(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell required")
    def test_running_push_coalesces_palette_targets_and_font(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            services, scripts, tokens = base / "services", base / "scripts", base / "theme"
            services.mkdir()
            scripts.mkdir()
            tokens.mkdir()
            shutil.copyfile(ROOT / "home/.config/quickshell/services/ThemeService.qml", services / "ThemeService.qml")
            (services / "qmldir").write_text("singleton ThemeService 1.0 ThemeService.qml\nsingleton SettingsService 1.0 SettingsService.qml\n")
            (services / "SettingsService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool arrived: false
    property var themeTargets: null
    property string fontMono: "Old Font"
}
''')
            (tokens / "qmldir").write_text("singleton Theme 1.0 Theme.qml\nsingleton Palettes 1.0 Palettes.qml\n")
            (tokens / "Theme.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property string activeId: "adaptive"
    function apply(colors, name) {}
}
''')
            (tokens / "Palettes.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    readonly property var list: []
    function byId(id) { return null }
}
''')
            helper = scripts / "theme_manager.py"
            helper.write_text('''#!/usr/bin/env python3
import json, os, pathlib, sys, time
root = pathlib.Path(__file__).parents[1]
action = sys.argv[1]
if action in ("get-state", "extract-colors"):
    print("null")
elif action in ("push-terminal-palette", "push-app-settings"):
    path = root / "reports.json"
    records = json.loads(path.read_text()) if path.exists() else []
    records.append({"action": action, "settings": json.loads(os.environ["IMPASTO_THEME_SETTINGS"]),
                    "colors": json.loads(sys.argv[2]) if len(sys.argv) > 2 else None})
    path.write_text(json.dumps(records))
    if len(records) == 1:
        until = time.monotonic() + 4
        while not (root / "release").exists() and time.monotonic() < until:
            time.sleep(0.01)
''')
            helper.chmod(0o755)
            shutil.copyfile(ROOT / "tests/palette_updates.qml", base / "palette_updates.qml")
            (base / "reports.json").write_text("[]")
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       XDG_RUNTIME_DIR=str(runtime), XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"))
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(base / "palette_updates.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("PALETTE_UPDATES_PASSED", output)
            self.assertNotIn("ReferenceError", output)
            self.assertNotIn("TypeError", output)


class SetupPaletteTargets(unittest.TestCase):
    def test_strata_portal_still_works_with_palette_disabled(self):
        source = (ROOT / "setup").read_text()
        # Source only function definitions, never setup's deployment dispatcher.
        functions = source[source.index("refuse() {"):source.index("# Register the deployed package")]
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            binary = base / "bin"
            binary.mkdir()
            for name in ("strata", "xdg-mime"):
                path = binary / name
                path.write_text('#!/bin/sh\nprintf "%s\\n" "$0 $*" >> "$CALLS"\n')
                path.chmod(0o755)
            manager = base / "manager.py"
            manager.write_text('import os, sys\nopen(os.environ["CALLS"], "a").write(sys.argv[1] + "\\n")\nsys.exit(int(os.environ["WRITER_STATUS"]))\n')
            # app_integrations is isolated too; success here is not a real install.
            integrations = base / "home/.config/quickshell/scripts/app_integrations.py"
            integrations.parent.mkdir(parents=True)
            integrations.write_text('pass\n')
            harness = '''set -euo pipefail
REPO=$FIXTURE
STATE=$XDG_STATE_HOME/impasto
APPLIED=$STATE/applied
THEME_MANAGER=$FIXTURE/manager.py
APP_STATE=$XDG_STATE_HOME/quickshell
DRY=0
SOFT=strata
section() { :; }
say() { :; }
act() { "$@"; }
optional_off() { return 0; }
strata_portal_ready() { [[ $PORTAL_READY == 1 ]]; }
''' + functions + '''
verb_strata
'''
            calls = base / "calls"
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       FIXTURE=temp, CALLS=str(calls), PATH=str(binary) + os.pathsep + os.environ["PATH"])
            stamp = base / "state/impasto/applied/strata"
            for writer, ready, success in ((1, 1, False), (3, 0, False), (3, 1, True)):
                with self.subTest(writer=writer, ready=ready):
                    result = subprocess.run(["bash", "-c", harness],
                                            env=dict(env, WRITER_STATUS=str(writer), PORTAL_READY=str(ready)),
                                            capture_output=True, text=True, timeout=5)
                    self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
                    self.assertEqual(stamp.exists(), success)
            self.assertEqual(sum("--install-portal" in line for line in calls.read_text().splitlines()), 2)

    def test_spotify_skip_never_patches_or_stamps(self):
        source = (ROOT / "setup").read_text()
        functions = source[source.index("refuse() {"):source.index("# Register the deployed package")]
        with tempfile.TemporaryDirectory() as temp:
            result = subprocess.run(["bash", "-c", 'set -euo pipefail\n' + functions + '''
SOFT=spotify
section() { :; }
say() { :; }
palette_target() { return 3; }
act() { echo unexpected-write; return 1; }
stamp() { echo unexpected-stamp; }
verb_spotify
'''], env=dict(os.environ, HOME=temp), capture_output=True, text=True, timeout=5)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout, "")


if __name__ == "__main__":
    unittest.main()
