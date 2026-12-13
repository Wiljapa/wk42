# Ideas for v2

Nothing here is built. Notes for the next revision.

## Modular pointing devices on a flat cable
- The main PCB only gets an **8-pin FPC connector** (same pinout on both halves).
- Each pointing device (ball sensor, dial, roller, trackpad) sits on its own small board and goes
  **wherever the case puts it**, connected by a flat cable. Moving the ball = reprinting the case, not a new PCB.
- Same connector on both halves: ball left, dial right, or two pointing devices.

| Pin | Name | PAW3222 / PMW3610 | TPS43 | Cirque | sekigon dial | MEH01 roller |
|---|---|---|---|---|---|---|
| 1 | 3V3 | VDD | 3V3 | 3V3 | VCC | — |
| 2 | GND | GND | GND | GND | GND | common |
| 3 | CLK | SCLK | SCL | SCL | SCL | A |
| 4 | DATA | SDIO | SDA | SDA | SDA | B |
| 5 | CS | CS | — | — | — | — |
| 6 | INT | MOTION | RDY | DR | MOTION | switch |
| 7 | RST | NRESET (3610) | RST | — | — | — |
| 8 | AUX | — | — | — | PUSH | — |

Lessons from v1 that go into this:
- **Flat cable type:** type A (contacts on the same side) keeps the pin order, type B reverses it. Pick one,
  design both connectors for it, and print it on the board.
- **Pin 1 marking** checked against the pads on both ends (v1's J2 label was reversed).
- SPI/I2C are fine over ~10–15 cm of flat cable.

## Other
- Interrupt pin for the charlieplex matrix (proper deep sleep): one diode per matrix line to a 12th GPIO. All 11 XIAO side pins are used (7 matrix + 4 module), so it needs a bottom pad (NFC P0.09/P0.10) or fewer module pins.
- Cutout under the ball so it sits lower.
- Hinged thumb module that doubles as a tenting leg (ball moves to the main body).
