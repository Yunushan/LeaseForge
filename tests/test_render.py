import json
import subprocess
import sys
import tempfile
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "bin" / "leaseforge"
EXAMPLE = ROOT / "examples" / "kea-ha3.json"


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


if __name__ == "__main__":
    unittest.main()
