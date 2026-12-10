"""Exercise production save export/import validation and backup with synthetic data."""
from pathlib import Path
import platform
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(platform.system() == "Darwin", "Requires Apple file coordination")
class SaveTransferTests(unittest.TestCase):
    def test_save_transfer(self):
        with tempfile.TemporaryDirectory() as folder:
            binary = Path(folder) / "save-transfer-test"
            subprocess.run(["swiftc", str(ROOT / "Sources/SaveTransfer.swift"),
                            str(ROOT / "tests/save_transfer_runtime.swift"),
                            "-o", str(binary)], check=True)
            subprocess.run([str(binary)], check=True, timeout=60)
