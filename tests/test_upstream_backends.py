"""Offline regressions for imported launcher, lyrics and weather fixes."""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "home/.config/quickshell/scripts"


def load(name):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


applications, lyrics, weather = (load(name) for name in ("applications", "lyrics", "weather"))


def weather_fixture(observed="09:00 PM"):
    return {
        "current_condition": [{"weatherCode": "113", "observation_time": "05:30 PM",
            "localObsDateTime": f"2026-12-09 {observed}", "temp_C": "12", "FeelsLikeC": "10",
            "weatherDesc": [{"value": "Clear"}], "humidity": "40", "windspeedKmph": "5"}],
        "nearest_area": [{"areaName": [{"value": "Fixture City"}], "country": [{"value": "Fixture"}]}],
        "weather": [{"astronomy": [{"sunrise": "06:00 AM", "sunset": "06:00 PM"}],
            "mintempC": "8", "maxtempC": "18", "hourly": [
                {"time": "300", "tempC": "8", "weatherCode": "113", "chanceofrain": "0"},
                {"time": "1200", "tempC": "18", "weatherCode": "113", "chanceofrain": "0"}]}],
    }


class DesktopEntries(unittest.TestCase):
    def test_cli_keeps_repeated_keys_and_xdg_precedence(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            user, system = root / "user", root / "system"
            for directory in (user, system):
                (directory / "applications").mkdir(parents=True)
            (user / "applications/fixture.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Old\nName=Eclipse Fixture\n"
                "Exec=old\nExec=fixture --new\nIcon=old\nIcon=fixture\nHidden=true\nHidden=false\n")
            (system / "applications/fixture.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=System Copy\nExec=system\n")
            (user / "applications/hidden.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Hidden\nHidden=false\nHidden=true\n")
            env = dict(os.environ, XDG_DATA_HOME=str(user), XDG_DATA_DIRS=str(system))
            result = subprocess.run(["python3", str(SCRIPTS / "applications.py")],
                                    env=env, capture_output=True, text=True, check=True)
            rows = json.loads(result.stdout)
            self.assertEqual([(r["name"], r["exec"], r["icon"]) for r in rows],
                             [("Eclipse Fixture", "fixture --new", "fixture")])


class LyricsLookup(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.state = patch.dict(os.environ, {"XDG_STATE_HOME": self.temp.name})
        self.state.start()
        self.addCleanup(self.state.stop)

    def test_video_credit_finds_timed_record_before_plain(self):
        calls = []
        timed = {"trackName": "FIRESTARTER", "artistName": "K/DA", "duration": 180,
                 "syncedLyrics": "[00:01.00]First line"}
        def ask(endpoint, params):
            calls.append((endpoint, params))
            if endpoint == "get" and params.get("artist_name") == "K/DA" and params["track_name"] == "FIRESTARTER":
                return timed
            return None if endpoint == "get" else []
        with patch.object(lyrics, "ask", side_effect=ask):
            result = lyrics.report("Video Channel", "K/DA - FIRESTARTER ft. Someone (Official Music Video)", "", 180)
        self.assertTrue(result["synced"])
        self.assertEqual(result["lines"], [{"t": 1.0, "text": "First line"}])
        self.assertEqual([endpoint for endpoint, _ in calls], ["get", "get"])

    def test_feat_as_a_word_is_not_a_credit(self):
        entry = {"trackName": "A Feat of Clay", "artistName": "Artist", "duration": 180,
                 "syncedLyrics": "[00:00.00]Unchanged"}
        with patch.object(lyrics, "ask", return_value=entry) as ask:
            result = lyrics.report("Artist", "A Feat of Clay", "", 180)
        self.assertTrue(result["synced"])
        self.assertEqual(ask.call_args.args[1]["track_name"], "A Feat of Clay")

    def test_plain_cache_refreshes_to_timed(self):
        plain = {"plainLyrics": "Plain line"}
        timed = {"syncedLyrics": "[00:02.00]Timed line"}
        with patch.object(lyrics.time, "time", return_value=100), patch.object(lyrics, "lookup", return_value=plain):
            self.assertFalse(lyrics.report("Artist", "Song", "", 180)["synced"])
        with patch.object(lyrics.time, "time", return_value=101), patch.object(lyrics, "lookup") as lookup:
            self.assertFalse(lyrics.report("Artist", "Song", "", 180)["synced"])
            lookup.assert_not_called()
        with patch.object(lyrics.time, "time", return_value=100 + 86401), patch.object(lyrics, "lookup", return_value=timed):
            self.assertEqual(lyrics.report("Artist", "Song", "", 180)["lines"], [{"t": 2.0, "text": "Timed line"}])

    def test_stale_plain_survives_miss_and_busy(self):
        for failure in (None, lyrics.Busy("offline")):
            with self.subTest(failure=type(failure).__name__):
                with patch.object(lyrics.time, "time", return_value=100), patch.object(lyrics, "lookup", return_value={"plainLyrics": "Kept"}):
                    lyrics.report("Artist", str(failure), "", 180)
                with patch.object(lyrics.time, "time", return_value=100 + 86401), \
                        patch.object(lyrics, "lookup", side_effect=failure if failure else None, return_value=None) as lookup, \
                        patch.object(lyrics.time, "sleep"):
                    result = lyrics.report("Artist", str(failure), "", 180)
                self.assertEqual(result["lines"], [{"t": -1, "text": "Kept"}])
                self.assertEqual(lookup.call_count, 2 if failure else 1)

    def test_old_cache_is_not_reused_by_new_lookup(self):
        key = hashlib.sha1(b"Artist\nSong\n\n180").hexdigest()
        (Path(lyrics.cache_dir()) / f"{key}.json").write_text(json.dumps({
            "available": True, "synced": False, "lines": [{"t": -1, "text": "Old"}], "at": 100}))
        with patch.object(lyrics, "lookup", return_value={"syncedLyrics": "[00:01]New"}):
            self.assertTrue(lyrics.report("Artist", "Song", "", 180)["synced"])


class WeatherReading(unittest.TestCase):
    def test_current_glyph_uses_local_sunrise_and_sunset(self):
        for observed, day in (("12:00 AM", False), ("05:59 AM", False), ("06:00 AM", True),
                              ("12:00 PM", True), ("05:59 PM", True), ("06:00 PM", False), ("09:00 PM", False)):
            with self.subTest(observed=observed), patch.object(weather, "fetch", return_value=weather_fixture(observed)):
                report = weather.report("Fixture City")
                self.assertEqual(report["glyph"], "󰖨" if day else "󰖔")
                self.assertEqual([r["glyph"] for r in report["hourly"]], ["󰖔", "󰖨"])
                self.assertEqual(report["icon"], "clear" if day else "clear-night")
                self.assertEqual([r["icon"] for r in report["hourly"]], ["clear-night", "clear"])

    def test_missing_or_unparseable_sun_times_keep_day_fallback(self):
        fixtures = []
        for key in ("sunrise", "sunset"):
            data = weather_fixture()
            del data["weather"][0]["astronomy"][0][key]
            fixtures.append(data)
        data = weather_fixture()
        data["weather"][0]["astronomy"] = []
        fixtures.append(data)
        data = weather_fixture("invalid")
        fixtures.append(data)
        data = weather_fixture()
        del data["current_condition"][0]["localObsDateTime"]
        fixtures.append(data)
        for data in fixtures:
            with self.subTest(data=data), patch.object(weather, "fetch", return_value=data):
                self.assertEqual(weather.report("Fixture City")["glyph"], "󰖨")

    def test_missing_observation_uses_clock_only_for_automatic_location(self):
        from datetime import datetime
        for observed in (None, "invalid"):
            for hour, minute, day in ((5, 59, False), (6, 0, True), (17, 59, True), (18, 0, False)):
                data = weather_fixture(observed)
                if observed is None:
                    del data["current_condition"][0]["localObsDateTime"]
                with self.subTest(observed=observed, hour=hour, minute=minute), \
                        patch.object(weather, "fetch", return_value=data), \
                        patch.object(weather, "datetime", wraps=datetime) as clock:
                    clock.now.return_value = datetime(2026, 12, 10, hour, minute)
                    self.assertEqual(weather.report("")["icon"], "clear" if day else "clear-night")
                    self.assertEqual(weather.report("Remote City")["icon"], "clear")

    def test_condition_icons_cover_day_night_and_unknown_codes(self):
        for code, day, night in ((116, "few-clouds", "few-clouds-night"),
                                  (122, "overcast", "overcast"), (248, "fog", "fog"),
                                  (296, "showers-scattered-day", "showers-scattered-night"),
                                  (302, "showers-day", "showers-night"),
                                  (314, "freezing-rain-day", "freezing-rain-night"),
                                  (326, "snow-scattered-day", "snow-scattered-night"),
                                  (338, "snow-day", "snow-night"), (185, "snow-rain", "snow-rain"),
                                  (389, "storm-day", "storm-night"),
                                  (395, "snow-storm-day", "snow-storm-night"),
                                  (999, "clouds", "clouds-night")):
            for observed, expected in (("12:00 PM", day), ("09:00 PM", night)):
                data = weather_fixture(observed)
                data["current_condition"][0]["weatherCode"] = str(code)
                with self.subTest(code=code, observed=observed), patch.object(weather, "fetch", return_value=data):
                    self.assertEqual(weather.report("Fixture City")["icon"], expected)


if __name__ == "__main__":
    unittest.main()
