# Alternative parts (no PCB changes)

The PAW3222 sensor and the sekigon hires-dial used on my build are bought in Japan and can be hard to get.
The v1 PCB can take more common parts through the holes that already exist.
The `wk42b` firmware variant (`firmware/zmk-config`, shields `wk42b_*`) is written and compiles, but
**I have not built a keyboard with these parts yet**. Check every wire with a multimeter first.

## Right half: sensor header J2

J2 is a 1×6 through-hole header. Signals (XIAO pins):

| J2 hole | Signal | XIAO |
|---|---|---|
| 1 (square pad) | 3V3 | 3V3 |
| 2 | GND | GND |
| 3 | SCK | D2 |
| 4 | SDIO | D3 |
| 5 | CS | D1 |
| 6 | MOTION | D0 |

> Pin 1 is the **square pad** (3V3). The silkscreen in this repo is correct; boards from my first order have the labels in reverse.

### PMW3610 (instead of PAW3222)

Round "PMW3610-Module" boards are common on AliExpress. Same 3-wire SPI as the PAW3222, low power.
Driver: [cormoran/zmk-driver-pmw3610-with-custom-studio-rpc](https://github.com/cormoran/zmk-driver-pmw3610-with-custom-studio-rpc)
(based on the widely used inorichi driver).

| PMW3610 module | J2 hole |
|---|---|
| VDD (and VDDIO if the module needs it) | 1 (3V3) |
| GND | 2 |
| SCLK | 3 |
| SDIO | 4 |
| NCS | 5 |
| MOTION | 6 |
| NRESET | tie to 3V3 |

Check your module's listing for its input voltage and which pin takes 3.3 V.

### Trackpad instead of the trackball (possible, not tested)

Both trackpads below use I2C, and the nRF52840 can put I2C on any pin, so J2 is enough:

| Trackpad | J2 hole 3 | J2 hole 4 | J2 hole 5 | J2 hole 6 | ZMK driver |
|---|---|---|---|---|---|
| **Azoteq TPS43** (IQS572) | SCL | SDA | RST | RDY | [AYM1607/zmk-driver-azoteq-iqs5xx](https://github.com/AYM1607/zmk-driver-azoteq-iqs5xx) |
| **Cirque Pinnacle** (e.g. TM040040, 40 mm) | SCL | SDA | — | DR | [petejohanson/cirque-input-module](https://github.com/petejohanson/cirque-input-module) |

- Add 4.7 kΩ pull-ups on SCL/SDA to 3V3 if the module has none.
- The TPS43 is end-of-life; the Cirque is still made.
- Mechanically it replaces the ball cup: a new case top is needed (not drawn yet).

## Left half: roller footprint

The left PCB has a footprint for the Panasonic **EVQWGD001** roller (holes A, B, C, D, S1, S2).
My build uses the sekigon dial wired to the XIAO instead (see [v1-build-notes.md](v1-build-notes.md)).

### EVQWGD001 or MEH01 roller

[MEH01](https://github.com/EverydayErgo/MEH01) is a ~US$1 DIY replacement for the EVQWGD001:
Kailh 5 mm mouse-wheel encoder, MR63 bearing, 3×4×2 mm tactile switch. It even has an adapter for the
EVQWGD001 footprint (untested by its author).

The Kailh encoder pin order is **com – B – A**; the EVQWGD001 has the common in the middle, so use wires:

| Encoder | Roller hole | XIAO |
|---|---|---|
| common | B | GND |
| A | A | D7 |
| B | C | D8 |
| push switch (2 wires) | D and S2 | matrix position RC(5,3), diode D99 |

Advantage over the sekigon dial: uses only existing holes, no extra wires to the XIAO.
