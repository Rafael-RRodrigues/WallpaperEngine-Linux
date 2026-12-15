#!/usr/bin/env python3
"""Build a local Plasma package from a user's unpacked default projects."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent
BUILD = ROOT / "build"
PACKAGE = BUILD / "package"
PROFILES = {
    "eagleflag": [("flag", 3)],
    "beach": [("flowimage", 2), ("genericimage", 1), ("swayimage", 2)],
    "deep_space": [("genericimage", 1), ("flowimage", 4)],
}
MODES = {("genericimage", 1): 0, ("flag", 3): 1, ("flowimage", 2): 2,
         ("swayimage", 2): 3, ("flowimage", 4): 4}


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def local_file(base, name):
    path = (base / name).resolve()
    if not path.is_relative_to(base) or not path.is_file():
        raise ValueError(f"Missing or out-of-project asset: {name}")
    return path


def pair(value):
    x, y, *_ = map(float, value.split())
    return [x, y]


def import_project(projects, name):
    base = (projects / name).resolve()
    project = read_json(local_file(base, "project.json"))
    scene = read_json(local_file(base, project["file"]))
    size = scene["general"]["orthogonalprojection"]
    layers = []
    for obj, expected in zip(scene["objects"], PROFILES[name], strict=True):
        model = read_json(local_file(base, obj["image"]))
        material = read_json(local_file(base, model["material"]))
        draw, = material["passes"]
        kind = draw["shader"], len(draw["textures"])
        if kind != expected:
            raise ValueError(f"Unsupported material {kind} in {obj['image']}")
        sources = [local_file(base, f"materials/{tex}.png").as_uri() for tex in draw["textures"]]
        params = draw.get("constantshadervalues", {})
        scale = pair(obj["scale"])
        layers.append({
            "mode": MODES[kind], "textures": sources,
            "origin": pair(obj["origin"]),
            "width": model["width"] * scale[0], "height": model["height"] * scale[1],
            "angle": float(obj["angles"].split()[2]),
            "alpha": params.get("Alpha", 1), "speed": params.get("Speed", 0),
            "amount": params.get("Strength", params.get("Amount", 1)),
            "scroll": params.get("Scroll 1 X", 0),
            "rates": [params.get(f"Speed{i}", 0) for i in range(3)],
        })
    return {"id": name, "title": project["title"], "width": size["width"],
            "height": size["height"], "layers": layers}


def qt_tool(name):
    for folder in [os.getenv("QT6_BIN"), "/usr/lib/qt6/bin", "/usr/lib64/qt6/bin",
                   "/usr/lib/qt6/libexec", "/usr/libexec/qt6"]:
        if folder and (Path(folder) / name).is_file():
            return str(Path(folder) / name)
    path = shutil.which(name + "6") or shutil.which(name)
    if not path:
        raise ValueError(f"Missing Qt 6 tool {name}. Set QT6_BIN to the Qt 6 bin directory.")
    return path


def build(app):
    projects = app.resolve() / "projects/defaultprojects"
    scenes = [import_project(projects, name) for name in PROFILES]
    BUILD.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=BUILD) as tmp:
        staging = Path(tmp) / "package"
        shutil.copytree(ROOT / "package", staging)
        ui = staging / "contents/ui"
        # Only serialized data is generated. No scripts from the projects are loaded.
        (ui / "Library.js").write_text(".pragma library\nvar scenes = " + json.dumps(scenes) + ";\n")
        subprocess.run([qt_tool("qsb"), "--glsl", "100 es,120,150", "-o",
                        ui / "layer.frag.qsb", ROOT / "layer.frag"], check=True)
        if PACKAGE.exists():
            PACKAGE.rename(Path(tmp) / "previous")
        staging.rename(PACKAGE)
    print("Built", PACKAGE, "for", ", ".join(s["title"] for s in scenes), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["build", "preview", "install", "remove"])
    parser.add_argument("--root", type=Path, default=ROOT / "wallpaper_engine",
                        help="Wallpaper Engine installation folder")
    args = parser.parse_args()
    package_id = read_json(ROOT / "package/metadata.json")["KPlugin"]["Id"]
    kpackage = ["kpackagetool6", "--type", "Plasma/Wallpaper"]
    if args.action == "remove":
        subprocess.run(kpackage + ["--remove", package_id], check=True)
        return
    build(args.root)
    if args.action == "preview":
        subprocess.run([qt_tool("qml"), ROOT / "Preview.qml"], check=True)
    if args.action == "install":
        data = Path(os.getenv("XDG_DATA_HOME") or Path.home() / ".local/share")
        installed = data / "plasma/wallpapers" / package_id
        op = "--upgrade" if installed.exists() else "--install"
        subprocess.run(kpackage + [op, PACKAGE], check=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, ValueError, TypeError, subprocess.CalledProcessError) as error:
        sys.exit(f"Native Wall: {error}")
