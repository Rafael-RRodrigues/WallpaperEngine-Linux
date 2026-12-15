# Contributing to Native Wall

For a playback issue, include the output of `python3 nativewall.py --version`, your distribution, Qt and Plasma versions, GPU, session type and steps to reproduce. Mention whether the problem affects the gallery, the desktop or both. Remove personal paths from logs and keep licensed content out of issues and commits.

## Branch workflow

`dev` is the integration trunk. Start each version from the latest `dev` and keep its changes together on `version/<number>`. For example, to start a new alpha, run

```sh
git switch dev
git pull --ff-only origin dev
git switch -c version/0.2.0-alpha.2
git push -u origin HEAD
```

1. Develop the version on its branch. Update the plugin metadata, changelog and package examples before integration.
2. Merge the finished version into `dev`. When using a pull request, select `dev` as the base.
3. Run the [tests](#test-a-change) and [AppImage checks](#build-the-appimage) on the merged `dev` commit. Record its SHA with `git rev-parse HEAD`. If a check fails, fix it on the version branch, merge again and repeat the checks.
4. Promote the tested commit to `main` with a fast-forward. If `dev` has moved, use the recorded SHA or test the newer commit before promoting it.

Tag versions on `main` when ready to distribute. Publishing the AppImage is a separate manual step.

## Test a change

Run the unit tests from the repository root. They require only Python and use temporary files.

```sh
python3 -m unittest discover -s tests -v
```

For integration tests, use the [source requirements](README.md#run-from-source) and a graphical session. The following commands create three local test clips without Steam, build the library and exercise the gallery and the video player. Adjust the Qt bin directory for your system.

```sh
export QT6_BIN=/usr/lib/qt6/bin
mkdir -p build
for i in 1 2 3; do
    ffmpeg -nostdin -n -loglevel error -f lavfi -i testsrc2=size=640x360:rate=24 \
        -t 6 -c:v libx264 -pix_fmt yuv420p "build/sample-$i.mp4"
done
python3 nativewall.py build --root build/empty \
    --video build/sample-1.mp4 --video build/sample-2.mp4 --video build/sample-3.mp4
"$QT6_BIN/qmltestrunner" -input tests/tst_gallery.qml
"$QT6_BIN/qml" tests/Video.qml
```

The gallery test uses a mock Plasma connection. The video test checks playback, silence, pause, speed and looping. It writes two frames per clip under `build/`. For the optional scene tests, use `python3 tests/check.py --root "/path/to/wallpaper_engine"` with all three original scene directories. This checks that each scene moves and then stays still when paused.

## Build the AppImage

Use an x86_64 Linux machine with the source build tools, Bash, curl, desktop-file-utils, librsvg (`rsvg-convert`), squashfs-tools and GNU coreutils. Build against the Qt version you intend to support.

```sh
bash packaging/appimage/build.sh
cd dist
sha256sum -c NativeWall-0.2.0-alpha.1-x86_64.AppImage.sha256
./NativeWall-0.2.0-alpha.1-x86_64.AppImage --appimage-extract-and-run --version
```

The script downloads the [Type 2 runtime](https://github.com/AppImage/type2-runtime/commit/fedfad51acc2860b2916a1eef32ba4a500ff31ef) and verifies its SHA-256 digest. For offline builds, set `APPIMAGE_RUNTIME` to the absolute path of the same runtime. When updating the runtime, update the asset ID, digest, source reference and license together.

The build starts with an empty library. Each launch discovers local files in a temporary workspace. The plugin installed by Plasma keeps its own library under the user's data directory. Never distribute `build/package/`, which contains machine-specific media paths.

Before sharing a build, verify that the gallery opens, plays a local MP4 and applies the wallpaper in a test Plasma session. Close the gallery and check that playback continues. Record the Qt version and distribution used for testing alongside the AppImage and checksum.
