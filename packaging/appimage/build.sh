#!/usr/bin/env bash
# Build the x86_64 Plasma edition using the host Qt and Python runtimes.
set -euo pipefail
cd "$(dirname "$0")/../.."
[[ $(uname -m) == x86_64 ]] || { echo "Expected an x86_64 build host" >&2; exit 1; }

mkdir -p build dist
work=$(mktemp -d "$PWD/build/appimage.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
app="$work/NativeWall.AppDir"
src="$app/usr/share/native-wall"
assets=packaging/appimage
mkdir -p "$src/ui" "$src/package/contents/"{ui,config} "$app/usr/bin"

# AppImage/type2-runtime at fedfad51acc2860b2916a1eef32ba4a500ff31ef.
# A local copy can be supplied if the upstream continuous asset has rotated.
runtime=${APPIMAGE_RUNTIME:-"$work/runtime"}
if [[ -z ${APPIMAGE_RUNTIME:-} ]]; then
    curl -fsSL --retry 2 -H 'Accept: application/octet-stream' \
        https://api.github.com/repos/AppImage/type2-runtime/releases/assets/657374641 \
        -o "$runtime"
fi
digest=617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46
echo "$digest  $runtime" | sha256sum -c -

# Copy only the templates. The generated library contains local media paths.
cp LICENSE nativewall.py videos.py desktop.py Preview.qml "$src/"
cp ui/{ActionButton,Glyph}.qml "$src/ui/"
cp package/metadata.json "$src/package/"
cp package/contents/config/main.xml "$src/package/contents/config/"
cp package/contents/ui/{Library.js,SceneView.qml,VideoLayer.qml,config.qml,main.qml} "$src/package/contents/ui/"
cp "$assets/LICENSE.runtime" "$app/"
install -m755 "$assets/AppRun" "$app/AppRun"
ln -s ../../AppRun "$app/usr/bin/native-wall"
desktop-file-validate "$assets/native-wall.desktop"
cp "$assets/native-wall.desktop" "$app/"
rsvg-convert "$assets/native-wall.svg" > "$app/native-wall.png"
ln -s native-wall.png "$app/.DirIcon"

python3 - "$work" "$src" <<'PY'
from pathlib import Path
import shutil
import sys
import desktop
import nativewall

work, src = map(Path, sys.argv[1:])
shutil.copy2(desktop.launcher(work), src / "native-wall-launcher")
nativewall.bake_shader(src / "package/contents/ui/layer.frag.qsb")
PY
version=$(python3 -c 'import json; print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
name="NativeWall-$version-x86_64.AppImage"
mksquashfs "$app" "$work/payload" -comp gzip -noappend -all-root -no-progress -quiet
cat "$runtime" "$work/payload" > "$work/$name"
chmod 755 "$work/$name"
[[ $("$work/$name" --appimage-extract-and-run --version) == "Native Wall $version" ]]
mv "$work/$name" dist/
(cd dist && sha256sum "$name" > "$name.sha256")
echo "Created dist/$name and dist/$name.sha256"
