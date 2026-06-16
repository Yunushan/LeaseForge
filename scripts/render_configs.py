#!/usr/bin/env python3
"""Compatibility wrapper around bin/leaseforge render."""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
cmd = [sys.executable, str(ROOT / "bin" / "leaseforge"), "render", *sys.argv[1:]]
raise SystemExit(subprocess.call(cmd, cwd=ROOT))
