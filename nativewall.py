#!/usr/bin/env python3
"""Build a local Plasma package from local scenes and silent MP4 videos."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import desktop
from videos import discover, steam_workshop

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
    try:
        cover = local_file(base, project.get("preview", "preview.jpg")).as_uri()
    except ValueError:
        cover = ""
    return {"id": name, "title": project["title"], "cover": cover, "width": size["width"],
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


def warn(message):
    print(message, file=sys.stderr)


def bake_shader(target):
    subprocess.run([qt_tool("qsb"), "--glsl", "100 es,120,150", "-o",
                    target, ROOT / "layer.frag"], check=True)


def build(app, workshop=None, files=(), allow_empty=False):
    projects = app.resolve() / "projects/defaultprojects"
    scenes = []
    for name in PROFILES:
        if (projects / name).is_dir():
            try:
                scenes.append(import_project(projects, name))
            except (OSError, ValueError, TypeError, KeyError, IndexError) as exc:
                warn(f"Skipping {name}: {exc}")
    videos = discover(workshop, files, warn)
    if workshop and not any(entry["id"].startswith("workshop:") for entry in videos):
        warn("No MP4 wallpapers found in the selected Workshop folder.")
    scenes.extend(videos)
    if not scenes and not allow_empty:
        raise ValueError("No supported wallpapers. Check --root or use --workshop or --video.")
    for scene in scenes:
        scene["label"] = scene["title"] + (" · MP4" if "video" in scene else "")

    BUILD.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=BUILD) as tmp:
        staging = Path(tmp) / "package"
        shutil.copytree(ROOT / "package", staging)
        shutil.copyfile(ROOT / "LICENSE", staging / "LICENSE")
        version = read_json(staging / "metadata.json")["KPlugin"]["Version"]
        ui = staging / "contents/ui"
        # Only serialized data is generated. No scripts from the projects are loaded.
        library = ui / "Library.js"
        template = library.read_text().replace('"" /* VERSION */', json.dumps(version))
        library.write_text(template.replace("[] /* ENTRIES */", json.dumps(scenes)))
        shader = ui / "layer.frag.qsb"
        if not shader.exists():
            bake_shader(shader)
        if PACKAGE.exists():
            PACKAGE.rename(Path(tmp) / "previous")
        staging.rename(PACKAGE)
    print(f"Built {PACKAGE} with {len(scenes) - len(videos)} scenes and {len(videos)} videos", flush=True)


def main():
    metadata = read_json(ROOT / "package/metadata.json")["KPlugin"]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", action="version", version=f"Native Wall {metadata['Version']}")
    parser.add_argument("action", nargs="?", default="gui", choices=["gui", "shortcut", "build", "preview", "install", "remove"])
    parser.add_argument("--root", type=Path, default=ROOT / "wallpaper_engine",
                        help="Wallpaper Engine installation folder")
    parser.add_argument("--workshop", nargs="?", const="auto", metavar="DIRECTORY",
                        help="Include local Steam Workshop videos (optionally specify the 431960 folder)")
    parser.add_argument("--video", type=Path, action="append", default=[], metavar="FILE",
                        help="Include an individual local MP4, repeatable")
    args = parser.parse_args()
    if args.action == "shortcut":
        desktop.shortcut()
        return
    package_id = metadata["Id"]
    kpackage = ["kpackagetool6", "--type", "Plasma/Wallpaper"]
    if args.action == "remove":
        subprocess.run(kpackage + ["--remove", package_id], check=True)
        return
    workshop = None
    if args.workshop:
        workshop = steam_workshop() if args.workshop == "auto" else Path(args.workshop)
    elif args.action == "gui" and not args.video:
        try:
            workshop = steam_workshop()
        except ValueError:
            pass  # Steam is optional for the standalone window.
    gui = args.action in ("gui", "preview")
    build(args.root, workshop, args.video, allow_empty=gui)
    if gui:
        try:
            launcher = ROOT / "native-wall-launcher"
            command = [launcher if launcher.is_file() else desktop.launcher(), sys.executable]
        except (OSError, subprocess.CalledProcessError) as exc:
            warn(f"Preview only. Plasma integration unavailable: {exc}")
            command = [qt_tool("qml"), ROOT / "Preview.qml"]
        subprocess.run(command, cwd=ROOT, check=True)
    elif args.action == "install":
        desktop.install()


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, ValueError, TypeError, subprocess.CalledProcessError) as error:
        sys.exit(f"Native Wall: {error}")
