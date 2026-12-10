# Save export and import (#17)

SquirrelPad stores Conker's Bad Fur Day progress as a 16 Kbit N64 EEPROM file
inside the app container at:

- `Library/Application Support/Conker/saves/conker.n64.us.1.0.bin` (2048 bytes)

## Export and import flow

Open **Settings -> General -> Your progress** to move progress between an iPhone
and an iPad:

1. **Export Save** reads `conker.n64.us.1.0.bin` via `NSFileCoordinator` and
   opens the system Files exporter (`conker-save.bin`). Save to iCloud Drive,
   On My iPhone/iPad, or share via AirDrop.
2. **Import Save** is available from the launcher before starting Conker (when
   the game core is not running). It asks for confirmation if a save already
   exists, opens Files with `public.item` so file providers do not grey out
   `.bin` or `.eep` files, and validates the file bytes in `SaveTransfer`.

## Safety rules

- **Validation before write:** the selected item must be a regular file of
  exactly 2048 bytes and must not be blank (all `0x00` or all `0xFF`). Invalid
  selections leave the existing save and imported ROM untouched.
- **Pre-import backup:** when replacing an existing save, SquirrelPad writes
  the previous live bytes atomically to
  `saves/conker.n64.us.1.0.pre-import.bak` before atomically installing the
  imported save.
- **No mid-session overwrite:** `N64ModernRuntime` holds the active EEPROM
  buffer in memory while Conker is running and flushes it back to disk on
  in-game saves. Importing is disabled while the game session is running so a
  running session cannot ignore or clobber an imported save. Close and reopen
  SquirrelPad, then import from the launcher's Settings before tapping
  **Play Conker**.

## Verification

- `python3 -m unittest discover -s tests -p test_save_transfer.py` compiles
  `Sources/SaveTransfer.swift` with `tests/save_transfer_runtime.swift` and
  checks missing-save export rejection, first import, exact byte-for-byte
  export roundtrip, rejection of folders/missing/short/oversized/blank files
  and running-game imports with preservation of the existing save and ROM
  sentinel, pre-import backup creation on replacement, arbitrary filename
  extensions, in-place self-import no-op, and backup restore.
- All Swift sources in `Sources/` compile cleanly against both
  `arm64-apple-ios17.0-simulator` and `arm64-apple-ios17.0`.
- Physical iPhone-to-iPad AirDrop/iCloud Drive save transfer and in-game slot
  reload remain a device verification step (G7).
