"""Offline weather unit reports and real service/card refresh regressions."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).parents[1]
SCRIPT = ROOT / "home/.config/quickshell/scripts/weather.py"
spec = importlib.util.spec_from_file_location("weather_fixtures", ROOT / "tests/test_upstream_backends.py")
fixtures = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fixtures)


def reading():
    data = fixtures.weather_fixture()
    current = data["current_condition"][0]
    current.update(temp_F="54", FeelsLikeF="50", windspeedMiles="3")
    today = data["weather"][0]
    today.update(mintempF="46", maxtempF="64")
    for block, fahrenheit in zip(today["hourly"], ("46", "64")):
        block["tempF"] = fahrenheit
    data["weather"].append({"hourly": [
        {"time": "0", "tempC": "9", "tempF": "48", "weatherCode": "113", "chanceofrain": "30"},
    ]})
    return data


class WeatherUnits(unittest.TestCase):
    def run_report(self, data, units, *, failure=False):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            response = base / "response"
            response.write_text(json.dumps(data) if isinstance(data, dict) else data)
            curl = base / "curl"
            curl.write_text('#!/bin/sh\nif [ "$WEATHER_FIXTURE_FAILURE" = 1 ]; then echo offline >&2; exit 7; fi\ncat "$WEATHER_FIXTURE_RESPONSE"\n')
            curl.chmod(0o755)
            env = dict(os.environ, PATH=temp + os.pathsep + os.environ["PATH"],
                       WEATHER_FIXTURE_RESPONSE=str(response), WEATHER_FIXTURE_FAILURE="1" if failure else "0")
            env.pop("IMPASTO_WEATHER_UNITS", None)
            if units is not None:
                env["IMPASTO_WEATHER_UNITS"] = units
            result = subprocess.run([sys.executable, str(SCRIPT), "Fixture City"], env=env,
                                    capture_output=True, text=True, timeout=3)
            self.assertEqual(result.returncode, 0, result.stderr)
            return json.loads(result.stdout)

    def test_all_temperature_and_wind_fields_select_the_requested_units(self):
        for units, values in ((None, (12, 10, 8, 18, 5, [8, 18, 9])),
                              ("m", (12, 10, 8, 18, 5, [8, 18, 9])),
                              ("u", (54, 50, 46, 64, 3, [46, 64, 48])),
                              ("unknown", (12, 10, 8, 18, 5, [8, 18, 9]))):
            with self.subTest(units=units):
                report = self.run_report(reading(), units)
                self.assertTrue(report["available"])
                self.assertEqual(tuple(report[key] for key in ("temperature", "feelsLike", "low", "high", "wind")), values[:5])
                self.assertEqual([block["temperature"] for block in report["hourly"]], values[5])
                self.assertEqual(report["glyph"], "󰖔")
                self.assertEqual(report["icon"], "clear-night")
                self.assertEqual([block["icon"] for block in report["hourly"]], ["clear-night", "clear", "clear-night"])
                self.assertEqual([block["glyph"] for block in report["hourly"]], ["󰖔", "󰖨", "󰖔"])
                self.assertEqual(report["humidity"], 40)
                self.assertEqual([(block["hour"], block["rain"], block["tomorrow"]) for block in report["hourly"]],
                                 [(3, 0, False), (12, 0, False), (0, 30, True)])

    def test_missing_selected_fields_are_unavailable_not_mixed_units(self):
        for units, degree, wind in (("m", "C", "windspeedKmph"), ("u", "F", "windspeedMiles")):
            for field in (f"temp_{degree}", f"FeelsLike{degree}", wind, f"mintemp{degree}", f"maxtemp{degree}", f"temp{degree}"):
                with self.subTest(units=units, field=field):
                    data = reading()
                    current, today = data["current_condition"][0], data["weather"][0]
                    source = current if field in current else today if field in today else today["hourly"][0]
                    del source[field]
                    self.assertEqual(self.run_report(data, units), {"available": False})

    def test_absent_unselected_fields_do_not_invalidate_a_reading(self):
        for units, unused, wind in (("m", "F", "windspeedMiles"), ("u", "C", "windspeedKmph")):
            with self.subTest(units=units):
                data = reading()
                for field in (f"temp_{unused}", f"FeelsLike{unused}", wind):
                    del data["current_condition"][0][field]
                for field in (f"mintemp{unused}", f"maxtemp{unused}"):
                    del data["weather"][0][field]
                for day in data["weather"]:
                    for block in day["hourly"]:
                        del block[f"temp{unused}"]
                self.assertTrue(self.run_report(data, units)["available"])

    def test_failed_or_missing_readings_remain_unavailable_in_both_units(self):
        for units in ("m", "u"):
            for response, failure, expected in ((reading(), True, {"available": False}),
                                                ("", False, {"available": False}),
                                                ("{broken", False, {"available": False}),
                                                ({}, False, {"available": False}),
                                                ("Unknown location", False, {"available": False, "reason": "place"})):
                with self.subTest(units=units, response=response, failure=failure):
                    self.assertEqual(self.run_report(response, units, failure=failure), expected)


# The service still runs a real child process. Held queries wait for an explicit
# fixture release, so unit changes cannot race a sleep or touch the real network.
QUERY_FIXTURE = r'''#!/usr/bin/env python3
import json
import os
from pathlib import Path
import sys
import time

base = Path(__file__).resolve().parents[1]
events = base / "weather-events.jsonl"
previous = [json.loads(line) for line in events.read_text().splitlines()]
request = 1 + sum(event["status"] == "started" for event in previous)
units = os.environ.get("IMPASTO_WEATHER_UNITS")
place = " ".join(sys.argv[1:])

def record(status):
    with events.open("a") as output:
        output.write(json.dumps({"id": request, "status": status, "units": units, "place": place}) + "\n")

record("started")
if place == "Held City":
    deadline = time.monotonic() + 8
    while (base / "weather-release").read_text().strip() != str(request):
        if time.monotonic() > deadline:
            raise RuntimeError("held weather fixture was not released")
        time.sleep(0.005)

if place == "Offline City":
    report = {"available": False}
elif place == "Unknown City":
    report = {"available": False, "reason": "place"}
else:
    if place == "Held City":
        values = (86, 84, 68, 93, 3) if units == "u" else (30, 29, 20, 34, 5)
    else:
        values = (54, 50, 46, 64, 3) if units == "u" else (12, 10, 8, 18, 5)
    temperature, feels, low, high, wind = values
    report = {"available": True, "place": place, "region": "Fixture", "temperature": temperature,
              "feelsLike": feels, "low": low, "high": high, "wind": wind, "humidity": 40,
              "glyph": "󰖔", "icon": "clear-night", "description": "Clear", "hourly": [
                  {"hour": 0, "temperature": low, "glyph": "󰖔", "icon": "clear-night", "rain": 0, "tomorrow": True},
                  {"hour": 12, "temperature": high, "glyph": "󰖨", "icon": "clear", "rain": 30, "tomorrow": True}]}
print(json.dumps(report), flush=True)
record("emitted")
'''


class WeatherServiceUnits(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs"), "Quickshell is required")
    def test_idle_busy_and_failed_refreshes_update_the_real_service_and_card(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/weather_units.qml", shell / "weather_units.qml")
            # Deterministic image loading; never depend on installed icon packages.
            icons = base / "icons"
            icons.mkdir()
            for name in ("clear", "clear-night"):
                (icons / f"weather-{name}.svg").write_text(
                    '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48">'
                    '<circle cx="24" cy="24" r="20" fill="orange"/></svg>')
            service = shell / "services/WeatherService.qml"
            service.write_text(service.read_text().replace(
                '"/usr/share/icons/breeze/applets/48"', json.dumps(str(icons))))
            query = shell / "scripts/weather.py"
            query.write_text(QUERY_FIXTURE)
            query.chmod(0o755)
            (shell / "weather-events.jsonl").write_text("")
            (shell / "weather-release").write_text("")
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            # Missing units deliberately exercises the real settings default.
            (state / "settings.json").write_text(json.dumps({"weatherPlace": "Offline City"}))
            binary = base / "bin"
            binary.mkdir()
            curl = binary / "curl"
            curl.write_text("#!/bin/sh\nexit 1\n")
            curl.chmod(0o755)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_DATA_DIRS=str(base / "empty"),
                       XDG_RUNTIME_DIR=str(runtime), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS", "IMPASTO_WEATHER_UNITS"):
                env.pop(key, None)
            result = subprocess.run(["qs", "-p", str(shell / "weather_units.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=15)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("WEATHER_UNITS_PASSED", output)


if __name__ == "__main__":
    unittest.main()
