"""Network counters, IPv4 route metadata and the real optional bar detail."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).parents[1]
SPEC = importlib.util.spec_from_file_location("network_stats", ROOT / "home/.config/quickshell/scripts/stats.py")
stats = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(stats)


def route_row(interface, *, destination="00000000", mask="00000000", flags="0003", metric="100"):
    return f"{interface}\t{destination}\t0100000A\t{flags}\t0\t0\t{metric}\t{mask}\t0\t0\t0\n"


class NetworkSampler(unittest.TestCase):
    def test_rates_and_current_totals_survive_counter_reset(self):
        readings = {"/proc/loadavg": "0.1 0.2 0.3", "/proc/uptime": "123.5 10",
                    "/proc/cpuinfo": "model name : Fixture CPU", "/proc/meminfo": "MemTotal: 100 kB\nMemAvailable: 25 kB"}
        with patch.object(stats, "read", side_effect=lambda path: readings.get(path, "")):
            first = (10, [(20, 100)], (1000, 4000))
            second = (12, [(30, 120)], (3048, 5024))
            data = stats.report(first, second, {"disks": [], "temperature": None})
            self.assertEqual(data["network"], {"down": 1024, "up": 512, "received": 3048,
                                               "sent": 5024, "interface": "", "address": ""})
            self.assertEqual(data["cpu"]["total"], 50)
            self.assertEqual(data["memory"]["used"], 75 * 1024)
            reset = (14, [(40, 140)], (100, 200))
            data = stats.report(second, reset, {"disks": [], "temperature": None})
            self.assertEqual((data["network"]["down"], data["network"]["up"]), (0, 0))
            self.assertEqual((data["network"]["received"], data["network"]["sent"]), (100, 200))
            resumed = stats.report(reset, (16, [(50, 160)], (300, 600)), {"disks": [], "temperature": None})
            self.assertEqual((resumed["network"]["down"], resumed["network"]["up"]), (100, 200))

    def test_totals_include_current_non_loopback_interfaces_only(self):
        def device(name, received, sent):
            return f"{name}: {received} 0 0 0 0 0 0 0 {sent} 0 0 0 0 0 0 0\n"
        data = "header\nheader\n" + device("lo", 99999, 99999) + device("eth0", 100, 200) + device("wg0", 300, 400)
        with patch.object(stats, "read", return_value=data):
            self.assertEqual(stats.network_bytes(), (400, 600))
        with patch.object(stats, "read", return_value="header\nheader\n" + device("eth0", 10, 20)):
            self.assertEqual(stats.network_bytes(), (10, 20))

    def test_lowest_metric_usable_default_route_and_local_address(self):
        rows = [route_row("down", flags="0002", metric="0"),
                route_row("reject", flags="0201", metric="0"),
                route_row("notdefault", mask="00FFFFFF", metric="0"),
                route_row("specific", destination="0000000A", metric="0"),
                route_row("badflags", flags="oops"), route_row("badmetric", metric="oops"),
                "truncated\n", route_row("eth0", metric="200"),
                route_row("ppp0", flags="0001", metric="10"), route_row("eth1", metric="100")]
        response = bytes(20) + socket.inet_aton("192.0.2.7") + bytes(232)
        with patch.object(stats, "read", return_value="header\n" + "".join(rows)), \
                patch.object(stats.fcntl, "ioctl", return_value=response) as ioctl:
            self.assertEqual(stats.route(), {"interface": "ppp0", "address": "192.0.2.7"})
            self.assertEqual(ioctl.call_args.args[1], 0x8915)
            self.assertEqual(ioctl.call_args.args[2].split(b"\0")[0], b"ppp0")

    def test_missing_ipv4_route_and_address_are_distinct(self):
        with patch.object(stats, "read", return_value=""), patch.object(stats.socket, "socket") as probe:
            self.assertEqual(stats.route(), {"interface": "", "address": ""})
            probe.assert_not_called()
        with patch.object(stats, "read", return_value="header\n" + route_row("eth0")), \
                patch.object(stats.fcntl, "ioctl", side_effect=OSError("No address")):
            self.assertEqual(stats.route(), {"interface": "eth0", "address": ""})


class NetworkSpeedQml(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and shutil.which("dbus-run-session"), "Quickshell and private D-Bus required")
    def test_real_service_module_and_layout_editor(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/network_speed.qml", shell / "network_speed.qml")
            # Keep the actual service's resident process and stream parser. Only
            # its kernel sampler is replaced, keeping readings deterministic.
            fixture = {"cpu": {"total": 25, "cores": [25], "model": "Fixture", "load": [1, 2, 3]},
                       "memory": {"total": 4096, "used": 1024, "swapUsed": 0, "swapTotal": 0},
                       "disks": [], "network": {"down": 2048, "up": 1024, "received": 8192,
                       "sent": 4096, "interface": "eth0", "address": "192.0.2.7"},
                       "temperature": None, "uptime": 120}
            sampler = shell / "scripts/stats.py"
            sampler.write_text("#!/usr/bin/env python3\nimport time\nprint(" + repr(json.dumps(fixture)) + ", flush=True)\ntime.sleep(30)\n")
            sampler.chmod(0o755)
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"language": "en"}))
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), XDG_DATA_DIRS=str(base / "empty"),
                       XDG_RUNTIME_DIR=str(runtime), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8")
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "network_speed.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=12)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("NETWORK_SPEED_PASSED", output)


if __name__ == "__main__":
    unittest.main()
