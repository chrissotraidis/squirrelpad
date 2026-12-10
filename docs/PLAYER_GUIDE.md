# SquirrelPad player guide

Screenshots, controls and enhancements, in detail. Start with the [README](../README.md) to get SquirrelPad.

## Screenshots

<p align="center">
  <img src="screenshots/ipad-gameplay.jpg" width="900" alt="Conker in the first playable area of SquirrelPad, with iPad touch controls"><br>
  <sub>Actual iPadOS 27 Simulator capture. Your own game data is required.</sub>
</p>

<details>
<summary><strong>See the launcher and settings</strong></summary>

![SquirrelPad's woodland launcher with Play Conker, Settings, and Help](screenshots/ipad-launcher.jpg)

Launcher captured on an M2 iPad Pro running iPadOS 27.0.1.

![SquirrelPad's acorn-themed settings and rendering enhancements](screenshots/ipad-enhancements.jpg)

![SquirrelPad About page with project links and credits](screenshots/ipad-about.jpg)

</details>

## Controls

Use the on-screen stick and buttons, or connect a compatible controller.
Open **••• → Controls** to change bindings, opacity, size, and button visibility.
**Edit Layout** lets you move and resize individual controls; phone and tablet
layouts are saved separately. The **•••** menu pauses the game and remains
available when touch controls are hidden. **General → Return to Launcher**
opens the launcher with the session paused; **Resume Game** brings you back.

Pair Xbox, PlayStation, or another compatible controller in **iOS Settings →
Bluetooth**, then check **SquirrelPad → Settings → Controls** for its name.
Supported USB controllers are detected automatically too. The first connected
controller controls player one. Touch controls hide automatically and return on
disconnect; **Auto-hide Touch Controls with Controller** lets you change this.
In SquirrelPad 0.2.1, **Show Touch Controls** brings them back right away with
auto-hide off. Move a stick or press
a button in Controls to check input before resuming. **Controller Rumble → Test Rumble** checks output
when iOS exposes haptics for that controller and connection.

## Enhancements

Open **••• → Enhancements** for 1×, 2×, or 3× rendering, Pixel/Smooth/Crisp
screen filters, and N64 texture filtering. Start with **2× · Balanced**.
Add right-stick free camera, an aiming crosshair, intro skipping, save/cash
feedback, and movement assists. **Audio** has separate music, effects, and speech
volumes. Cheats, hold-to-skip, and Files-based RT64 `.rtz` imports are optional.
Changes apply on resume; intro skipping applies on the next cold launch.
The optional HD Icons pack covers 2D menus, HUD, and text only. SquirrelPad
[tracks community texture projects](UPSTREAM.md#texture-projects) rather
than creating its own replacements. Incomplete full-game packs are excluded.
Mods default to off. Cash and lives can persist in saves.
See [supported packs, setup, and credits](ENHANCEMENTS.md).

## Moving saves between devices

Open **Settings -> General -> Your progress** to export or import your 2 KB
EEPROM save file:

- **Export Save** saves `conker-save.bin` to Files so you can copy it via
  iCloud Drive or AirDrop. Save in-game first so your latest progress is on
  disk.
- **Import Save** replaces the local save from Files, backing up your existing
  save first. Open Settings from the launcher before tapping **Play Conker**
  (close and reopen SquirrelPad if a game session is already paused in memory).
See [save export and import](SAVE_TRANSFER.md).
