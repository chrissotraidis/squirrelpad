# SquirrelPad

<p align="center">
  <img src="Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="128" height="128" alt="SquirrelPad pixel acorn icon">
</p>

<p align="center">
  <img alt="iOS and iPadOS 17+" src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-17%2B-0A84FF?logo=apple">
  <img alt="RT64 on Metal" src="https://img.shields.io/badge/renderer-RT64%20on%20Metal-5E5CE6">
  <img alt="Statically recompiled game code" src="https://img.shields.io/badge/game%20code-static%20recompilation-FF9F0A">
  <img alt="Experimental" src="https://img.shields.io/badge/status-experimental-FFD60A">
  <img alt="Game data not included" src="https://img.shields.io/badge/game%20data-not%20included-FF453A">
  <a href="https://github.com/chrissotraidis/padmint"><img alt="Build SquirrelPad with PadMint" src="https://img.shields.io/badge/PadMint-build%20your%20own-3EB489"></a>
  <a href="https://discord.gg/xwHfUD2bxW"><img alt="Join the SquirrelPad Discord" src="https://img.shields.io/badge/Discord-Join%20the%20community-5865F2?logo=discord&amp;logoColor=white"></a>
</p>

**Conker's Bad Fur Day on iPhone and iPad, running statically recompiled game code as native ARM64 with Metal rendering.**
SquirrelPad brings editable touch layouts, controller bindings, local EEPROM
saves, Files-based ROM import and selectable 1×–3× rendering to Conker's Bad
Fur Day. Supply your own US ROM.

SquirrelPad brings [CBFD-Recompiled](https://github.com/sciaschi/CBFD-Recompiled)
by sciaschi to iPhone and iPad, built on
[N64Recomp](https://github.com/N64Recomp/N64Recomp),
[N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime) and the
[RT64](https://github.com/rt64/rt64) renderer. Optional camera, audio, HUD and
accessibility improvements build on
[dahmedvall95’s ConkerBFDReloaded](https://github.com/DahSidiAbdallah/ConkerBFDReloaded),
and experimental Picture lab presets add adjustable color, glow, clarity and CRT
scanlines. SquirrelPad adds the Apple mobile integration. ROMs and extracted
game assets are not included. See
[screenshots, controls and enhancements](docs/PLAYER_GUIDE.md).

> [!WARNING]
> **Experimental alpha:** Simulator builds reach gameplay, and a signed build
> runs on an M2 iPad Pro. Sustained hardware play, full-story compatibility,
> audio quality, and progressed-save reloads still need verification. iOS 17 is
> the build minimum, not a tested-device guarantee.

> [!NOTE]
> SquirrelPad uses AI assistance for development and artwork. The acorn icon is
> original generated artwork.

<a id="get-started"></a>
## Get SquirrelPad

Releases publish no playable app, because every copy contains translated game
code. [PadMint](https://github.com/chrissotraidis/padmint) builds your own from
your own ROM.

You need an **Apple Silicon Mac, full Xcode with the iOS platform and Metal
Toolchain**, about **6 GB free for the build**, and your own supported US ROM.
Install the build tools once:

```sh
brew install cmake ninja python pkgconf sdl2 freetype ripgrep
```

1. Open [PadMint](https://github.com/chrissotraidis/padmint/releases/latest)
   (0.4.11 or newer) and choose **SquirrelPad → iPhone / iPad**.
2. Select your own **64 MiB US big-endian ROM**. PadMint compiles a personal,
   unsigned IPA from it.
3. Sign and install that IPA using your usual sideloading tool, such as
   AltStore Classic, SideStore, or Sideloadly.
4. Copy the same ROM to Files on your device. Open SquirrelPad, tap
   **Choose ROM**, and select it. Later launches offer **Play Conker**.

SquirrelPad shows **Importing** while it reads and checks your ROM. A rejected
file keeps your current ROM and saves. If an older copy can't select the ROM,
rebuild with PadMint and install over it with the same signing setup. See the
[import investigation](docs/ROM_IMPORT.md).

**Updating:** rebuild and install over the existing app with the same bundle ID
and signing account. Don't delete the app to update it, because that removes
imported data, settings and saves.

**No Mac? Build it on a Windows PC (experimental).** PadMint 0.5.27 or newer
builds SquirrelPad for iPhone or iPad on Windows 11 (x64 or ARM64) from your own
Conker's Bad Fur Day (US) ROM. Install Visual Studio 2022 Build Tools with
**Desktop development with C++**, then choose SquirrelPad in PadMint. PadMint
downloads the game-free SquirrelPad app from the release and adds the game code
it builds from your file on your PC. Nothing of yours is uploaded. Builds pass
on Windows 11 ARM64, but a Windows-built copy hasn't been played on a device
yet. GitHub's Mac can't build SquirrelPad, because that would mean uploading
your game file. See the [Windows module](docs/WINDOWS_MODULE.md).

**On Linux (experimental).** PadMint 0.5.34 or newer builds SquirrelPad for iPhone or iPad on Linux (x64 or ARM64) the same way, from your own Conker's Bad Fur Day (US) ROM. Install a C++ compiler first (`sudo apt install build-essential`, or `sudo dnf install gcc-c++`); PadMint checks for it, and for the libxml2 library its linker needs, before downloading anything. On 8 November PadMint 0.5.34 built it from the v0.2.0 release on Debian 12 ARM64 (316 s) and x86-64 (89 s, under Rosetta), in clean containers on a Mac; a Linux-built copy has not yet been played on a device. Installing the IPA still needs a Windows PC or Mac, because Sideloadly has no Linux version.

## Current status

SquirrelPad 0.2.2 is the current release. It makes the game come up the right
way up and fill the screen when an iPad shows SquirrelPad on a TV or monitor. In
November 2026 a build from that commit was installed over the previous build on
an iPad Pro connected to a 1280×720 TV, with saves kept, and played with a
controller.

Both iPhone and iPad Simulators reach the first playable area, and a signed
build runs on an M2 iPad Pro. Still open: sustained hardware play, full-story
compatibility, audio quality, progressed-save reloads, and rumble and HDMI
picture and audio across controller, adapter and device models. There is no App
Store or TestFlight build.

See [release readiness](docs/RELEASE_READINESS.md), the
[acceptance matrix](docs/ACCEPTANCE.md), the [evidence ledger](docs/STATUS.md)
and [controller and display checks](docs/CONTROLLERS_DISPLAYS.md).

## Frequently asked questions

<details>
<summary><strong>Is this an emulator?</strong></summary>

No. The supported game's MIPS code is translated ahead of time and compiled for
Apple ARM64. SquirrelPad uses the CBFD-Recompiled runtime and RT64 renderer.
It does not run arbitrary N64 games.

</details>

<details>
<summary><strong>Where do I get the game or an IPA?</strong></summary>

Supply your own supported US ROM. PadMint or the local build command creates
your personal IPA. This project does not supply ROMs or publish personal builds,
which contain translated game code. See the [source boundary](docs/SOURCE_BOUNDARY.md).

</details>

<details>
<summary><strong>Which ROM do I need?</strong></summary>

Conker's Bad Fur Day (US), 64 MiB, with SHA-1
`4cbadd3c4e0729dec46af64ad018050eada4f47a`, starting with `80371240`. Its bytes
must be big-endian even if its filename ends in `.v64` or `.n64`.

</details>

<details>
<summary><strong>How do controls and controllers work?</strong></summary>

Use the on-screen stick and buttons, or pair an Xbox, PlayStation or other
compatible controller in **iOS Settings → Bluetooth**. Supported USB controllers
are detected automatically. The first connected controller controls player one,
and touch controls hide automatically. **Show Touch Controls** brings them back
with auto-hide off. **••• → Controls** changes bindings, opacity, size and
layout, with separate phone and tablet layouts. See the
[player guide](docs/PLAYER_GUIDE.md#controls).

</details>

<details>
<summary><strong>Which rendering and enhancement settings should I use?</strong></summary>

Open **••• → Enhancements** and start with **2× · Balanced**. Free camera,
crosshair, intro skipping, audio volumes, cheats and RT64 `.rtz` texture packs
are optional, and mods default to off. See the
[player guide](docs/PLAYER_GUIDE.md#enhancements) and
[supported packs, setup and credits](docs/ENHANCEMENTS.md).

</details>

<details>
<summary><strong>Can I play on a TV over HDMI?</strong></summary>

Use a video-capable adapter for your iPhone or iPad and select its input on the
TV. SquirrelPad uses the system's screen mirroring, including the native menus
and touch controls. On iPads using an extended desktop, select display mirroring
for this setup. A separate TV-only game view is not implemented.

Controller rumble and HDMI picture and audio still need physical accessory
testing. See [controller and display checks](docs/CONTROLLERS_DISPLAYS.md) and
Apple's [display setup guide](https://support.apple.com/guide/ipad/ipadf1276cde/ipados).

</details>

<details>
<summary><strong>How do I update without losing progress or move saves between devices?</strong></summary>

Rebuild and install over the existing app using the same bundle ID and signing
account. Back up your save first via **Settings → General → Your progress →
Export Save** (or back up the app container). Do not delete the app to update
it.

To move progress between an iPhone and an iPad, export your 2 KB EEPROM save
from **Settings → General → Export Save**, copy it via iCloud Drive or AirDrop,
then open **Settings → General → Import Save** from the launcher on the other
device before tapping **Play Conker**. EEPROM files live in
`Library/Application Support/Conker/saves/` inside the app container. See
[save export and import](docs/SAVE_TRANSFER.md).

</details>

## Report a problem

In SquirrelPad, **Settings → About → Report a Problem** opens a new GitHub
issue. You can also [report an issue](https://github.com/chrissotraidis/squirrelpad/issues)
directly. Include your device, OS, SquirrelPad build and reproduction steps.
Simulator gameplay doesn't establish physical-device performance or full-game
compatibility, so say which you used.

Never attach ROMs, extracted game data, private saves or signing material.

## Build and contribute

Development uses an Apple Silicon Mac with full Xcode, the iOS platform and
Metal Toolchain, and the Homebrew tools above. One command builds a personal
IPA from your ROM:

```sh
python3 scripts/build-personal.py --rom "/path/to/conker-us.z64" \
  --output "$PWD/work/SquirrelPad.ipa"
```

For Simulator, use `--sdk iphonesimulator` without `--output`. Linux and Intel
Mac builds are not supported.

[Building SquirrelPad](docs/BUILDING.md) · [Source boundary](docs/SOURCE_BOUNDARY.md) ·
[Upstream tracking](docs/UPSTREAM.md) · [Goal loop](docs/GOAL_LOOP.md)

## Community and support

[Join the Discord](https://discord.gg/xwHfUD2bxW) for help and news. It is one
community for SquirrelPad and its sibling projects, such as KartPad, BlueWake and
MeleePad. Ask about setup, building with PadMint and installing, share how it
runs on your device, and hear about new releases first.

Found a bug? [Open an issue](https://github.com/chrissotraidis/squirrelpad/issues)
with your device, its OS version and the steps that led to it.

## License

SquirrelPad's own code is released under the [GNU GPL v3](LICENSE). Upstream projects keep their own licenses, and the license grants no rights to game content.

Thanks to [sciaschi and CBFD-Recompiled](https://github.com/sciaschi/CBFD-Recompiled),
[N64Recomp](https://github.com/N64Recomp/N64Recomp),
[N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime), and
[RT64](https://github.com/rt64/rt64), plus their contributors and dependencies.
See the [source and notices inventory](docs/SOURCE_BOUNDARY.md) for component
licensing.

## Legal

SquirrelPad is an unofficial, fan-made project. It is not affiliated with,
endorsed by, or sponsored by Nintendo, Rare or Microsoft. Conker's Bad Fur Day
and related names are trademarks of their respective owners. This repository
contains no game data, ROMs or extracted assets. To play, you need your own
legally obtained copy of the game.
