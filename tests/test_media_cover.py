"""Shared artwork renders correctly through settings, image and consumer changes."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import threading
import time
import unittest

ROOT = Path(__file__).parents[1]
WHITE = '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80"><rect width="120" height="80" fill="white"/></svg>'


class ArtworkServer(BaseHTTPRequestHandler):
    def do_GET(self):
        # Keep the new source in Loading long enough to inspect its fallback.
        time.sleep(0.18)
        content = WHITE.encode()
        self.send_response(200)
        self.send_header("Content-Type", "image/svg+xml")
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def log_message(self, *_):
        pass


class MediaCover(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and a Wayland session are required for pixel assertions")
    def test_artwork_pixels_and_consumer_lifetimes(self):
        server = ThreadingHTTPServer(("127.0.0.1", 0), ArtworkServer)
        worker = threading.Thread(target=server.serve_forever, daemon=True)
        worker.start()
        try:
            # Both old settings without the key and an explicit saved circle
            # must survive loading before any live setting changes are made.
            for initial in (None, "circle"):
                with self.subTest(initial=initial), tempfile.TemporaryDirectory() as temp:
                    base = Path(temp)
                    shell = base / "quickshell"
                    shutil.copytree(ROOT / "home/.config/quickshell", shell)
                    shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
                    fixture = (ROOT / "tests/media_cover.qml").read_text()
                    fixture = fixture.replace("__INITIAL__", initial or "rectangle").replace(
                        "__ASYNC_URL__", f"http://127.0.0.1:{server.server_port}/cover.svg")
                    (shell / "media_cover.qml").write_text(fixture)
                    (shell / "white-cover.svg").write_text(WHITE)
                    (shell / "transparent-cover.svg").write_text(
                        '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80">'
                        '<rect x="40" y="20" width="40" height="40" fill="white"/></svg>')
                    (shell / "services/MediaService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property bool playing: true
    property string title: "Cover fixture"
    property string artist: "Eclipse test"
    property string album: ""
    property string identity: "Test player"
    property string artUrl: ""
    property bool canNext: true
    property bool canPrevious: true
    property bool canToggle: true
    property bool canSeek: false
    property bool seekable: false
    property real length: 0
    property real position: 0
    property real progress: 0
    property int watchers: 0
    property int subscriptions: 0
    property int releases: 0
    property int underflows: 0
    property QtObject active: QtObject { signal positionChanged() }
    function subscribe() { watchers++; subscriptions++ }
    function release() { if (watchers === 0) underflows++; watchers--; releases++ }
    function toggle() {}
    function previous() {}
    function next() {}
    function seek(fraction) {}
}
''')
                    state = base / "state/quickshell"
                    state.mkdir(parents=True)
                    settings = {"lyrics": False}
                    if initial:
                        settings["mediaCover"] = initial
                    (state / "settings.json").write_text(json.dumps(settings))
                    binary = base / "bin"
                    binary.mkdir()
                    helper = binary / "hyprctl"
                    helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
                    helper.chmod(0o755)
                    env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                               XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                               XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                               PATH=str(binary) + os.pathsep + os.environ["PATH"])
                    for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                        env.pop(key, None)
                    result = subprocess.run(
                        ["dbus-run-session", "--", "qs", "-p", str(shell / "media_cover.qml"), "--no-color"],
                        env=env, capture_output=True, text=True, timeout=7)
                    output = result.stdout + result.stderr
                    self.assertEqual(result.returncode, 0, output)
                    self.assertIn("MEDIA_COVER_PASSED", output)
                    self.assertNotIn("Binding loop", output)
        finally:
            server.shutdown()
            server.server_close()
            worker.join()


if __name__ == "__main__":
    unittest.main()
