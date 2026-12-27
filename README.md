# Project Face

You have five minutes to recreate a celebrity’s face from a photo. Pick the features, drag them into place, and see how closely your portrait matches the original. The game scores your work and shows you what to adjust next time.

**202 portraits** · **5 difficulty levels** · **Daily challenge** · **English and Russian**

[Download for Windows](https://github.com/umniychelvochkah/Project-Face/releases/tag/v0.4.2) · [Source code](#run-from-source) · [Руководство на русском](./README.ru.md)

![Project Face: reference photo, portrait and editing controls](./docs/game.png)

## Download for Windows x64

Choose **one** of the two builds below. You do not need Godot to play.

| Version 0.4.2 | Size | How to play |
| --- | ---: | --- |
| [Windows installer](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.2/Project-Face-Setup-0.4.2.exe) | 165 MiB | Run the installer and follow the prompts. No administrator rights required. |
| [Portable executable](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.2/Project-Face-0.4.2.exe) | 230 MiB | Save the file in a folder of your choice and run it directly. |

Both builds are unsigned. Windows may display an unknown publisher warning. To check your download, compare its SHA-256 hash with [SHA256SUMS.txt](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.2/SHA256SUMS.txt).

[All releases](https://github.com/umniychelvochkah/Project-Face/releases) · [Report a bug](https://github.com/umniychelvochkah/Project-Face/issues)

## Run from source

1. Download the [current source ZIP](https://github.com/umniychelvochkah/Project-Face/archive/refs/heads/main.zip) and extract it, or clone the repository.
2. Open **Godot 4.8**, choose **Import**, and select [project.godot](./project.godot) in the extracted folder.
3. Wait for Godot to import the assets, then press **F5** to play.

Use the `main` branch for the full project. The automatic **Source code** archives on the v0.4.2 release page refer to an earlier commit that did not include the game project.

### Build for Windows

Install the matching Godot export templates. From the folder containing `project.godot`, run:

```sh
godot --headless --import
godot --headless --export-release "Windows Desktop" "Project Face 0.4.2.exe"
```

The exported executable includes the game assets. To build the optional installer, extract portable NSIS 3.13 to `installer/vendor/nsis-3.13/` so that `Bin/makensis.exe` is inside it. Then run `installer\build.cmd` on Windows. The NSIS compiler is not bundled here.

## Credits and licenses

Built with [Godot Engine](https://godotengine.org/license/). For image authors, source links and adaptation licenses, see [Photo credits](./PHOTO_CREDITS.txt). The font and icon licenses are in [Third-party notices](./THIRD_PARTY.txt).
