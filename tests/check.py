"""Run from the repository root with python3 tests/check.py in a graphical session."""

from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from nativewall import BUILD, qt_tool

subprocess.run([sys.executable, ROOT / "nativewall.py", "build", *sys.argv[1:]], check=True)
frames = [BUILD / f"frame{i}.png" for i in range(9)]
for frame in frames:
    frame.unlink(missing_ok=True)
subprocess.run([qt_tool("qml"), ROOT / "tests/Render.qml"], timeout=45, check=True)
for i, title in enumerate(["Eagle Flag", "Beach", "Deep Space"]):
    first, moving, paused = [p.read_bytes() for p in frames[i * 3:i * 3 + 3]]
    if first == moving or moving != paused:
        sys.exit(f"{title}: animation or pause check failed")
    print(f"{title} passed")
