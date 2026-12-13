"""Wide player behavior against isolated, real MPRIS D-Bus players."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


def fixture():
    import dbus
    import dbus.service
    from dbus.mainloop.glib import DBusGMainLoop
    from gi.repository import GLib

    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    interface = "org.mpris.MediaPlayer2.Player"

    class Player(dbus.service.Object):
        def __init__(self, number, status, connection):
            self.name = dbus.service.BusName(f"org.mpris.MediaPlayer2.eclipse{number}", connection)
            self.number, self.status, self.position = number, status, 10000000
            super().__init__(connection, "/org/mpris/MediaPlayer2")

        @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="ss", out_signature="v")
        def Get(self, requested, key):
            return self.GetAll(requested)[key]

        @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="s", out_signature="a{sv}")
        def GetAll(self, requested):
            if requested == "org.mpris.MediaPlayer2":
                return {"Identity": f"Eclipse fixture {self.number}", "CanQuit": False,
                        "CanRaise": False, "HasTrackList": False, "SupportedUriSchemes": dbus.Array([], signature="s"),
                        "SupportedMimeTypes": dbus.Array([], signature="s")}
            return {"PlaybackStatus": self.status, "LoopStatus": "None", "Rate": 1.0,
                    "Shuffle": False, "Volume": 1.0, "Position": dbus.Int64(self.position),
                    "MinimumRate": 1.0, "MaximumRate": 1.0,
                    "CanGoNext": True, "CanGoPrevious": True, "CanPlay": True,
                    "CanPause": True, "CanSeek": True, "CanControl": True,
                    "Metadata": dbus.Dictionary({"mpris:trackid": dbus.ObjectPath("/track/fixture"),
                        "mpris:length": dbus.Int64(120000000), "xesam:title": f"Fixture track {self.number}",
                        "xesam:artist": dbus.Array(["Eclipse"], signature="s")}, signature="sv")}

        @dbus.service.signal("org.freedesktop.DBus.Properties", signature="sa{sv}as")
        def PropertiesChanged(self, requested, changed, invalidated):
            pass

        @dbus.service.signal(interface, signature="x")
        def Seeked(self, position):
            pass

        @dbus.service.method(interface, in_signature="", out_signature="")
        def PlayPause(self):
            self.status = "Paused" if self.status == "Playing" else "Playing"
            self.PropertiesChanged(interface, {"PlaybackStatus": self.status}, [])

        @dbus.service.method(interface, in_signature="", out_signature="")
        def Play(self):
            self.status = "Playing"
            self.PropertiesChanged(interface, {"PlaybackStatus": self.status}, [])

        @dbus.service.method(interface, in_signature="", out_signature="")
        def Pause(self):
            self.status = "Paused"
            self.PropertiesChanged(interface, {"PlaybackStatus": self.status}, [])

        @dbus.service.method(interface, in_signature="ox", out_signature="")
        def SetPosition(self, track, position):
            self.position = position
            self.Seeked(position)

        @dbus.service.method(interface, in_signature="x", out_signature="")
        def Seek(self, offset):
            self.SetPosition("/track/fixture", self.position + offset)

    # Separate connections give both names the standard MPRIS object path.
    first = Player(1, "Playing", bus)
    second_bus = dbus.bus.BusConnection(os.environ["DBUS_SESSION_BUS_ADDRESS"])
    second = Player(2, "Paused", second_bus)

    class Control(dbus.service.Object):
        @dbus.service.method("org.eclipse.MediaFixture", in_signature="", out_signature="")
        def RemoveSecond(self):
            second.remove_from_connection()
            second_bus.close()

    control_name = dbus.service.BusName("org.eclipse.MediaFixture", bus)
    control = Control(bus, "/fixture")
    print("MEDIA_FIXTURE_READY", flush=True)
    GLib.MainLoop().run()


def session(base):
    server = subprocess.Popen([sys.executable, __file__, "--fixture"], stdout=subprocess.PIPE,
                              stderr=subprocess.PIPE, text=True)
    try:
        if server.stdout.readline().strip() != "MEDIA_FIXTURE_READY":
            raise AssertionError(server.stderr.read())
        result = subprocess.run(["qs", "-p", str(base / "quickshell/media_player.qml"), "--no-color"],
                                capture_output=True, text=True, timeout=12)
        output = result.stdout + result.stderr
        print(output)
        if result.returncode or "MEDIA_PLAYER_PASSED" not in output:
            raise AssertionError("Media player lifecycle failed")
        if "Binding loop" in output or "TypeError" in output or "ReferenceError" in output:
            raise AssertionError("Media player emitted runtime errors")
    finally:
        server.terminate()
        server.communicate(timeout=3)


class MediaPlayer(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "Wayland required")
    def test_selection_transport_routing_and_lifecycle(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/media_player.qml", shell / "media_player.qml")
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       PATH=str(binary) + os.pathsep + os.environ["PATH"], LANG="C.UTF-8")
            env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
            result = subprocess.run(["dbus-run-session", "--", sys.executable, __file__, "--session", temp],
                                    env=env, capture_output=True, text=True, timeout=18)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--fixture":
        fixture()
    elif len(sys.argv) > 1 and sys.argv[1] == "--session":
        session(Path(sys.argv[2]))
    else:
        unittest.main()
