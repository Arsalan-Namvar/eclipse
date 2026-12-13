"""Exercise the real frame loop without hardware or MediaPipe installation."""
import importlib.util
from pathlib import Path
import sys
import threading
import types
import unittest
from unittest.mock import MagicMock, patch

ROOT = Path(__file__).parents[1]
spec = importlib.util.spec_from_file_location("camera", ROOT / "home/.config/quickshell/scripts/camera.py")
camera = importlib.util.module_from_spec(spec)
spec.loader.exec_module(camera)


class Finished(Exception):
    pass


class CameraWorker(unittest.TestCase):
    def test_slow_gesture_read_does_not_queue_frames_or_block_video(self):
        entered = threading.Event()
        release = threading.Event()
        completed = threading.Event()
        calls = []
        options = []
        images = []
        frames = 0
        writes = []
        video = object()
        hands = MagicMock()

        def recognize(image, stamp):
            calls.append((image, stamp))
            entered.set()
            if not release.wait(2):
                raise RuntimeError("Frame loop blocked on gesture recognition")
            completed.set()
            return types.SimpleNamespace(gestures=[], hand_landmarks=[])

        hands.recognize_for_video.side_effect = recognize
        hands.recognize_async.side_effect = AssertionError("Leaking async API was used")
        vision = MagicMock()
        vision.RunningMode.VIDEO = video
        vision.GestureRecognizerOptions.side_effect = lambda **kwargs: options.append(kwargs) or kwargs
        vision.GestureRecognizer.create_from_options.return_value = hands
        mp = types.ModuleType("mediapipe")

        def image(**kwargs):
            found = object()
            images.append(found)
            return found

        mp.Image = image
        mp.ImageFormat = types.SimpleNamespace(SRGB=1)
        tasks = types.ModuleType("mediapipe.tasks")
        python = types.ModuleType("mediapipe.tasks.python")
        python.BaseOptions = MagicMock()
        python.vision = vision
        cv2 = MagicMock()
        rgb = MagicMock()
        rgb.shape = (camera.HEIGHT, camera.WIDTH, 3)
        rgb.tobytes.return_value = b"frame"
        cv2.cvtColor.return_value = rgb
        capture = cv2.VideoCapture.return_value
        capture.isOpened.return_value = True

        def read_frame():
            nonlocal frames
            frames += 1
            if frames == 2:
                self.assertTrue(entered.wait(2), "Gesture worker did not receive first frame")
            if frames == 25:
                self.assertEqual(len(calls), 1, "Busy worker queued more frames")
                self.assertEqual(len(writes), 24, "Video stopped while gesture recognition was busy")
                release.set()
                self.assertTrue(completed.wait(2))
            if frames > 30:
                raise Finished()
            return True, rgb

        capture.read.side_effect = read_frame
        modules = {"cv2": cv2, "numpy": MagicMock(), "mediapipe": mp,
                   "mediapipe.tasks": tasks, "mediapipe.tasks.python": python,
                   "PIL": MagicMock()}
        try:
            with patch.dict(sys.modules, modules), patch.object(camera, "canonical_face", return_value=[]), \
                    patch.object(camera, "webcam", return_value="fixture"), \
                    patch.object(camera, "read_config", return_value=({"effect": "natural", "reactions": {"thumbsup": True}}, None)), \
                    patch.object(camera, "say"), patch.object(camera, "SNAP") as snap, \
                    patch.object(camera.os, "write", side_effect=lambda fd, data: writes.append(data)), \
                    patch.object(camera.signal, "signal"):
                snap.exists.return_value = False
                with self.assertRaises(Finished):
                    camera.run(42)
        finally:
            release.set()
        self.assertIs(options[0]["running_mode"], video)
        self.assertNotIn("result_callback", options[0])
        self.assertEqual(len(writes), 30)
        self.assertIsNot(calls[0][0], images[0], "Face and gesture recognizers share the same image")


if __name__ == "__main__":
    unittest.main()
