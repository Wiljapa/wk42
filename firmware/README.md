# Firmware (ZMK, DYA fork)

Built on [cormoran's ZMK fork](https://github.com/cormoran/zmk) (`main+dya`, Zephyr 4.1), which adds
**DYA Studio**: keymap, trackball speed/rotation/scroll and the auto mouse layer can be changed at runtime.
`west-dya-workspace.yml` is the west manifest of my build workspace.

## Shields (`zmk-config/boards/shields/wk42`)

| Shield | Board | Role |
|---|---|---|
| `wk42_L`, `wk42_R` | `xiao_ble//zmk` | halves (peripherals) — dial on the left, trackball on the right (input split) |
| `dongle_screen wk42_tela114 wk42_dongle` | `nice_nano@2.0.0//zmk` | dongle (central) with the 1.14" screen |
| `wk42_dongle` | `nice_nano@2.0.0//zmk` | dongle without screen |
| `wk42_LC` + `wk42_R` | `xiao_ble//zmk` | no dongle: left half is the central (same `wk42_R`) |
| `wk42b_*` | | same keyboard with PMW3610 + MEH01 roller ([docs/alternatives.md](../docs/alternatives.md)), untested |

Build the dongle with `-S studio-rpc-usb-uart` (DYA Studio over USB).

## Modules (put them in `modules/`)

| Module | Source |
|---|---|
| `paw3222-wk42` | **included** — sekigon's PAW3222 driver with `CONFIG_PAW3222_ROTATION_DEG` (any angle, keeps remainders) |
| `zmk-driver-hires-dial` | [sekigon-gonnoc/zmk-driver-hires-dial](https://github.com/sekigon-gonnoc/zmk-driver-hires-dial) (add `${CMAKE_SOURCE_DIR}/include` to its include dirs) |
| `zmk-driver-pmw3610` | [cormoran/zmk-driver-pmw3610-with-custom-studio-rpc](https://github.com/cormoran/zmk-driver-pmw3610-with-custom-studio-rpc) (wk42b only) |
| `dongle-tela` | dongle screen module (fork of [YADS](https://github.com/janpfischer/zmk-dongle-screen)) with the compact 240×135 layout (`CONFIG_DONGLE_SCREEN_SMALL`) |

`zmk-config/build.sh` builds with podman and the `zmkfirmware/zmk-build-arm:stable` image:
`WS=/path/to/workspace MOD=/path/to/modules ./build.sh DT`

## Flashing (dongle mode, first time)
1. `settings_reset` on both halves (clears old pairings).
2. Dongle firmware on the Pro Micro, `wk42_L` / `wk42_R` on the halves.
3. Plug the dongle in, power the halves: they pair by themselves.

Bootloader: double-tap reset, or ADJUST + bottom-left (left half) / bottom-right (right half).

## Dongle screen pins (Pro Micro)
SCL 0.17, SDA 0.20, RES 0.11, DC 1.04, CS 1.06, BLK 0.10, VCC → VCC (3.3 V), GND. Bootloader button: RST + GND.
