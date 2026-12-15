import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import desktop


class DesktopTest(unittest.TestCase):
    def test_local_shortcut(self):
        with tempfile.TemporaryDirectory(prefix="Native Wall ") as temp:
            with patch.object(desktop, "ROOT", Path(temp)):
                desktop.shortcut()
                entry = Path(temp) / "Native Wall.desktop"
                self.assertIn(f'"{temp}/nativewall.py"', entry.read_text())
                self.assertTrue(entry.stat().st_mode & 0o100)
                entry.write_text("other")
                with self.assertRaises(ValueError):
                    desktop.shortcut()

    def test_selection_as_data(self):
        name = 'workshop:hello "world"'
        script = desktop.script_for(name, 120, True)
        self.assertIn(json.dumps(name), script)
        self.assertIn("writeConfig('Paused', true)", script)
        self.assertIn("writeConfig('Speed', 120)", script)

    def test_rejects_missing_clip_and_invalid_speed(self):
        with self.assertRaises(ValueError):
            desktop.script_for("file:///missing-file.mp4", 100, False)
        with self.assertRaises(ValueError):
            desktop.script_for("beach", 500, False)

    def test_no_install_when_plasma_has_no_desktop(self):
        with patch("desktop.install") as install, patch("desktop.shutil.which", return_value="qdbus6"), \
                patch("desktop.subprocess.check_output", return_value="0"):
            with self.assertRaises(RuntimeError):
                desktop.apply("beach", 100, False)
            install.assert_not_called()
