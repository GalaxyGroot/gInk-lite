# gInk-lite

Draw on your screen with a pen or mouse during a presentation, a meeting or an online class.
Press a hotkey, draw, press **Esc**, and everything is gone again.

gInk-lite is an improved version of [gInk](https://github.com/geovens/gInk) by Weizhi Nai.

**Windows only** (32-bit and 64-bit).

## Download

1. Open the [Releases page](../../releases) and download the zip for your Windows:
   - `gInk-v…-win-x64.zip` for 64-bit Windows (most computers),
   - `gInk-v…-win-x86.zip` for 32-bit Windows.
2. Unzip it anywhere you like (no installer needed).
3. Run `gInk.exe`. A red pen icon appears in the system tray.

## Use

- **Start drawing:** press `Ctrl + Alt + G`, or click the tray icon.
- **Stop:** press `Esc`, or click the **X** on the toolbar.
- **Settings:** right-click the tray icon, then **Options**.

| Action | Default hotkey |
|---|---|
| Start drawing | `Ctrl + Alt + G` |
| Choose a pen | `1` … `9` |
| Eraser | `E` |
| Show / hide ink | `V` |
| Undo / redo | `Ctrl + Z` / `Ctrl + Y` |
| Snapshot of an area (saved and copied to the clipboard) | `Ctrl + Alt + S` |

All hotkeys can be changed in **Options → Hotkeys**.

### Pen thickness and cursor size

- **Mouse wheel:** scroll while drawing to change the thickness and the cursor size together.
- **Thickness button on the toolbar:** shows the current value. Click it to open a slider.
- Cursor size (percent of the standard Windows cursor) and toolbar height, color, icon color and slide speed are in **Options → General**.

## What is new compared with gInk 1.1

- Works on a second monitor (and more), with different display scaling.
- Thickness slider with a value, and mouse wheel control.
- Arrow cursor size, toolbar height, colors and show/hide speed options.
- Erasing can be undone; faster drawing; several crash and handle-leak fixes.
- Snapshots are saved correctly to a folder you choose, and errors are shown instead of silently ignored.

## Requirements

- Windows with the **.NET Framework 3.5** feature. On Windows 10 and 11 it is built in; Windows asks to turn it on the first time you start gInk.
- Tested on **Windows 11**. Other Windows versions have not been tested.

## Build it yourself

You only need Windows with the .NET Framework 3.5 feature turned on (no Visual Studio):

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1 -Platform x64   # or x86
```

The result is in `dist\gInk-x64` (or `dist\gInk-x86`).

GitHub builds both versions automatically (see `.github/workflows/build.yml`).
To publish a release, change the version in `src/Properties/AssemblyInfo.cs`, then push a tag that matches it, for example `v1.3` (or `v1.3.1` for a patch).

## Credits and license

- gInk © 2016-2020 Weizhi Nai: <https://github.com/geovens/gInk>
- Updated and improved by galaxygroot.
- Some button icons are designed by Freepik.com.

Licensed under the [MIT License](LICENSE).
