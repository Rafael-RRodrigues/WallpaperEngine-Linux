import json
from pathlib import Path
import shutil
import tempfile
import unittest
from unittest.mock import patch

import nativewall


class PackageTest(unittest.TestCase):
    def test_library_is_local_and_package_includes_license(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            shutil.copytree(nativewall.ROOT / "package", root / "package")
            shutil.copyfile(nativewall.ROOT / "LICENSE", root / "LICENSE")
            build = root / "build"
            package = build / "package"
            clip = root / "sample.mp4"
            clip.write_bytes(b"metadata test")
            template = root / "package/contents/ui/Library.js"
            original = template.read_text()

            with patch.multiple(nativewall, ROOT=root, BUILD=build, PACKAGE=package), \
                    patch.object(nativewall, "bake_shader") as bake:
                nativewall.build(root, files=[clip])
                bake.assert_called_once()
                library = package / "contents/ui/Library.js"
                self.assertIn(clip.as_uri(), library.read_text())
                self.assertEqual(template.read_text(), original)
                self.assertEqual((package / "LICENSE").read_bytes(), (root / "LICENSE").read_bytes())
                metadata = json.loads((package / "metadata.json").read_text())["KPlugin"]
                self.assertEqual(metadata["License"], "MIT")
                self.assertIn(json.dumps(metadata["Version"]), library.read_text())

                # AppImage ships a precompiled shader. A fresh library must work without qsb.
                (template.parent / "layer.frag.qsb").write_bytes(b"precompiled")
                nativewall.build(root, allow_empty=True)
                bake.assert_called_once()
                self.assertNotIn(clip.as_uri(), library.read_text())
                self.assertEqual((library.parent / "layer.frag.qsb").read_bytes(), b"precompiled")
