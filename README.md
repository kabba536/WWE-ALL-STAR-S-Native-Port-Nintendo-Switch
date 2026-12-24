<p align="center">
  <img src="images/banner.jpg" alt="WWE All Stars, native port for Nintendo Switch, by Kabba536" width="100%">
</p>

<h1 align="center">WWE All Stars Native Port for Nintendo Switch</h1>

<p align="center">
  <b>Port by Kabba (<a href="https://github.com/kabba536">@kabba536</a>)</b> · <a href="README_PT.md">Ler em português</a> · <a href="INSTALL_ES.md">Instalación en español</a>
</p>

<p align="center">
  <a href="#requirements"><img src="https://img.shields.io/badge/platform-Nintendo_Switch-e60012?style=for-the-badge" alt="Platform: Nintendo Switch"></a>
  <a href="https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/latest"><img src="https://img.shields.io/badge/release-v1.0.0-2ea44f?style=for-the-badge" alt="Release: v1.0.0"></a>
  <a href="#performance"><img src="https://img.shields.io/badge/60_FPS-stock_clocks-f0a500?style=for-the-badge" alt="60 FPS at stock clocks"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-1f6feb?style=for-the-badge" alt="License: GPL-3.0"></a>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#download">Download</a> ·
  <a href="#performance">Performance</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#support-the-project">Support</a> ·
  <a href="#credits">Credits</a>
</p>

---

**wwenx** is a native port of *WWE All Stars* for Nintendo Switch, based on the static recompilation of the original Xbox 360 executable.

Legends and Superstars meet in the ring directly on Nintendo Switch hardware, with a native rendering pipeline, a custom in-game settings menu and a steady 60 FPS at stock clock speeds.

No game files are included. You must provide your own legitimate copy of *WWE All Stars* for Xbox 360 and Title Update 2.

> [!IMPORTANT]
> **wwenx v1.0.0 is the definitive version.** The port is complete and fully playable, with no known bugs.
>
> - **New boot screen**: the project logos and the legal notice, shown before the game starts.
> - **A steady 60 FPS at stock clock speeds**, in docked and handheld mode. Overclocking is not required.
> - **Light/dark flashes fixed.** Entrances, finishers, KOs and the loading screen no longer flash between brightness levels.
> - **2,024 precompiled shaders** embedded in the NRO: every shader from the game's packages plus the five the game generates at runtime.
> - **Custom in-game menu** opened with **L + R + D-PAD UP**.
> - **Dynamic resolution** targeting 720p docked (576–720p) and 540–720p handheld, with 4x MSAA on by default.

https://github.com/user-attachments/assets/985ebe61-67a5-4489-bde7-6549e4bb86a6

<img src="images/match_clip.webp" alt="John Cena against Rey Mysterio, recorded on a Nintendo Switch" width="100%">

<p align="center"><i>Recorded on a Nintendo Switch.</i></p>

## Fan trailer

<p align="center">
  <a href="https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/raw/main/images/wwenx_fan_trailer.mp4"><img src="images/trailer.jpg" alt="Watch the fan trailer" width="80%"></a>
</p>

<p align="center"><i>Click the picture to download the video (MP4, 10 MB). Fan-made and unofficial. Scenes marked "Captured on Nintendo Switch" come from this port; the other matches come from the original game's own video, and the music from its 2011 trailer.</i></p>

## Screenshots

All pictures were captured on a Nintendo Switch.

![John Cena lifting Rey Mysterio for a finisher, running on a Nintendo Switch](images/finisher.jpg)

| | |
|---|---|
| ![Face-off in the ring](images/faceoff.jpg) | ![A kick to the chest](images/kick.jpg) |
| ![A slam in mid-move](images/slam.jpg) | ![Setting up the finisher](images/lift.jpg) |
| ![A signature move landing](images/impact.jpg) | ![Winner by knock-out](images/winner.jpg) |

![The victory salute](images/salute.jpg)

The pictures and the clip were recorded on 17 December 2026 with a development build and the processor's clock raised. The brightness flashes that build still had were fixed before the first release.

## Download

**[Download the latest release](https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/tag/v1.0.0)**

The release package `wwenx_1.0.0.zip` contains:

- `switch/wwenx/wwenx.nro` — the runtime
- `switch/wwenx/wwenx.toml` — the player configuration
- `switch/wwenx/LEIA-ME.txt` — installation notes (Portuguese)
- `switch/wwenx/CREDITOS.txt` — credits

Use the runtime package from the release page. The *Source code* archives on the release page are for developers and cannot run the game on their own.

## Performance

Tested on real Nintendo Switch hardware at stock clock speeds, docked and handheld.

| Mode | Internal resolution | Output | Frame rate |
|---|---|---|---|
| Docked | 720p target, dynamic 576–720p | 1080p | **60 FPS** |
| Handheld | 540–720p, dynamic | 720p | **60 FPS** |

- **Stock clocks.** The game holds 60 FPS without any overclock.
- **Dynamic resolution.** Docked rendering targets 720p and only lowers the internal resolution (down to 576p) when a frame would take longer than 16 ms of GPU time. Handheld mode scales between 540p and 720p the same way.
- **4x MSAA** is enabled by default for smoother edges. It can be changed in the in-game menu.
- **Fixed 60 Hz timestep.** WWE All Stars advances its game logic at a fixed 1/60 s per frame and does not read real time, so the port deliberately does not offer a frame cap below 60: a lower cap would slow the game down. The menu keeps its frame-rate and frame-generation rows hidden.

## Boot screen (new in v1.0.0)

wwenx now opens with its own boot sequence, about 13 seconds long: two project logos, then the legal notice. The game starts drawing when the sequence ends.

To go straight to the game, set `wwenx_boot_splash = false` in `wwenx.toml`.

## Graphics and visual fixes

### The light/dark flashes (fixed in v0.1.0)

Earlier builds stepped between two brightness levels during entrances, finishers, KOs and on the loading screen, while the HUD stayed correct.

The cause was found with frame captures from the console. WWE All Stars (Unreal Engine 3) keeps a single surface header for its final 1280x720 colour target and rewrites the `RB_COLOR_INFO` value inside a frame: the tone-mapping composite is drawn with gamma encoding (`000102D0`), the HUD without it (`000002D0`), and the next quad with gamma again. The render thread reads that header later than the draw that uses it. In heavy scenes it was a frame or more behind, so the 3D image could be drawn without its gamma encode while the HUD received one.

wwenx now takes a draw's colour-target format and exponent bias from the device's **destination packet** (the registers `SetRenderTarget` left for that draw), exactly as the GPU does on the Xbox 360, instead of from the header in guest memory. The change is controlled by `wwenx_target_info_from_packet` in `wwenx.toml` (default `true`; `false` restores the old behaviour for comparison).

### Shaders and rendering

- Every shader from the UE3 packages is extracted from your own game files and translated ahead of time: 2,019 containers plus the 5 shaders the game generates at runtime, 2,024 in total, all embedded in the NRO.
- The D3D renderer runs natively on deko3d, using the console's GPU directly.
- Scale filters: Nearest, Bilinear, FSR Full and FSR Lite.
- Brightness control, per-mode MSAA and anti-aliasing options in the menu.

## wwenx custom menu

Open the in-game menu at any time by pressing:

**L + R + D-PAD UP**

The menu follows the console language (the game's five languages are supported: English, German, French, Spanish and Italian) and includes:

- Language
- Internal resolution
- Dynamic resolution
- MSAA level (Off / 2x / 4x), per console mode
- Anti-aliasing (Off / FXAA / SMAA), per console mode
- Brightness
- Upscale filter (Nearest / Bilinear / FSR Full / FSR Lite)
- Show FPS
- Controller button mapping

The menu header shows `WWE ALL STARS / wwenx | Nintendo Switch | by Kabba536`.

## How it works

wwenx is not an emulator.

```mermaid
flowchart LR
    A["Your own Xbox 360 disc<br>and Title Update 2"] --> B["default.xex<br>PowerPC code"]
    A --> C["UE3 packages<br>2,019 shader containers"]
    B -->|"ReXGlue"| D["Native ARM64 code"]
    C -->|"XenosRecomp + uam"| E["Native Switch shaders"]
    D --> F(["wwenx.nro"])
    E --> F
    G["reNut renderer<br>on deko3d"] --> F
```

The original Xbox 360 PowerPC executable (with Title Update 2 applied) is statically recompiled ahead of time into native ARM64 machine code using a modified ReXGlue runtime and the `renut` D3D GPU layer running on deko3d. The port includes native input handling, audio and video decoding, and a custom settings menu.

The goal is to preserve the original game while making the best use of the Nintendo Switch's hardware.

## Requirements

- A Nintendo Switch running custom firmware, such as Atmosphère.
- Your own legitimate WWE All Stars Xbox 360 disc (title ID `54510866`).
- WWE All Stars Title Update 2 (`tu00000005_00000000`).
- Approximately 6 GB of free space on the SD card.
- Homebrew Menu running in title mode.

Overclocking is optional and not needed for 60 FPS.

## Installation

1. Download `wwenx_1.0.0.zip` from the [release page](https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/tag/v1.0.0) and extract it to the root of your SD card, so the files end up in:

   ```text
   sdmc:/switch/wwenx/
   ```

   This installs `wwenx.nro`, `wwenx.toml`, `LEIA-ME.txt` and `CREDITOS.txt`.

2. Extract your own WWE All Stars disc and copy the game files into:

   ```text
   sdmc:/switch/wwenx/game_root/
   ```

   This folder must contain `default.xex` along with the disc's folders such as `Game/` and `Splash/`.

3. Copy Title Update 2 into:

   ```text
   sdmc:/switch/wwenx/update/
   ```

   This folder contains `default.xexp`, `Engine.xxx`, `Game.xxx`, `UI_*.xxx`, `Coalesced.*` and `PatchTOC.txt`. Alternatively, `default.xexp` can be placed in `game_root/` next to `default.xex`; the port applies it at startup.

4. Open any installed Nintendo Switch game while holding **R** to enter the Homebrew Menu in title mode, then select **WWE All Stars**.

5. On first launch, the port creates `wwenx.toml` if it is missing. You can delete it at any time to restore the defaults.

> [!WARNING]
> Do not launch wwenx through the Album application. Applet mode does not provide enough memory for the game.

Spanish installation guide: [Guía de instalación en español](INSTALL_ES.md)

## Updating from an older version

Replace only `switch/wwenx/wwenx.nro` and `switch/wwenx/wwenx.toml` with the ones from the new release. Your `game_root/` and `update/` folders stay where they are.

Keep `wwenx.nro` and `wwenx.toml` from the same release together. Back up your save data and custom settings before updating.

## Configuration (`wwenx.toml`)

`wwenx.toml` is written on first launch if missing; each line has a comment describing what it does. Commonly changed options:

| Option | Default | Description |
|---|---|---|
| `msaa_level` | `4` | MSAA samples: `1` (off), `2` or `4` |
| `banjo_renut_render_height_docked` | `720` | Docked internal render height |
| `banjo_renut_dynamic_resolution_docked` | `true` | Dynamic resolution in docked mode (576–720p) |
| `banjo_renut_dynamic_resolution_handheld` | `true` | Dynamic resolution in handheld mode (540–720p) |
| `user_language` | `1` | `1` English, `3` German, `4` French, `5` Spanish, `6` Italian |
| `wwenx_target_info_from_packet` | `true` | Gamma/bias from the draw's destination packet (the flash fix). `false` for comparison only |
| `wwenx_boot_splash` | `true` | The boot screen. `false` goes straight to the game. Not in the default file: add the line yourself |
| `input_p1`, `input_p2` | empty | Per-player button mapping |

Settings can also be changed in-game from the menu (L + R + D-PAD UP).

## Known limitations

- The port targets the Xbox 360 disc with title ID `54510866` and Title Update 2. Other versions are not supported.
- Dynamic resolution may lower the internal resolution below 720p in very heavy scenes to keep 60 FPS.
- No known bugs remain in v1.0.0. If you do find a problem, please report it with the logs described below.

## Reporting problems

Open a GitHub issue and include:

- wwenx version (`1.0.0`).
- Nintendo Switch model (OLED, LCD, Lite) and whether you were docked or in handheld mode.
- What you were doing and where the issue happened.
- A description of the problem and, if possible, a short video.
- The logs folder from `sdmc:/switch/wwenx/logs/`, compressed as a ZIP.

Do not upload game files, disc images, title updates or personal data.

## Support the project

wwenx is a free, non-commercial community project.

If you appreciate the work and would like to support continued development, you can contribute through PayPal:

**[Support wwenx through PayPal](https://www.paypal.com/pt/digital-wallet/send-receive-money/send-money)**

Recipient: `kabbapaypal@gmail.com`

Donations are optional and do not purchase access, features or release dates. See [SUPPORT.md](SUPPORT.md) for more information.

## Credits

**Kabba536** — wwenx development, Nintendo Switch port, renderer integration, visual fixes, custom in-game menu and project maintenance.

This port builds on the work of:

- **shaneomac1337** — [WWE-AllStars-Recomp](https://github.com/shaneomac1337/WWE-AllStars-Recomp), the static recompilation of WWE All Stars, function seeds, mid-asm hooks, game fixes and runtime patches (BSD-3-Clause).
- **elripalda** — [wweallstars-ps5](https://github.com/elripalda/wweallstars-ps5), the PlayStation 5 port of the same recompilation.
- **KaikoClanworth1** — [wwe-svr2011-pc](https://github.com/KaikoClanworth1/wwe-svr2011-pc), D3D reference tables.
- **ChanseyIsTheBest** — [renut_nx_ultimate_base](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base), the base tree and renderer integration.
- **reNut** and **masterspike52** — the reNut D3D renderer, used with the author's permission.
- **Tom Clay** — ReXGlue; derived from **Xenia** (Ben Vanik and contributors).
- **StevensND** — [nfsmw-nx](https://github.com/StevensND/nfsmw-nx), the SDK's Nintendo Switch layer.
- **hedge-dev** — [XenosRecomp](https://github.com/hedge-dev/XenosRecomp).
- **fincs** — deko3d and uam.
- **devkitPro** and **switchbrew** — libnx and homebrew development tools.
- **Google** — the Roboto font used in the legal notice (Apache License 2.0).
- **Microsoft** — DirectX Shader Compiler (build tool, not included in the NRO).

WWE All Stars and all associated intellectual property belong to their respective owners (THQ / 2K / WWE). This is an independent, non-commercial fan project and is not affiliated with, sponsored by or endorsed by the rights holders or Nintendo.

## Authorship and source code

**If you use this work, credit Kabba (kabba536) with a link to this repository, say what you changed, and do not present it as your own.** These terms are part of the licence of the parts written for this port: please read [AUTHORSHIP.md](AUTHORSHIP.md) before reusing anything.

wwenx is distributed under the GNU General Public License v3 (GPL-3.0). See [LICENSE](LICENSE).

Corresponding source code is in [source/](source/): a patch against `renut_nx_ultimate_base` commit `f4ee8fea0aa1c6d7e7c41fb24e23538a18c8b05f` and a build script. Building requires your own legitimate copy of WWE All Stars for Xbox 360 and Title Update 2; no copyrighted game files are distributed with this project.

See [source/README.md](source/README.md) for build instructions.

## License and disclaimer

See [LICENSE](LICENSE) for licensing information.

WWE All Stars, WWE and all related trademarks and intellectual property belong to their respective owners.

This is an independent, non-commercial fan project. It is not affiliated with, sponsored by or endorsed by the rights holders or Nintendo.

Users must provide their own legitimate copy of WWE All Stars.

---

**WWE All Stars on Nintendo Switch.**

**The definitive version.**
