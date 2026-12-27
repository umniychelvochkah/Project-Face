# Project Face

You have five minutes to recreate a celebrity’s face from a photo. Pick the features, drag them into place, and see how closely your portrait matches the original. The game scores your work and shows you what to adjust next time.

**202 portraits** · **5 difficulty levels** · **Daily challenge** · **English and Russian**

[Download for Windows](https://github.com/umniychelvochkah/Project-Face/releases/tag/v0.4.3) · [Source code](#run-from-source) · [Руководство на русском](./README.ru.md)

![Project Face: reference photo, portrait and editing controls](./docs/game.png)

## What’s new in 0.4.3

Open **Levels** to browse the 202 campaign portraits. Replay a completed level to improve your best score without changing your campaign progress or daily streak. Each completed level shows up to three stars. Hover over it to see your exact percentage.

## Download for Windows x64

Choose **one** of the three builds below. You do not need Godot to play.

| Version 0.4.3 | Size | How to play |
| --- | ---: | --- |
| [Windows installer (RU/EN)](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.3/Project-Face-Setup-0.4.3-RU-EN.exe) | 165 MiB | Choose English or Russian for the setup wizard. The game language is set separately. |
| [Original Windows installer](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.3/Project-Face-Setup-0.4.3.exe) | 165 MiB | Run the installer and follow the prompts. No administrator rights required. |
| [Portable executable](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.3/Project-Face-0.4.3.exe) | 230 MiB | Save the file in a folder of your choice and run it directly. |

All three builds are unsigned. Windows may display an unknown publisher warning. Check the RU/EN installer against [SHA256SUMS-RU-EN.txt](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.3/SHA256SUMS-RU-EN.txt). For the original installer and portable build, use [SHA256SUMS.txt](https://github.com/umniychelvochkah/Project-Face/releases/download/v0.4.3/SHA256SUMS.txt).

[All releases](https://github.com/umniychelvochkah/Project-Face/releases) · [Report a bug](https://github.com/umniychelvochkah/Project-Face/issues)

## Run from source

1. Download the [current source ZIP](https://github.com/umniychelvochkah/Project-Face/archive/refs/heads/main.zip) and extract it, or clone the repository.
2. Open **Godot 4.8**, choose **Import**, and select [project.godot](./project.godot) in the extracted folder.
3. Wait for Godot to import the assets, then press **F5** to play.

### Build for Windows

Install the matching Godot export templates. From the folder containing `project.godot`, run:

```sh
godot --headless --import
godot --headless --export-release "Windows Desktop" "Project Face 0.4.3.exe"
```

The exported executable includes the game assets. To build the optional installer, extract portable NSIS 3.13 to `installer/vendor/nsis-3.13/` so that `Bin/makensis.exe` is inside it. Then run `installer\build.cmd` on Windows. The current build script creates `Project Face Setup 0.4.3 RU-EN.exe`. The NSIS compiler is not bundled here.

## Credits and licenses

Built with [Godot Engine](https://godotengine.org/license/). For image authors, source links and adaptation licenses, see [Photo credits](./PHOTO_CREDITS.txt). The font and icon licenses are in [Third-party notices](./THIRD_PARTY.txt).
