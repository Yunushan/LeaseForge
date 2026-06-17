import json
import subprocess
import sys
import tempfile
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "bin" / "leaseforge"
EXAMPLE = ROOT / "examples" / "kea-ha3.json"
PROVIDERS = ROOT / "config" / "support" / "providers.json"


class LeaseForgeRenderTests(unittest.TestCase):
    def run_cli(self, *args):
        return subprocess.run([sys.executable, str(CLI), *args], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)

    def test_validate_example(self):
        result = self.run_cli("validate", "--config", str(EXAMPLE))
        self.assertIn("OK", result.stdout)

    def test_render_all_kea_nodes(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            self.run_cli("render", "--config", str(EXAMPLE), "--out", str(out), "--server", "all")
            for node, role in [("kea1", "primary"), ("kea2", "standby"), ("kea3", "backup")]:
                path = out / node / "kea-dhcp4.conf"
                self.assertTrue(path.exists(), path)
                data = json.loads(path.read_text())
                ha = data["Dhcp4"]["hooks-libraries"][1]["parameters"]["high-availability"][0]
                self.assertEqual(ha["this-server-name"], node)
                peer_roles = {p["name"]: p["role"] for p in ha["peers"]}
                self.assertEqual(peer_roles[node], role)
                self.assertTrue(ha["restrict-commands"])

    def test_dnsmasq_render(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            self.run_cli("render", "--config", str(EXAMPLE), "--out", str(out), "--server", "kea1", "--dhcp-server", "dnsmasq")
            conf = (out / "kea1" / "dnsmasq.conf").read_text()
            self.assertIn("dhcp-range", conf)

    def test_isc_dhcp_render(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            self.run_cli("render", "--config", str(EXAMPLE), "--out", str(out), "--server", "kea1", "--dhcp-server", "isc-dhcp")
            conf = (out / "kea1" / "dhcpd.conf").read_text()
            self.assertIn("subnet 192.0.2.0 netmask 255.255.255.0", conf)
            self.assertIn("range 192.0.2.100 192.0.2.200", conf)

    def test_native_additional_provider_renders(self):
        expectations = {
            "opendhcpserver": ("OpenDHCPServer.ini", "DHCPRange=192.0.2.100-192.0.2.200"),
            "openbsd-dhcpd": ("dhcpd.conf", "OpenBSD dhcpd profile"),
            "busybox-udhcpd": ("udhcpd.conf", "start 192.0.2.100"),
            "systemd-networkd-dhcpserver": ("eth0.network", "DHCPServer=yes"),
        }
        for provider, (filename, expected) in expectations.items():
            with self.subTest(provider=provider):
                with tempfile.TemporaryDirectory() as td:
                    out = Path(td)
                    self.run_cli("render", "--config", str(EXAMPLE), "--out", str(out), "--server", "kea1", "--dhcp-server", provider)
                    conf = (out / "kea1" / filename).read_text()
                    self.assertIn(expected, conf)

    def test_all_provider_targets_render(self):
        providers = json.loads(PROVIDERS.read_text())["providers"]
        for provider in providers:
            provider_id = provider["id"]
            with self.subTest(provider=provider_id):
                with tempfile.TemporaryDirectory() as td:
                    out = Path(td)
                    self.run_cli("render", "--config", str(EXAMPLE), "--out", str(out), "--server", "kea1", "--dhcp-server", provider_id)
                    rendered_files = list((out / "kea1").iterdir())
                    self.assertTrue(rendered_files)


if __name__ == "__main__":
    unittest.main()
