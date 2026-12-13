# wk42

A 42-key wireless split keyboard with Choc switches, a **25 mm trackball** on the right half and a **high-resolution scroll dial** on the left, running **ZMK** with a small **dongle with a 1.14" screen**.

> **Status: v1 — works, but needs some adaptations.**
> This is the first revision. It is in daily use, but a few things had to be fixed by hand
> (see [docs/v1-build-notes.md](docs/v1-build-notes.md)). Read that page before ordering PCBs.

![wk42](docs/photos/wk42-both-halves.jpg)

## Photos

| | |
|---|---|
| ![](docs/photos/wk42-right-ball.jpg) Right half (keycaps off) | ![](docs/photos/wk42-cup-bearings.jpg) Ball cup with the 3 bearings |
| ![](docs/photos/pcbs-and-dial.jpg) Left PCB (bottom side: sockets, diodes), the dial, and the right PCB with keycaps | ![](docs/photos/trackball-cup-sensor.jpg) PAW3222 sensor under the cup |
| ![](docs/photos/trackball-in-hand.jpg) 25 mm ball in the cup | ![](docs/photos/trackball-cup-inside.jpg) Inside the cup |

## Renders

| | |
|---|---|
| ![](docs/images/case-right.png) Right half: trackball | ![](docs/images/case-left.png) Left half: dial |
| ![](docs/images/case-right-exploded.png) Right half, exploded | ![](docs/images/case-left-exploded.png) Left half, exploded |
| ![](docs/images/pcb-R-top.png) Right PCB, top | ![](docs/images/pcb-L-bottom.png) Left PCB, bottom |
| ![](docs/images/dongle.png) Dongle head (1.14" screen) | ![](docs/images/dongle-base.png) Dongle base tray |
| ![](docs/images/trackball-cup.png) Trackball cup (3 bearings) | |


## Features

- 42 keys (21 per half), 3×6 + 3 thumb keys, Kailh **Choc V1/V2 hot-swap**, **18 × 17 mm** (Choc) spacing
- Seeed **XIAO nRF52840** in each half, 7-pin charlieplex ("duplex") matrix
- **Right:** 25 mm trackball, PixArt **PAW3222** sensor, ball on 3 bearings in a printed cup
- **Left:** sekigon **hires-dial** (I2C, 1275 counts/rev) used as mouse scroll, push = middle click
- **Dongle:** Pro Micro nRF52840 + 1.14" ST7789 IPS screen (layer, modifiers, battery, WPM, animations) on a 180° swivel head
- ZMK ([cormoran's DYA fork](https://github.com/cormoran/zmk)): keymap, trackball speed and scroll can be changed at runtime, no reflashing
- Automatic mouse layer when the ball moves (clicks on H/J/K and G/F/D), ball scrolls while holding RAISE
- Sleep: soft-off after 15 min on battery, wake with one thumb key (workaround, see [v1 notes](docs/v1-build-notes.md#my-mistake-no-way-to-wake-the-matrix-from-deep-sleep))
- 3D-printed case (OpenSCAD), PETG, snap clips + 2 × M2 screws

## Can't get the PAW3222 or the sekigon dial?

Both parts come from Japan and can be hard to find. The v1 PCB also accepts easier-to-get parts
**through the same holes/connector, no PCB changes**:

| Part used | Alternative | Status |
|---|---|---|
| PAW3222 trackball sensor | **PMW3610** module (common on AliExpress) | firmware written (`wk42b`), not tested on hardware |
| sekigon hires-dial | **MEH01** DIY roller ([EverydayErgo/MEH01](https://github.com/EverydayErgo/MEH01)) or a stock **EVQWGD001** roller (the PCB footprint is for it) | firmware written (`wk42b`), not tested on hardware |
| Trackball | **Trackpad** (Azoteq TPS43 or Cirque Pinnacle) on the same 6-pin sensor header | possible on v1, **not tested** |

Details and wiring: [docs/alternatives.md](docs/alternatives.md).

## Repository

| Folder | Contents |
|---|---|
| [`pcb/`](pcb/) | KiCad boards (left/right), **Gerbers for JLCPCB**, layer PDFs, footprints, Ergogen config, generation scripts |
| [`case/`](case/) | OpenSCAD sources and STLs: case, trackball cup, dial cap, reset pin |
| [`dongle/`](dongle/) | Small swivel dongle with 1.14" screen: OpenSCAD + STLs |
| [`firmware/`](firmware/) | ZMK shields (halves, dongle, dongle-less mode, `wk42b` alternative parts), modified PAW3222 driver. **Fork the repo and GitHub Actions builds every `.uf2`** ([how](firmware/README.md#build-it-on-github-easiest)) |
| [`keycaps/`](keycaps/) | Which keycaps fit and how they were adjusted (links only) |
| [`docs/`](docs/) | [Build notes](docs/v1-build-notes.md), [alternatives](docs/alternatives.md), [connections / "schematic"](docs/schematic.md), [keymap](docs/keymap.md), [v2 ideas](docs/v2-ideas.md), images and photos |

## How the PCB was made

Layout in **Ergogen** → board generated with a Python script using the **KiCad 7** API →
traces auto-routed with **Freerouting 1.9** → 13 remaining connections with a small custom router →
ground fill and DRC (0 unrouted, 0 clearance errors). 2 layers, 1.6 mm FR-4, 0.25 mm traces, made at JLCPCB.

## Bill of materials (one keyboard)

| Part | Qty |
|---|---|
| PCB (left + right) | 1 + 1 |
| Seeed XIAO nRF52840 | 2 |
| Kailh Choc V1 or V2 switches | 42 |
| Kailh Choc hot-swap sockets (CPG135001S30) | 42 |
| 1N4148W diodes, SOD-123 | 43 |
| PCM12SMTR power switch | 2 |
| JST PH 2.0 SMD side-entry (S2B-PH-SM4-TB) | 2 |
| LiPo battery, max 12 × 30 mm (801230, 260 mAh) | 2 |
| 1×6 pin header 2.54 mm (sensor) | 1 |
| PAW3222 sensor module (or PMW3610, see above) | 1 |
| 25 mm ball | 1 |
| Miniature bearings for the cup | 3 |
| sekigon hires-dial (or MEH01 / EVQWGD001, see above) | 1 |
| M2 screws (case) + M2×5 self-tapping (cup) | 2 + 3 |
| Low-profile keycaps, max ~17.5 × 16.5 mm | 42 |
| **Dongle:** Pro Micro nRF52840 (nice!nano clone), 1.14" ST7789 135×240 SPI screen, 3×6 mm tactile button, USB-A→USB-C adapter | 1 each |

## Credits

- [ZMK](https://zmk.dev) and [cormoran's DYA fork](https://github.com/cormoran/zmk) + runtime input processor module
- [sekigon-gonnoc](https://github.com/sekigon-gonnoc): hires-dial driver and the PAW3222 driver this repo's modified copy is based on
- Dongle screen based on [YADS](https://github.com/janpfischer/zmk-dongle-screen)
- Layout inspired by moNa2; keycaps: [KLP Lame](https://github.com/braindefender/KLP-Lame-Keycaps) and keylowchoc
- Thanks to the r/ErgoMechKeyboards community

## License

| What | License |
|---|---|
| Hardware: `pcb/`, `case/`, `dongle/` (KiCad files, Gerbers, OpenSCAD, STLs) | [CERN-OHL-P-2.0](LICENSE-HARDWARE) |
| Firmware config, scripts and docs: `firmware/zmk-config/`, `*.py`, `*.sh`, `docs/` | [MIT](LICENSE-SOFTWARE) |
| `firmware/modules/paw3222-wk42/` | Apache-2.0 (original driver by sekigon-gonnoc, see its `LICENSE`) |

Third-party parts linked from this repo (ZMK, DYA, drivers, keycap models) keep their own licenses.
