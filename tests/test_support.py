import json
import subprocess
import sys
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "bin" / "leaseforge"


class LeaseForgeSupportTests(unittest.TestCase):
    def run_cli(self, *args):
        return subprocess.run([sys.executable, str(CLI), *args], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)

    def test_verify_support_manifests(self):
        result = self.run_cli("verify-support")
        self.assertIn("Provider targets: 30/30 tracked", result.stdout)
        self.assertIn("OS targets: 15/15 tracked", result.stdout)
        self.assertIn("OK: support manifests are valid", result.stdout)

    def test_support_matrix_json_counts(self):
        result = self.run_cli("support-matrix", "--format", "json")
        data = json.loads(result.stdout)
        self.assertEqual(data["summary"]["providers"]["tracked"], 30)
        self.assertEqual(data["summary"]["providers"]["target"], 30)
        self.assertEqual(data["summary"]["operating_systems"]["tracked"], 15)
        self.assertEqual(data["summary"]["operating_systems"]["target"], 15)

    def test_strict_support_completion_is_not_claimed_yet(self):
        result = subprocess.run(
            [sys.executable, str(CLI), "verify-support", "--strict-complete"],
            cwd=ROOT,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("strict completion failed", result.stderr)


if __name__ == "__main__":
    unittest.main()
