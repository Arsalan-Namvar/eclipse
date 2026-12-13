"""Exercise tray visibility with real StatusNotifierItems and the Settings UI."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
ITEM_ID = "eclipse-tray-fixture"


def run_fixture():
    import dbus
    import dbus.service
    from dbus.mainloop.glib import DBusGMainLoop
    from gi.repository import GLib

    DBusGMainLoop(set_as_default=True)
    interface = "org.kde.StatusNotifierItem"
    address = os.environ["DBUS_SESSION_BUS_ADDRESS"]

    class Item(dbus.service.Object):
        def __init__(self, identity, status, number):
            self.bus = dbus.bus.BusConnection(address)
            self.name = dbus.service.BusName(
                f"org.kde.StatusNotifierItem-{os.getpid()}-{number}", self.bus)
            self.identity = identity
            self.status = status
            self.title = "Fixture title"
            self.tooltip = "Eclipse tray fixture"
            super().__init__(self.bus, "/StatusNotifierItem")

        @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="ss", out_signature="v")
        def Get(self, requested, name):
            return self.GetAll(requested)[name]

        @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="s", out_signature="a{sv}")
        def GetAll(self, requested):
            if requested != interface:
                return {}
            return {
                "Category": "ApplicationStatus", "Id": self.identity,
                "Title": self.title, "Status": self.status, "WindowId": dbus.UInt32(0),
                "IconName": "audio-volume-high", "IconPixmap": dbus.Array([], signature="(iiay)"),
                "OverlayIconName": "", "OverlayIconPixmap": dbus.Array([], signature="(iiay)"),
                "AttentionIconName": "", "AttentionIconPixmap": dbus.Array([], signature="(iiay)"),
                "AttentionMovieName": "", "ItemIsMenu": False,
                "Menu": dbus.ObjectPath("/NO_DBUSMENU"),
                "ToolTip": dbus.Struct(("audio-volume-high", dbus.Array([], signature="(iiay)"),
                                       self.tooltip, "Visibility regression fixture"), signature="sa(iiay)ss"),
            }

        @dbus.service.signal(interface, signature="s")
        def NewStatus(self, status):
            pass

        @dbus.service.signal(interface, signature="")
        def NewTitle(self):
            pass

        @dbus.service.signal(interface, signature="")
        def NewToolTip(self):
            pass

        def close(self):
            self.remove_from_connection()
            self.bus.close()

    class Fixture(dbus.service.Object):
        def __init__(self):
            self.bus = dbus.bus.BusConnection(address)
            self.name = dbus.service.BusName("org.eclipse.TrayFixture", self.bus)
            super().__init__(self.bus, "/Fixture")
            self.active = Item(ITEM_ID, "Active", 1)
            self.passive = Item("eclipse-passive-fixture", "Passive", 2)
            self.registered = set()
            GLib.timeout_add(40, self.register_items)

        def register_items(self):
            try:
                owner = str(self.bus.get_name_owner("org.kde.StatusNotifierWatcher"))
                watcher = dbus.Interface(self.bus.get_object(
                    "org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher"),
                    "org.kde.StatusNotifierWatcher")
                for item in (self.active, self.passive):
                    if item is not None:
                        key = (owner, item.name.get_name())
                        if key not in self.registered:
                            watcher.RegisterStatusNotifierItem(item.name.get_name())
                            self.registered.add(key)
            except dbus.DBusException:
                pass  # The shell owns the watcher and may not have started yet.
            return True

        @dbus.service.method("org.eclipse.TrayFixture", in_signature="s", out_signature="")
        def SetStatus(self, status):
            self.active.status = str(status)
            self.active.NewStatus(status)

        @dbus.service.method("org.eclipse.TrayFixture", in_signature="ss", out_signature="")
        def SetLabels(self, tooltip, title):
            self.active.tooltip = str(tooltip)
            self.active.title = str(title)
            self.active.NewTitle()
            self.active.NewToolTip()

        @dbus.service.method("org.eclipse.TrayFixture", in_signature="", out_signature="")
        def Unregister(self):
            self.active.close()
            self.active = None

        @dbus.service.method("org.eclipse.TrayFixture", in_signature="", out_signature="")
        def Register(self):
            self.active = Item(ITEM_ID, "Active", 1)
            self.registered.clear()

    fixture = Fixture()
    print("TRAY_FIXTURE_READY", flush=True)
    GLib.MainLoop().run()


def run_session(base):
    shell = base / "quickshell"
    fixture = subprocess.Popen([sys.executable, __file__, "--fixture"],
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    try:
        if fixture.stdout.readline().strip() != "TRAY_FIXTURE_READY":
            raise AssertionError(fixture.stderr.read())
        for mode, expected in (("exercise", [ITEM_ID]), ("restore", []), ("visible", [])):
            env = dict(os.environ, TRAY_TEST_MODE=mode)
            result = subprocess.run(["qs", "-p", str(shell / "tray_visibility.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=16)
            output = result.stdout + result.stderr
            print(output, flush=True)
            if result.returncode or f"TRAY_VISIBILITY_PASSED {mode}" not in output:
                raise AssertionError(f"Tray visibility {mode} failed ({result.returncode})")
            saved = json.loads((base / "state/quickshell/settings.json").read_text())
            if saved["trayHidden"] != expected:
                raise AssertionError(f"Preference was not persisted after {mode}: {saved['trayHidden']}")
            if saved["captureNames"] != "time" or saved["weatherUnits"] != "u":
                raise AssertionError("Tray edits lost existing capture/weather preferences")
            if fixture.poll() is not None:
                raise AssertionError("Hiding the icon terminated its application")
    finally:
        fixture.terminate()
        fixture.communicate(timeout=3)


class TrayVisibility(unittest.TestCase):
    @unittest.skipUnless(all(shutil.which(command) for command in ("qs", "dbus-run-session", "gdbus")),
                         "Quickshell and DBus tools are required")
    @unittest.skipUnless(importlib.util.find_spec("dbus") and importlib.util.find_spec("gi"),
                         "python-dbus and python-gobject are required")
    def test_visibility_lifecycle_and_saved_preference(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/tray_visibility.qml", shell / "tray_visibility.qml")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            # Missing trayHidden must default to showing applications, while
            # settings introduced by earlier imports must survive every write.
            (state / "settings.json").write_text(json.dumps({"captureNames": "time", "weatherUnits": "u"}))
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_RUNTIME_DIR=str(runtime),
                       QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", sys.executable, __file__, "--session", temp],
                                    env=env, capture_output=True, text=True, timeout=55)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--fixture":
        run_fixture()
    elif len(sys.argv) > 1 and sys.argv[1] == "--session":
        run_session(Path(sys.argv[2]))
    else:
        unittest.main()
