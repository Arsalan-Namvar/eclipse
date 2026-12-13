"""Collection discovery respects nested folders, hidden entries and symlink loops."""
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).parents[1]
spec = importlib.util.spec_from_file_location("collection_theme", ROOT / "home/.config/quickshell/scripts/theme_manager.py")
theme = importlib.util.module_from_spec(spec)
with patch.object(sys, "path", [str(ROOT / "home/.config/quickshell/scripts"), *sys.path]):
    spec.loader.exec_module(theme)


class WallpaperCollection(unittest.TestCase):
    def test_nested_media_and_symlink_cycle(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for name in ["root.png", "nature/night/sky.JPG", "nature/night/motion.webm",
                         "clips/loop.mp4", ".hidden/private.png", "nature/.secret.png", "readme.txt"]:
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.touch()
            (root / "nature/night/back").symlink_to(root, target_is_directory=True)
            (root / "z-alias").symlink_to(root / "nature", target_is_directory=True)
            with patch.object(theme, "WALLPAPERS_DIR", temp), \
                 patch.object(theme, "ANIMATED_DIR", str(root / "animated")), \
                 patch.object(theme, "poster_of", side_effect=lambda path: path + ".poster"):
                stills = theme.list_wallpapers()
                videos = theme.list_animated()
            self.assertEqual([(entry["name"], entry["folder"]) for entry in stills],
                             [("Root", ""), ("Sky", "nature/night")])
            self.assertEqual({entry["folder"] for entry in videos}, {"clips", "nature/night"})
            self.assertEqual(len(videos), 2)
            self.assertTrue(all(entry["poster"] == entry["path"] + ".poster" for entry in videos))

    def test_missing_collection(self):
        with tempfile.TemporaryDirectory() as temp:
            with patch.object(theme, "WALLPAPERS_DIR", str(Path(temp) / "absent")):
                self.assertEqual(theme.list_wallpapers(), [])


if __name__ == "__main__":
    unittest.main()
