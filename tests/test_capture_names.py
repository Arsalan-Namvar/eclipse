"""Exercise saved output paths without capture devices or external tools."""
import contextlib
from datetime import datetime
import importlib.util
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

ROOT = Path(__file__).parents[1]
SCRIPTS = ROOT / "home/.config/quickshell/scripts"


def load(name):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


capture = load("capture")
record = load("record")
camera = load("camera")
STAMP = "2026-11-08-125800"


class FrozenTime:
    @staticmethod
    def now():
        return datetime(2026, 11, 8, 12, 58)


class CaptureNames(unittest.TestCase):
    def environments(self):
        for suffix, expected in ((None, "_impasto"), ("_impasto", "_impasto"), ("", "")):
            environment = dict(os.environ)
            environment.pop("IMPASTO_CAPTURE_SUFFIX", None)
            if suffix is not None:
                environment["IMPASTO_CAPTURE_SUFFIX"] = suffix
            yield suffix, expected, environment

    def test_screenshot_and_editor_output_paths(self):
        for suffix, expected, environment in self.environments():
            for destination in ("file", "editor"):
                with self.subTest(suffix=suffix, destination=destination), tempfile.TemporaryDirectory() as temp:
                    folder = Path(temp) / "saved captures"
                    source = Path(temp) / "frame.png"
                    source.write_bytes(b"fixture image")

                    def editor(command, **kwargs):
                        # The editor owns writing its requested output file.
                        Path(command[command.index("--output-filename") + 1]).write_bytes(source.read_bytes())

                    with patch.dict(os.environ, environment, clear=True), \
                            patch.object(capture, "datetime", FrozenTime), \
                            patch.object(capture, "directory", return_value=folder), \
                            patch.object(capture, "cut_out", return_value=source), \
                            patch.object(capture.shutil, "which", return_value="satty"), \
                            patch.object(capture, "copy_image", return_value=True), \
                            patch.object(capture.subprocess, "Popen", side_effect=editor), \
                            contextlib.redirect_stdout(io.StringIO()) as output:
                        capture.finish(str(source), "", destination)
                    saved = folder / f"{STAMP}{expected}.png"
                    self.assertEqual(json.loads(output.getvalue())["path"], str(saved))
                    self.assertEqual(saved.read_bytes(), b"fixture image")

    def test_static_recording_requests_frames_only_for_wf_recorder(self):
        for tool in ("wf-recorder", "wl-screenrec"):
            for geometry, output, selection in (
                    ("", "eDP-1", ["-o", "eDP-1"]),
                    ("43,126 640x360", "eDP-1", ["-g", "43,126 640x360"])):
                with self.subTest(tool=tool, geometry=geometry):
                    command = record.command_for(tool, geometry, "static take.mp4", False, output)
                    expected = [tool, "-f", "static take.mp4"]
                    if tool == "wf-recorder":
                        expected.append("--no-damage")
                    self.assertEqual(command, expected + selection)

    def test_recording_output_and_persisted_path(self):
        for suffix, expected, environment in self.environments():
            with self.subTest(suffix=suffix), tempfile.TemporaryDirectory() as temp:
                folder = Path(temp) / "recordings"
                state = Path(temp) / "recording.json"

                def encoder(command, **kwargs):
                    Path(command[command.index("-f") + 1]).write_bytes(b"fixture video")
                    return Mock(pid=123, poll=Mock(return_value=None))

                with patch.dict(os.environ, environment, clear=True), \
                        patch.object(record, "datetime", FrozenTime), \
                        patch.object(record, "read_state", return_value=None), \
                        patch.object(record, "encoders", return_value=["wf-recorder"]), \
                        patch.object(record, "directory", return_value=folder), \
                        patch.object(record, "state_path", return_value=state), \
                        patch.object(record.subprocess, "Popen", side_effect=encoder), \
                        patch.object(record.time, "sleep"), \
                        contextlib.redirect_stdout(io.StringIO()) as output:
                    record.start("", False, "screen")
                saved = folder / f"{STAMP}{expected}.mp4"
                self.assertEqual(json.loads(output.getvalue())["path"], str(saved))
                self.assertEqual(json.loads(state.read_text())["path"], str(saved))
                self.assertEqual(saved.read_bytes(), b"fixture video")

    def test_camera_photo_output_path(self):
        for suffix, expected, environment in self.environments():
            with self.subTest(suffix=suffix), tempfile.TemporaryDirectory() as temp:
                runtime = Path(temp) / "runtime"
                request = runtime / "snap.request"
                folder = Path(temp) / "photos"

                def frame(_):
                    Path(request.read_text()).write_bytes(b"fixture photo")

                with patch.dict(os.environ, environment, clear=True), \
                        patch.dict(sys.modules, {"capture": capture}), \
                        patch("datetime.datetime", FrozenTime), \
                        patch.object(camera, "RUNTIME", runtime), \
                        patch.object(camera, "SNAP", request), \
                        patch.object(camera, "photos", return_value=folder), \
                        patch.object(camera.time, "sleep", side_effect=frame), \
                        patch.object(capture, "copy_image", return_value=True), \
                        contextlib.redirect_stdout(io.StringIO()) as output:
                    camera.snap()
                saved = folder / f"{STAMP}{expected}.png"
                self.assertEqual(json.loads(output.getvalue())["saved"], str(saved))
                self.assertEqual(saved.read_bytes(), b"fixture photo")


if __name__ == "__main__":
    unittest.main()
