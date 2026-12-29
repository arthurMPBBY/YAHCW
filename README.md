<div align="center">

# YAHCW

[![BloodPkg](https://bloodpkg.org/badge/arthurmpbby/yahcw.svg)](https://bloodpkg.org/pkg/arthurmpbby/yahcw/)

**Yet Another Hot Corners for Windows, written entirely in [Blood](https://github.com/anomalyco/blood).**

Throw the pointer into a corner. Every window flies into place, live.

[Português](README.pt-BR.md)

![Windows fly into a grid, a search narrows them to one, and Enter goes to it](docs/demo.gif)

</div>

## What it does

- **Live overview.** The windows on the grid are the real ones, still playing and scrolling, drawn by the Windows compositor.
- **Search by typing.** No box to click. Accents do not matter.
- **Monitor brightness**, sent to the monitor itself over DDC/CI.
- **Volume and sound output**, one click to go from speakers to headphones.
- **Quiet when it should be.** Corners do nothing while a mouse button is down, while a game holds the pointer, or while Windows asks for permission.

![The overview with five windows, brightness, volume and sound outputs](docs/overview.png)

One `.exe`. No .NET, no Electron, no helper process, no installer.

## Numbers

Measured on a Ryzen 5 5600 with one 1080p 240 Hz monitor, against the C# version this one replaces.

| | Blood | C# / WinForms |
|---|---:|---:|
| Private memory, idle after start | **7.6 MB** | 24 to 25 MB |
| Private memory after 8 openings | **22 MB** | 30 MB |
| CPU, idle | 0% | 0% |
| Size | 1.1 MB | **0.12 MB**, plus .NET and a second program for brightness |

From the pointer touching the corner to the overview having the keyboard: **177 ms** median of 8, of which 120 ms is the rest you choose in `dwellMs`. While open it holds about 43 MB. After 40 openings in a row, memory and handles stayed level.

## Use it

**[Download YAHCW.exe](https://github.com/arthurMPBBY/YAHCW/releases/latest/download/YAHCW.exe)** and run it. It lives in the tray. The file is not signed, so Windows may warn you the first time. You can also [build it yourself](#build).

| | |
|---|---|
| Upper left or lower right corner, or `Ctrl+Alt+Space` | Open the overview |
| Type | Search |
| Arrows, `Tab`, wheel | Move between windows |
| `Enter` or click | Go to the window |
| Middle click or `Ctrl+W` | Close the window |
| Wheel over a slider | Brightness or volume |
| `Esc` | Clear the search, then leave |

If another program already has the shortcut, YAHCW tries `Ctrl+Shift+Space` and tells you.

The interface is in Portuguese when Windows is, and in English everywhere else.

## Settings

Tray menu, **Edit settings**. The file is `yahcw.config.json` beside the program if there is one there, otherwise in `%LOCALAPPDATA%\YAHCW`. Files from version 1 still work.

| Key | Default | |
|---|---|---|
| `corners` | `["TopLeft", "BottomRight"]` | Also `TopRight` and `BottomLeft` |
| `dwellMs` | `120` | How long the pointer rests before it opens |
| `triggerSizePx` | `2` | Size of the corner |
| `rearmDistancePx` | `24` | How far to leave before it can open again |
| `cooldownMs` | `0` | Extra pause between two openings |
| `hotkeyEnabled` | `true` | |
| `hotkeyModifiers`, `hotkeyKey` | `Ctrl+Alt`, `Space` | |
| `motionPercent` | `100` | Length of the animations. `0` turns them off |
| `blockedProcesses` | `[]` | Programs that silence the corners while in front |

## Build

You need [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22), LLVM, the Visual Studio C++ Build Tools and PowerShell 7.

```powershell
blood test
pwsh scripts/build.ps1   # dist\YAHCW.exe
```

After adding a Windows function, run `sh scripts/symbols.sh`: Blood wants every foreign symbol listed in `package.blood`.

## How it works

| | |
|---|---|
| `core/` | Geometry, corners, settings and the grid. No Windows in here, so it is all tested |
| `win/` | Everything that talks to Windows: DWM, DDC/CI, Core Audio, GDI, tray |
| `ui/` | A small CPU canvas and the text |
| `overview.blood` | The screen: animation, painting, search, mouse |
| `worker.blood` | Slow devices, on their own threads, so they never hold a frame |

The window is prepared while hidden, during the rest in the corner, and then shown in one compositor step. DWM moves the live thumbnails, so the program itself only paints what is around them.

## Limits

- Tested on Windows 11 with a single monitor at 100% scale. Several monitors, other scales and Windows 10 should work but nobody has checked yet.
- Changing the sound output uses `IPolicyConfig`, which Microsoft does not document and could change.
- Brightness needs a monitor with DDC/CI on. Laptop panels usually do not have it.
- It does not appear over games in exclusive fullscreen.
- Blood is pre-alpha. This builds with 0.0.22 exactly.

The C# version is [in the history](https://github.com/arthurMPBBY/YAHCW/tree/8d9c74a). Code adapted from [vein](https://github.com/p-otero/vein) is credited in [THIRD_PARTY.md](THIRD_PARTY.md).

## License

[MIT](LICENSE).
