# Native Wall

Native Wall plays silent MP4 wallpapers and three unpacked Wallpaper Engine scenes on KDE Plasma 6. Qt Quick renders the layers directly inside Plasma on Wayland. The preview uses the same renderer in a regular window. Neither mode needs Steam running, Wine, Proton, a screen capture service or a background daemon.

## Open the gallery

```sh
python3 nativewall.py
```

The Portuguese interface lists supported scenes and local Steam Workshop videos. No Steam download is triggered. Click a thumbnail or press the arrow keys to preview. **Abrir MP4** adds a clip to the current session. Space pauses playback. F11 or a double click toggles full screen. Escape leaves full screen or closes the window.

**Aplicar no Plasma** asks for confirmation before installing or updating the plugin for your user and applying the selected wallpaper, speed and pause state across Plasma desktops and monitors. Keep the source files in place. To use another wallpaper, choose it in Plasma's wallpaper settings.

```sh
python3 nativewall.py shortcut
```

This creates a local **Native Wall.desktop** shortcut in the checkout. Recreate it if you move the checkout. For a scene-only preview without Steam discovery use `python3 nativewall.py preview`.

## Requirements

Use Python 3.10+, Qt 6 Quick with the `qml` runner, Qt Shader Tools with `qsb`, and KDE Plasma 6 with `kpackagetool6`. On CachyOS the Qt tools live under `/usr/lib/qt6/bin`. Set `QT6_BIN` to that directory on systems with a different tool layout.

The first launch builds a small Qt launcher under `build/` using Qt 6 development files, `moc`, `pkg-config` and a C++17 compiler. If unavailable, the gallery falls back to the Qt QML runner in preview mode. Applying a selection from the window requires `qdbus6` and a running Plasma 6 session.

For videos, install the Qt 6 Multimedia QML module and its FFmpeg backend. The preview opens the first video in the list. To use the default Steam library or an individual file, run one of these commands.

```sh
python3 nativewall.py preview --workshop
python3 nativewall.py preview --video "/path/to/movie.mp4"
```

Use `--workshop "/path/to/steamapps/workshop/content/431960"` for a different Steam library. The importer reads local video manifests only. Repeat `--video` to add multiple files. Videos fill the screen with a center crop, loop silently, and support pause and playback speed. The decoder controls video frame rate. Qt may use software decoding, which can increase CPU usage for 4K video.

To include the original three scenes, place your licensed installation at `wallpaper_engine/` in the repository or specify its location. Missing scenes are skipped. You can also combine `--root` with the video options.

```sh
python3 nativewall.py preview --root "/path/to/wallpaper_engine"
```

Omit `--root` when using the local default.

## Add to Plasma

```sh
python3 nativewall.py install --workshop
```

Use the same flags as your preview to install or update your selection. Repeat the command after changing your subscriptions. In the desktop wallpaper settings, select **Native Wall**, choose a wallpaper, and apply. The three scenes have additional brightness and frame limit controls. Eagle Flag also has three color controls.

Keep the original images and MP4 files in place. If you move the installation, run the install command again with its new location. To uninstall, select another wallpaper first and run `python3 nativewall.py remove`.

## Scene support

| Scene | Native effects |
| --- | --- |
| Eagle Flag | Animated fabric, weave, shading and three tint controls |
| Beach | Flowing water, drifting clouds and palm movement |
| Deep Space | A base image with three drifting galaxy textures |

These effects are approximations. The renderer uses its own shader and alpha compositing. For example, the cloud layer uses normal transparency in place of additive blending. The scene profiles were tested with Wallpaper Engine 2.9.23. The player skips packaged scenes (`.pkg`), binary textures, 3D models, arbitrary custom shaders, scripts and web wallpapers.

## Development

`python3 nativewall.py build` follows the project, scene, model and material JSON files. It validates the layer profiles, records local image URLs and bakes the GLSL shader into a Qt shader package. The resulting `build/package/` is specific to this computer. Python handles setup, launch and explicit changes to the Plasma wallpaper. Playback runs in Qt.

Run `python3 -m unittest discover -s tests` to check video discovery without Steam or a display.

After building a library with at least three items, run `/usr/lib/qt6/bin/qmltestrunner -input tests/tst_gallery.qml` to test the gallery. This test substitutes a mock for the Plasma integration.

With a graphical session, build a selection of moving clips at least four seconds long. Run the video test using the Qt 6 QML runner.

```sh
python3 nativewall.py build --workshop
/usr/lib/qt6/bin/qml tests/Video.qml
```

The test checks playback, silence, pause, speed and looping by seeking near the end of each clip. It saves two frames per clip under `build/movie-*.png` for visual comparison.

With all three original scenes present, run `python3 tests/check.py` in a graphical session to render nine frames. The test checks for motion followed by a stable paused image for each scene. It also accepts `--root`. Captures remain under `build/`.

The repository contains only the player, its build tools and tests. Wallpaper Engine and its artwork belong to their respective owners. This is an independent project.
