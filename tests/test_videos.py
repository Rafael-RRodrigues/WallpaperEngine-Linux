import json
from pathlib import Path
import tempfile
import unittest

from videos import discover


class VideoDiscoveryTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name)
        self.warnings = []

    def project(self, key, filename, kind="video"):
        folder = self.folder / key
        folder.mkdir()
        manifest = {"type": kind, "file": filename, "title": "  Praia  "}
        (folder / "project.json").write_text(json.dumps(manifest), encoding="utf-8-sig")
        return folder

    def test_unicode_backslashes_and_duplicate_files(self):
        project = self.project("123", r"clips\星 #1.MP4", "Video")
        clip = project / "clips/星 #1.MP4"
        clip.parent.mkdir()
        clip.write_bytes(b"metadata test")
        self.project("124", "scene.json", "scene")
        result = discover(self.folder, [clip], self.warnings.append)
        self.assertEqual(len(result), 1)
        self.assertEqual(result[0]["video"], clip.as_uri())
        self.assertEqual(result[0]["title"], "Praia")
        self.assertEqual(result[0]["id"], "workshop:123")
        self.assertFalse(self.warnings)

    def test_one_bad_manifest_does_not_hide_good_clips(self):
        self.project("1", "absent.mp4")
        self.project("2", "empty.mp4").joinpath("empty.mp4").touch()
        self.project("3", "bad.mp4").joinpath("project.json").write_text("[")
        self.project("4", "ok.mp4").joinpath("ok.mp4").write_bytes(b"metadata test")
        result = discover(self.folder, [], self.warnings.append)
        self.assertEqual([item["id"] for item in result], ["workshop:4"])
        self.assertEqual(len(self.warnings), 3)

    def test_external_paths_are_ignored(self):
        other = self.project("1", "clip.mp4", "web") / "clip.mp4"
        other.write_bytes(b"other folder")
        self.project("2", "../1/clip.mp4")
        self.project("3", str(other))
        self.project("4", "link.mp4").joinpath("link.mp4").symlink_to(other)
        self.assertEqual(discover(self.folder, [], self.warnings.append), [])
        self.assertEqual(len(self.warnings), 3)

    def test_mp4_only(self):
        clip = self.folder / "a.mp4"
        clip.write_bytes(b"metadata test")
        result = discover(None, [clip, clip], self.warnings.append)
        self.assertEqual([entry["title"] for entry in result], ["a"])
        with self.assertRaises(ValueError):
            discover(None, [self.folder / "missing.mp4"], self.warnings.append)
