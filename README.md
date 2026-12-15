# Native Wall · v0.1.0

Native Wall plays three unpacked Wallpaper Engine scenes on KDE Plasma 6. Qt Quick renders the layers directly inside Plasma on Wayland. The preview uses the same renderer in a regular window. Neither mode needs Steam running, Wine, Proton, a screen capture service or a background daemon.

## Try it

Use Python 3.10+, Qt 6 Quick with the `qml` runner, Qt Shader Tools with `qsb`, and KDE Plasma 6 with `kpackagetool6`. On CachyOS the Qt tools live under `/usr/lib/qt6/bin`. Set `QT6_BIN` to that directory on systems with a different tool layout.

Keep your licensed Wallpaper Engine installation outside Git. Place its folder at `wallpaper_engine/` in the working directory or pass its location explicitly. Native Wall reads the three projects under `projects/defaultprojects/` and requires their original PNGs.

```sh
python3 nativewall.py preview --root "/path/to/wallpaper_engine"
```

Omit `--root` when using the local default. Select a scene with the dropdown or arrow keys. Space pauses and resumes. Escape closes the preview.

## Add to Plasma

```sh
python3 nativewall.py install --root "/path/to/wallpaper_engine"
```

This installs or updates the plugin for your user. In the desktop wallpaper settings, select **Native Wall**, choose a scene, and apply. You can adjust speed, brightness, the frame limit and pause state. Eagle Flag also has three color controls.

Keep the original images in place. If you move the installation, run the install command again with its new location. To uninstall, select another wallpaper first and run `python3 nativewall.py remove`.

## Scene support

| Scene | Native effects |
| --- | --- |
| Eagle Flag | Animated fabric, weave, shading and three tint controls |
| Beach | Flowing water, drifting clouds and palm movement |
| Deep Space | A base image with three drifting galaxy textures |

These effects are approximations. The renderer uses its own shader and alpha compositing. For example, the cloud layer uses normal transparency in place of additive blending. Version 0.1 requires all three project layouts tested with Wallpaper Engine 2.9.23. It does not load Workshop packages, binary textures, 3D models, arbitrary custom shaders, scripts, web or video wallpapers.

## Development

`python3 nativewall.py build` follows the project, scene, model and material JSON files. It validates the layer profiles, records local image URLs and bakes the GLSL shader into a Qt shader package. The resulting `build/package/` is specific to this computer. Python only runs during setup or preview launch.

Run `python3 tests/check.py` in a graphical session to render nine frames. The test checks for motion followed by a stable paused image for each scene. It also accepts `--root`. Captures remain under `build/`.

The repository contains only the player, its build tools and tests. Wallpaper Engine and its artwork belong to their respective owners. This is an independent project.
