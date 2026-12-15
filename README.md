# Native Wall

**0.2.0-alpha.1** · KDE Plasma 6 · Qt Quick · [MIT](LICENSE)

Preview a local MP4, pick a video from your Steam Workshop library, or bring one of three Wallpaper Engine scenes to your Plasma desktop. The wallpaper keeps playing after you close the gallery. Plasma renders it directly, without a separate background service, Wine or Proton.

**Alpha status** — Tested on CachyOS with Plasma 6 and Wayland. The gallery is in Brazilian Portuguese. Playback is silent. Other desktops and Plasma 5 are unsupported.

[Run from source](#run-from-source) · [Use an AppImage](#use-an-appimage) · [Supported media](#supported-media) · [Build and test](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)

## Run from source

Install Python 3.10+, Qt 6 Quick, Qt Quick Controls and Dialogs, Qt Shader Tools (`qsb`), Qt Multimedia with its FFmpeg backend, and KDE Plasma 6. Applying a wallpaper requires `kpackagetool6` and `qdbus6` or `qdbus-qt6` on your PATH.

On first launch, Native Wall builds a small launcher using a C++17 compiler, Qt 6 development files, `moc` and `pkg-config`. If these tools are unavailable, the Qt 6 `qml` runner can open the gallery in preview mode. Set `QT6_BIN` if the Qt tools are outside the standard locations.

From a writable checkout, run

```sh
python3 nativewall.py
```

1. Pick a thumbnail or click **Abrir MP4** to open a local file. You can try a video without Steam or Wallpaper Engine.
2. Adjust speed and playback. The arrow keys switch wallpapers, Space pauses, F11 toggles full screen and Ctrl+O opens a file.
3. Click **Aplicar no Plasma** and confirm. This installs or updates the plugin for your user and applies the current selection, speed and pause state to **all Plasma desktops and monitors**.

Keep the original files in place. Native Wall stores references to them. An MP4 added through the file picker stays in the gallery for the current session and can still play on the desktop after you close the window.

To create a desktop shortcut in the checkout, run `python3 nativewall.py shortcut`. Recreate it if you move the folder.

## Use an AppImage

If you have the alpha AppImage and its matching checksum, run these commands in the download directory.

```sh
sha256sum -c NativeWall-0.2.0-alpha.1-x86_64.AppImage.sha256
chmod +x NativeWall-0.2.0-alpha.1-x86_64.AppImage
./NativeWall-0.2.0-alpha.1-x86_64.AppImage
```

If FUSE is unavailable, append `--appimage-extract-and-run` to the launch command.

The x86_64 package includes the launcher and compiled shader. **It still uses the system Python, Qt and Plasma tools.** A build made with Qt 6.12 requires a compatible Qt installation. On distributions with older Qt versions, try [building locally](CONTRIBUTING.md#build-the-appimage) against your own Qt installation.

## Supported media

| Source | What works in this alpha |
| --- | --- |
| Local and Workshop MP4 files | Silent looping video, center crop, pause and speed controls |
| Eagle Flag | Animated fabric, weave, shading and three tint controls |
| Beach | Flowing water, drifting clouds and palm movement |
| Deep Space | A background image and three drifting galaxy textures |

Video decoding depends on system codecs and GPU support. Software decoding can increase CPU usage for 4K clips. Scene effects are approximations tested with Wallpaper Engine 2.9.23. Packaged scenes (`.pkg`), binary textures, 3D models, arbitrary shaders, scripts and web wallpapers are outside the scope of this alpha.

### Choose a library

The gallery looks for locally installed video projects in Steam Workshop folder `431960`. It reads manifests and thumbnails without downloading subscriptions. For another Steam library, pass its Workshop folder.

```sh
python3 nativewall.py --workshop "/path/to/steamapps/workshop/content/431960"
```

To include the three scene profiles, use your licensed Wallpaper Engine installation. The source checkout looks in `wallpaper_engine/` by default. The AppImage checks the default native Steam installation. You can specify the directory explicitly in either case.

```sh
python3 nativewall.py --root "/path/to/steamapps/common/wallpaper_engine"
python3 nativewall.py preview --video "/path/to/movie.mp4"
```

Repeat `--video` for multiple clips. Combine it with `--workshop` to include Workshop videos as well.

## Manage the Plasma plugin

To install the plugin without opening the gallery, run `python3 nativewall.py install --workshop`. You can also pass `--root` and `--video`. Open Plasma's wallpaper settings and select **Native Wall**. To refresh the list after moving files or changing subscriptions, repeat the install command or apply a wallpaper from the gallery again.

To uninstall, first select a different wallpaper type in Plasma. Then run `python3 nativewall.py remove` or launch the AppImage with `remove`. Deleting the AppImage alone leaves the installed plugin in place.

## License

Native Wall is an independent project released under the [MIT License](LICENSE). Wallpaper Engine, Workshop content and other third-party assets remain the property of their respective owners. No wallpapers or proprietary application files are included. The [AppImage runtime](packaging/appimage/LICENSE.runtime) and system dependencies retain their own licenses.
