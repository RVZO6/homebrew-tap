import hashlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch


spec = importlib.util.spec_from_file_location(
    "update_hermes_light",
    Path(__file__).resolve().parents[1] / "scripts" / "update-hermes-light.py",
)
updater = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updater)


class UpdateHermesLightTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.cask = Path(self.temp.name) / "hermes-light.rb"
        self.original = (
            'cask "hermes-light" do\n  version "1.2.0"\n'
            f'  sha256 "{"0" * 64}"\n'
            '  app "Hermes Light.app"\nend\n'
        )
        self.cask.write_text(self.original)
        self.name = updater.asset_name("1.3.0")
        self.archive = b"archive"
        self.release = {
            "tag_name": "v1.3.0",
            "draft": False,
            "prerelease": False,
            "assets": [{"name": "SHA256SUMS"}, {"name": self.name}],
        }
        self.base_url = f"{updater.RELEASE_URL}/v1.3.0"
        self.manifest = f"{hashlib.sha256(self.archive).hexdigest()}  {self.name}"
        self.requests = []

    def fetch(self, url):
        self.requests.append(url)
        if url == updater.API_URL:
            return io.BytesIO(json.dumps(self.release).encode())
        if url == f"{self.base_url}/SHA256SUMS":
            return io.BytesIO(self.manifest.encode())
        return io.BytesIO(self.archive)

    def update(self):
        with patch.object(updater, "open_url", side_effect=self.fetch):
            return updater.update_cask(self.cask)

    def test_updates_version_and_verified_checksum(self):
        self.assertEqual(self.update(), "1.3.0")
        result = self.cask.read_text()
        self.assertIn('version "1.3.0"', result)
        self.assertIn(hashlib.sha256(self.archive).hexdigest(), result)
        self.assertTrue(result.endswith('  app "Hermes Light.app"\nend\n'))
        self.assertEqual(len(self.requests), 3)

    def test_unchanged_release_only_fetches_metadata(self):
        self.cask.write_text(self.original.replace('"1.2.0"', '"1.3.0"'))
        before = self.cask.read_bytes()
        self.assertIsNone(self.update())
        self.assertEqual(self.cask.read_bytes(), before)
        self.assertEqual(self.requests, [updater.API_URL])

    def test_does_not_downgrade(self):
        self.cask.write_text(self.original.replace('"1.2.0"', '"1.4.0"'))
        self.assertIsNone(self.update())
        self.assertEqual(self.requests, [updater.API_URL])

    def test_corrupt_archive_does_not_change_cask(self):
        self.archive = b"corrupt archive"
        with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
            self.update()
        self.assertEqual(self.cask.read_text(), self.original)

    def test_missing_asset_does_not_change_cask(self):
        self.release["assets"].pop()
        with self.assertRaisesRegex(ValueError, "missing required"):
            self.update()
        self.assertEqual(self.cask.read_text(), self.original)

    def test_missing_checksum_does_not_change_cask(self):
        self.manifest = f"{'1' * 64}  other.zip"
        with self.assertRaisesRegex(ValueError, "Missing checksum"):
            self.update()
        self.assertEqual(self.cask.read_text(), self.original)

    def test_rejects_prerelease(self):
        self.release["prerelease"] = True
        with self.assertRaisesRegex(ValueError, "draft or prerelease"):
            self.update()
        self.assertEqual(self.cask.read_text(), self.original)

    def test_rejects_unexpected_tag(self):
        self.release["tag_name"] = "v1.3.0-beta.1"
        with self.assertRaisesRegex(ValueError, "Unexpected release tag"):
            self.update()
        self.assertEqual(self.cask.read_text(), self.original)


if __name__ == "__main__":
    unittest.main()
