# MSX Diagnostics v2

A comprehensive hardware diagnostic suite for **MSX, MSX2, MSX2+, and MSX turbo R** computers, written entirely in Z80 Assembly as a 32 KB ROM cartridge (`$4000–$BFFF`).

Designed for troubleshooting, hardware repair, refurbishment, and verification of vintage MSX systems and peripherals using non-destructive tests wherever possible.

---

## Features

### Page 1 — Video & VDP Tests
* **1. SCREEN 0:** Full ASCII character set display in 40×24 text mode with interactive foreground/background color cycling and default reset.
* **2. SCREEN 1:** Full character set display in 32×24 mode with interactive text, background, and border color controls.
* **3. SCREEN 2:** Displays 4 ZX0-compressed test screens (line patterns, color bars, and test image) with adjustable border color.
* **4. SCREEN 3:** Displays 7 multicolor (64×48) block patterns with adjustable border color.
* **5. SPRITES:** Renders 32 simultaneous 16×16 sprites with collision-free bouncing motion, pause/resume toggle, and position reset.
* **6. MONITOR COLOR:** Full-screen purity and calibration patterns (White, Black, Red, Green, Blue, and automatic color cycling with adjustable speed).
* **7. MIXED MODE:** Verifies VDP hardware mixed-mode behavior by directly configuring VDP registers `R#3` and `R#4`.

### Page 2 — Input, Audio & Cassette (CMT)
* **1. KEYBOARD:** Real-time matrix scanner covering all 88 MSX keys (`DOWN` and `UP` edge detection), automatic QWERTY/AZERTY layout selection via BIOS `$002C`, color-shift feedback, and PSG audio cues.
* **2. JOYSTICK:** Interactive tester for Joystick ports 1 and 2 (4 directions and 2 trigger buttons per port).
* **3. PSG:** Interactive AY-3-8910 / YM2149 sound chip tester featuring independent 3-channel frequency selection (`OFF`, `300 Hz`, `500 Hz`, `1 kHz`), per-channel volume (`0–15`), and assignable noise generator with adjustable pitch.
* **4. AZIMUTH MONITOR:** Real-time signal and level monitor on PSG `R14` bit 7 (`CAS IN`) with a 16-segment peak bar, transition counter, wave polarity (`LOW`/`HIGH`), 1-bit live speaker monitor, and manual motor relay (`REM`) toggle. *(Automatically disabled on MSX turbo R, which lacks a CMT port).*
* **5. TAPE TEST:** Guided BIOS cassette I/O diagnostic at `1200` or `2400 bps` (`TAPOON`/`TAPOUT` & `TAPION`/`TAPIOF`) using a 1024-byte framed payload (`"MSXD"` handshake, 16-bit randomized session hash + complement, and 4 test patterns). Guides the user step by step (`REC` → `REWIND` with `REM` support → `READY TO VERIFY?` → `PLAY`), reports `PASSED`/`FAILED` with byte error details, and supports `CTRL+STOP` abort. *(Automatically disabled on MSX turbo R).*

### Page 3 — System, Memory & Disk Storage
* **1. SYSTEM INFO:** Displays detected MSX model, keyboard layout, total RAM (BCD), physical VRAM size (with BIOS mismatch warning), VDP chip (`TMS9918A/28A/29A`, `V9938`, `V9958`) and real measured refresh rate (`50/60 Hz` with BIOS mismatch warning), visual slot/subslot/expansion & RAM bank map, and live RTC date/time (MSX2 and later).
* **2. RAM LAYOUT:** Detailed breakdown of all 4 slots × 4 subslots showing detected KB per page (`PAGE 0–3`) or 16 KB segment count for Memory Mappers.
* **3. RAM TEST (Non-Destructive):** DEFRAG-style 256-cell visual scanner for any slot/subslot containing flat RAM or a Memory Mapper (up to 4 MB / 256 segments). Includes **Quick** (`$55`/`$AA`) and **Exhaustive** (1 KB block backup, 4 byte patterns + `L XOR H` address pattern, and lossless restore) modes, Page 3 active-segment detection, and a 4-entry circular error log.
* **4. VRAM TEST (Non-Destructive):** DEFRAG-style visual scanner with dynamic scaling (`64 B/cell` for 16 KB TMS9918A; `256 B`, `512 B`, or `1 KB/cell` for 64/128/192 KB V9938/V9958 including Extended VRAM). Supports **Quick** and **Exhaustive** lossless modes with a 4-entry error log.
* **5. FLOPPY TEST:** Scans `DRVTBL` (`$FB21`) to list logical drives (`A:`–`H:`) and suppresses Disk-ROM phantom-drive prompts via `H.PROM`. Includes 3 tests: Disk Change Sensor (`DSKCHG`), non-destructive multi-track Seek + Read (`Track 0 → Mid → Out → 0`), and Write + Verify + Restore on the last logical sector with MSX-DOS error code decoding.
* **6. DISK TEST (Sector SCANDISK):** Full floppy surface scanner (up to 1.44 MB / 2880 sectors) with track-aligned DEFRAG grid. Offers **Surface Read** (fast 3-sector batches with 1-by-1 fault isolation) and **Full R/W Verify** (sector backup → pattern write → verify → restore), displaying `Track/Side`, sector hex offset, and MSX-DOS error descriptions.
* **7. REBOOT:** Clean system reset via BIOS `CHKRAM` (`$0000`).

---

## Controls

| Action | Keyboard | Joystick 1 |
| :--- | :--- | :--- |
| **Navigate** | Arrow Keys | D-Pad |
| **Accept** | `SPACE` | Button 1 |
| **Cancel / Back** | `ESC` | Button 2 |
| **Quick Menu Select** | `1`–`7`, `9`, `0` | — |

*(Individual tests may define specific exit combinations such as `SHIFT + ESC` in Keyboard Test or `UP + Button 1` in Joystick Test so every key/button can be tested freely).*

---

## Hardware & Technical Notes

* **CPU Clock Safety:** Tests with strict hardware timing requirements (VDP refresh/VRAM probing, Azimuth R14 sampling, and BIOS Tape I/O) temporarily switch Panasonic MSX2+ and MSX turbo R CPUs to **Z80 3.58 MHz** and restore the previous Turbo/R800 state on exit.
* **Non-Destructive Memory Testing:** Both RAM and VRAM tests preserve and restore original contents (including active Page 3 RAM, stack, and Disk-ROM work areas).
* **Cassette Cable Note:** Tape Test requires a standard MSX cassette deck or an active level-adapting interface; passive mic-to-ear loopback cables will not work reliably due to voltage/impedance mismatch.
* **Write Tests Warning:** Floppy `WRITE + VERIFY` and Disk Test `FULL R/W VERIFY` write test patterns and restore the original sector, but **always use a scratch test diskette**.

---

## Building from Source

The project is written for **asMSX** (v1.2 or higher):

```bash
asmsx msxdiag.asm
```

This outputs a padded **32 KB ROM image** (`msxdiag.rom`) ready to run on real hardware (flashcart/EPROM) or emulators (openMSX, BlueMSX, WebMSX).

---

## Project Structure

* `msxdiag.asm` — Main entry point, slot mapping, `H.STKE` boot trampoline, and includes.
* `formats/f_rom.asm` — 32 KB ROM cartridge layout (`$C000` Page 3 variable base).
* `prog/` — Diagnostic modules, system/memory/VDP routines, and shared UI framework.
* `ngn/` — **N'gine** Z80 MSX library (text, screens, sprites, PSG, keyboard, ZX0 decompression).
* `data/` — ZX0-compressed backgrounds, sprites, key name tables, and UI strings.

---

## Author

* **Cesar Rincon ("NightFox")** : [nightfoxandco.com](https://nightfoxandco.com)
* **Project page** : [msx-diagnostics-v2.nightfoxandco.com](https://msx-diagnostics-v2.nightfoxandco.com)