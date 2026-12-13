"""Exercise the real power service and QML controls without changing hardware."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class PowerProfiles(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_profiles_and_controls(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/power_profiles.qml", shell / "power_profiles.qml")
            # Replace only the imported transport, retaining all production
            # service logic and UI. Never connect to the real power daemon.
            service = shell / "services/SystemService.qml"
            service.write_text(service.read_text().replace(
                "import Quickshell.Services.UPower", 'import "../powerfixture"'))
            fixture = shell / "powerfixture"
            fixture.mkdir()
            (fixture / "qmldir").write_text(
                "singleton PowerProfiles 1.0 PowerProfiles.qml\n"
                "singleton PowerProfile 1.0 PowerProfile.qml\n")
            (fixture / "PowerProfile.qml").write_text('''pragma Singleton
import QtQuick
QtObject { enum Profile { PowerSaver, Balanced, Performance } }
''')
            (fixture / "PowerProfiles.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool hasPerformanceProfile: true
    property int profile: PowerProfile.Balanced
}
''')
            (shell / "services/BatteryService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property int percent: 73
    property bool charging: false
    property bool full: false
    property bool low: false
    property color tint: "green"
    property string icon: "B"
    property string estimate: "2 h left"
    property string stateWord: "On battery"
    property real watts: 5
    property real energy: 30
    property real energyCapacity: 40
    property bool healthKnown: true
    property int health: 90
}
''')
            (shell / "scripts/system.py").write_text(
                '#!/usr/bin/env python3\nprint(\'{"wifi":null,"bluetooth":null,"powerProfile":"balanced"}\')\n')
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(
                ["dbus-run-session", "--", "qs", "-p", str(shell / "power_profiles.qml"), "--no-color"],
                env=env, capture_output=True, text=True, timeout=15)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("POWER_PROFILES_PASSED", output)


if __name__ == "__main__":
    unittest.main()
