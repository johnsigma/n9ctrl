# N9Ctrl

**Control the AKG N9 Hybrid headphones from Windows and Linux, through the 2.4 GHz USB dongle.**

[Português (Brasil)](README.pt-BR.md)

The official AKG app only runs on phones. N9Ctrl is a small tray app for Windows and Linux that talks
to the headset through the USB dongle it ships with, so you can change noise control and most
other settings without picking up your phone.

## Available for Windows and Linux

| | Windows | Linux |
|---|---|---|
| **System** | Windows 10 and 11 | KDE Plasma (developed on Kubuntu 26.04, Wayland) |
| **Download** | `N9Ctrl.exe` | `n9ctrl_<version>_all.deb` |
| **Install** | [Windows guide](#windows) | [Linux guide](#linux-kde-plasma) |
| **Battery in the tray** | Bar under the headset icon | Percentage under the headset icon |
| **Language** | English or Portuguese, in Settings | Follows the system (English or Portuguese) |

Downloads are on the [Releases](../../releases) page. Both versions have the same look and the same headset controls.

| Windows | Linux |
|---|---|
| ![Noise tab on Windows](docs/img/noise.png) | ![Noise tab on Linux](docs/img/linux.png) |

> **Unofficial project.** Not affiliated with, endorsed by or supported by AKG or HARMAN.
> "AKG" and "N9 Hybrid" are trademarks of their owners and are used only to describe
> compatibility. Use at your own risk.

## Features

- Noise control: ANC, Ambient and Off, plus ANC / ambient level sliders
- Adaptive ANC and auto compensation
- Left/right balance
- Hi-Res audio, spatial sound, low-volume dynamic EQ, max volume limit
- Call mode settings: profile, sound settings, voice settings, sound level optimizer
- Auto power-off, voice prompts, Smart Talk
- Battery level in the tray icon, low-battery notification
- Stays in sync: changes made with the headset buttons or the phone app show up within seconds
- Some features that the official app hides while Hi-Res is on (spatial sound, low-volume EQ)
  can be toggled — the headset accepts them

| Audio | Voice & system |
|---|---|
| ![Audio tab](docs/img/audio.png) | ![Voice tab](docs/img/voice.png) |

On Windows, the interface is in English by default and also available in Brazilian Portuguese (Settings → Language). On Linux it follows the system language. The tray menu uses the same language.

## Requirements

- **Windows:** Windows 10 or 11 (with the WebView2 runtime, included in Windows 11)
- **Linux:** KDE Plasma (tested on Kubuntu 26.04)
- AKG N9 Hybrid with its USB dongle plugged in (the headset must be connected to the dongle)

## Install

### Windows

**Option 1 — executable:** download `N9Ctrl.exe` from the
[Releases](../../releases) page and run it. Windows SmartScreen may warn about an unsigned app.

**Option 2 — from source:** install [Python 3.10–3.13](https://www.python.org/downloads/),
download this repository and double-click `run.bat`. The first run creates a virtual
environment and installs the dependencies. Use `run-debug.bat` to see errors in a console.

To build the executable yourself, run `run.bat` once and then `build.bat`
(output: `dist\N9Ctrl.exe`). Pushing a `v*` tag also builds it on GitHub Actions.

### Linux (KDE Plasma)

The Linux version is a native Qt Quick app with the same look as the Windows version. It follows
the system language and shares only the protocol code (`n9core.py`) and the fonts. Developed on Kubuntu 26.04 (Wayland).

Download `n9ctrl_<version>_all.deb` from the [Releases](../../releases) page and install it:

```bash
sudo apt install ./n9ctrl_*_all.deb
```

The package includes a udev rule that lets the user of the active session open the dongle without
root. Any program in that session can then talk to the dongle, not only N9Ctrl.

To run from source, install the dependencies and the rule, then plug the dongle in again:

```bash
sudo apt install python3-hid python3-pyqt6 python3-pyqt6.qtqml python3-pyqt6.qtquick \
  qml6-module-qtquick-window qml6-module-qtquick-layouts qml6-module-qtquick-templates qml6-module-qtquick-controls qt6-svg-plugins
sudo install -m 644 packaging/linux/70-n9ctrl.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
python3 linux/n9ctrl.py
```

`packaging/linux/build-deb.sh` builds the package into `dist/`. Settings are kept in
`~/.config/n9ctrl` and the log in `~/.local/state/n9ctrl`. The tray icon shows the battery
percentage.

## How it works

The dongle exposes a vendor HID channel that carries Airoha **RACE** commands to the headset.
Both versions use [hidapi](https://github.com/trezor/cython-hidapi) for that channel. The Windows version uses
[pywebview](https://pywebview.flowrl.com/) for the window and
[pystray](https://github.com/moses-palmer/pystray) for the tray icon; the Linux version uses Qt Quick (PyQt6) for both.
The commands are documented in [docs/PROTOCOL.md](docs/PROTOCOL.md).

On Windows, settings and a small rotating log are kept in `%APPDATA%\N9Ctrl`.

## Safety

N9Ctrl only uses commands that were tested by setting a value, reading it back and restoring it.
It does **not** touch pairing, factory reset, firmware updates, gesture mapping or custom EQ
(those write to the headset's non-volatile memory). Changing Hi-Res audio restarts the headset;
the app asks before doing it.

## Not supported (yet)

- Custom 10-band EQ and EQ presets
- Left button cycle customization (gestures)
- Charging while listening — the headset turns audio off while charging; this is a firmware
  decision and is not controllable over the dongle
- Bluetooth-only features of the official app (auto play/pause, Smart Audio & Video)

## License

[MIT](LICENSE). Fonts in `ui/fonts` are under the SIL Open Font License 1.1.
