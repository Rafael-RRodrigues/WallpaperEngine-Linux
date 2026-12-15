"""Discover local MP4 wallpapers. Only read manifests and reference the original media."""

import json
from pathlib import Path

APP_ID = "431960"


def steam_workshop():
    home = Path.home()
    for steam in (home / ".local/share/Steam", home / ".steam/steam",
                  home / ".var/app/com.valvesoftware.Steam/data/Steam"):
        folder = steam / "steamapps/workshop/content" / APP_ID
        if folder.is_dir():
            return folder
    raise ValueError("Steam Workshop not found. Pass --workshop /path/to/steamapps/workshop/content/431960")


def video_entry(path, title=None, project_id=None):
    path = path.resolve()
    if path.suffix.lower() != ".mp4" or not path.is_file() or not path.stat().st_size:
        raise ValueError(f"Expected a non-empty local MP4: {path.name}")
    uri = path.as_uri()
    label = title.strip() if isinstance(title, str) else ""
    return {"id": project_id or uri, "title": label or path.stem, "video": uri,
            "layers": [], "width": 1, "height": 1}


def discover(workshop, files, warn):
    entries = {}
    if workshop is not None:
        folder = workshop.resolve()
        if not folder.is_dir():
            raise ValueError(f"No Workshop directory at {folder}")
        for project in sorted(folder.iterdir()):
            if not project.is_dir() or project.is_symlink():
                continue
            try:
                manifest = project / "project.json"
                if manifest.is_symlink() or manifest.stat().st_size > 4 * 1024 * 1024:
                    raise ValueError("Expected a local project.json under 4 MiB")
                data = json.loads(manifest.read_text(encoding="utf-8-sig"))
                if not isinstance(data, dict):
                    raise ValueError("Expected an object in project.json")
                if str(data.get("type")).lower() != "video":
                    continue
                name = data.get("file")
                if not isinstance(name, str) or not name:
                    raise ValueError("Missing video filename")
                path = Path(name.replace("\\", "/"))
                target = (project / path).resolve()
                if path.is_absolute() or not target.is_relative_to(project):
                    raise ValueError("Video must be inside the project")
                entry = video_entry(target, data.get("title"), "workshop:" + project.name)
                preview = data.get("preview")
                if isinstance(preview, str) and preview:
                    image = (project / preview).resolve()
                    if (image.is_relative_to(project) and image.is_file()
                            and image.suffix.lower() in (".jpg", ".jpeg", ".png", ".gif", ".webp")):
                        entry["cover"] = image.as_uri()
                entries.setdefault(entry["video"], entry)
            except (OSError, ValueError, RuntimeError) as exc:
                warn(f"Skipping Workshop item {project.name}: {exc}")
    for path in files:
        entry = video_entry(path)
        entries.setdefault(entry["video"], entry)
    return list(entries.values())
