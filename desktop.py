"""Build the optional Qt launcher and handle explicit Plasma wallpaper requests."""

import hashlib
import json
from pathlib import Path
import os
import shlex
import shutil
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent
BUILD = ROOT / "build"
PACKAGE = BUILD / "package"
PLUGIN = "io.github.rafaelrrodrigues.nativewall"


def shortcut():
    """Create a workspace-local shortcut without changing the user's menu."""
    path = ROOT / "Native Wall.desktop"
    if path.exists() and "X-NativeWall-Generated=true" not in path.read_text().splitlines():
        raise ValueError(f"An unrelated shortcut already exists at {path}")

    def quote(value):
        value = str(value).replace("%", "%%")
        for char in ('\\', '"', '$', '`'):
            value = value.replace(char, '\\' + char)
        return '"' + value.replace('\\', '\\\\') + '"'

    command = quote(sys.executable) + " " + quote(ROOT / "nativewall.py")
    path.write_text(f"""[Desktop Entry]
Type=Application
Name=Native Wall
Comment=Escolher e aplicar wallpapers no KDE Plasma
Icon=preferences-desktop-wallpaper
Exec={command}
Terminal=false
X-NativeWall-Generated=true
""")
    path.chmod(0o755)
    print("Created", path)


def launcher(output_dir=BUILD):
    source = ROOT / "ui/launcher.cpp"
    compiler = shutil.which("g++") or shutil.which("clang++")
    if not compiler or not shutil.which("pkg-config"):
        raise FileNotFoundError("C++ compiler or pkg-config unavailable")

    def pkg(*args):
        return subprocess.check_output(["pkg-config", *args], text=True).strip()

    version = pkg("--modversion", "Qt6Quick")
    digest = hashlib.sha256(source.read_bytes() + version.encode()).hexdigest()[:16]
    program = output_dir / ("native-wall-" + digest)
    if not program.exists():
        moc = Path(pkg("--variable=libexecdir", "Qt6Core")) / "moc"
        subprocess.run([moc, source, "-o", output_dir / "launcher.moc"], check=True)
        flags = shlex.split(pkg("--cflags", "--libs", "Qt6Quick"))
        subprocess.run([compiler, "-std=c++17", "-fPIC", "-I", output_dir, source,
                        "-o", program, *flags], check=True)
    return program


def install():
    data = Path(os.getenv("XDG_DATA_HOME") or Path.home() / ".local/share")
    target = data / "plasma/wallpapers" / PLUGIN
    if target.is_dir() and all((target / f.relative_to(PACKAGE)).is_file() and
                               (target / f.relative_to(PACKAGE)).read_bytes() == f.read_bytes()
                               for f in PACKAGE.rglob("*") if f.is_file()):
        return
    op = "--upgrade" if target.exists() else "--install"
    subprocess.run(["kpackagetool6", "--type", "Plasma/Wallpaper", op, PACKAGE],
                   check=True, timeout=30)


def script_for(wallpaper, speed, paused):
    if not 10 <= speed <= 300:
        raise ValueError("Velocidade inválida.")
    if wallpaper.startswith("file:"):
        url = urlsplit(wallpaper)
        path = Path(unquote(url.path))
        if url.netloc or not path.is_absolute() or path.suffix.lower() != ".mp4" or not path.is_file():
            raise ValueError("Arquivo MP4 indisponível.")
    # Serialize every string as data, including file names with quotes or backslashes.
    return f"""
    var ds = desktops();
    for (var i = 0; i < ds.length; i++) {{
        var d = ds[i];
        d.wallpaperPlugin = {json.dumps(PLUGIN)};
        d.currentConfigGroup = ['Wallpaper', {json.dumps(PLUGIN)}, 'General'];
        d.writeConfig('Speed', {int(speed)});
        d.writeConfig('Paused', {json.dumps(bool(paused))});
        d.writeConfig('WallpaperId', {json.dumps(wallpaper)});
    }}
    print(ds.length);
    """


def apply(wallpaper, speed, paused):
    dbus = shutil.which("qdbus6") or shutil.which("qdbus-qt6")
    if not dbus:
        raise RuntimeError("Instale o qdbus6 para aplicar o wallpaper.")
    command = [dbus, "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell.evaluateScript"]
    script = script_for(wallpaper, speed, paused)
    try:
        count = subprocess.check_output([*command, "print(desktops().length)"], timeout=8,
                                        text=True, stderr=subprocess.PIPE).strip()
        if not count.isdigit() or int(count) < 1:
            raise RuntimeError("Nenhuma área de trabalho encontrada no Plasma.")
    except subprocess.CalledProcessError:
        raise RuntimeError("Abra o Native Wall em uma sessão do KDE Plasma 6.") from None
    install()
    result = subprocess.check_output([*command, script], timeout=12, text=True).strip()
    if result != count:
        raise RuntimeError("O Plasma não confirmou a alteração.")


if __name__ == "__main__":
    try:
        apply(sys.argv[1], int(sys.argv[2]), sys.argv[3] == "1")
    except (ValueError, OSError, RuntimeError, subprocess.SubprocessError) as error:
        sys.exit(str(error))
