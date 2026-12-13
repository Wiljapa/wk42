# v1 build notes — what had to be adapted

Everything below works on my keyboard, but these are the things a v1 builder has to know.

## PCB

- **J2 silkscreen reversed (right half) — fixed in this repo.** On the boards I had made, the label under
  the sensor header was printed in reverse order. The files here have one label under each pad
  (3V3 at the square pad). If you have an old board: pin 1 = **square pad = 3V3**, go by the copper.
- **No cutout under the ball.** The sensor sits on top of the PCB, so the ball top ends up ~36 mm above the
  desk (~23 mm above the keycaps). It works, but it is tall.
- **Battery connector.** The footprint is JST PH 2.0; my batteries came with JST ZH 1.5, so I soldered a
  pigtail to the pads. Check the polarity of your battery plug.
- **Battery reading without a battery shows ~96%:** the XIAO charger puts ~4.2 V on the BAT pin. Normal.

## My mistake: no way to wake the matrix from deep sleep

ZMK's charlieplex matrix needs an **interrupt pin** to wake from deep sleep: every matrix line is connected
through an **extra diode** to one more GPIO, so any key press can wake the controller.
I left those diodes and the interrupt pin out of v1, so:

- the matrix runs in **polling** mode (it keeps scanning);
- ZMK's normal sleep can't wake up from a key press, so it is off by default.

**Workaround I'm testing** (`firmware/zmk-config/boards/shields/wk42/wk42-acordar.dtsi`):
after 15 min idle **on battery** the half goes into soft-off. Before sleeping, the firmware drives the row pin
of one key high and arms the column pin of that key as a wake source, so the signal goes through that key's
own switch and diode. Only that key wakes the half: **Enter** on the left, **Space** on the right.
The press that wakes it does not type anything.

Status: builds and runs. **Not tested on battery yet**: my batteries have not arrived, and it never sleeps on USB power.
The real fix goes into v2: interrupt pin + one diode per matrix line.

## Sekigon dial on the left (not on the PCB)

The PCB was designed for an EVQWGD001 roller. The sekigon hires-dial (I2C) was added by wires:

| Dial flat hole | Signal | XIAO |
|---|---|---|
| 1 | GND | roller hole B (GND) |
| 2 | SDA | D9 (P1.14) |
| 3 | SCL | D10 (P1.15) |
| 4 | PUSH | D8 (P1.13), read as matrix row 7 |
| 5 | MOTION | D7 (P1.12) |
| 6 | VCC | 3V3 |

- ⚠️ **The dial's flat cable reverses the pin order** compared with its README (hole 1 = GND, not VCC).
  Connecting VCC to "hole 1" killed a XIAO. Check with the multimeter's diode mode first.
- D9/D10 have no traces on the PCB: solder to the XIAO castellations.
- No external pull-ups needed (internal pull-ups, I2C at 100 kHz).
- The dial's centre post was cut off so the module sits flat; it is held by a switch-style cutout in the case top.
- Route the wires along the edge of the XIAO and the battery slot, or the case top crushes them.

## Trackball

- PAW3222 sensor on a flex adapter under the PCB, wired to J2.
- Sensor rotation is set in the driver (`CONFIG_PAW3222_ROTATION_DEG`, modified driver in
  `firmware/modules/paw3222-wk42`, accepts any angle). The DYA runtime rotation was imprecise with this
  sensor (it drops single-axis events), so keep that at 0.
- The FFC connector latch on one of my boards broke: a kapton shim on the cable end + tape holds it.

## Case

- Printed in PETG (0.4 nozzle), snap clips + 2 × M2 screws. The ball cup uses M2×5 self-tapping screws;
  the pilot holes came out tight, so heat the screw or drill 1.6–1.8 mm.
- The case bottom was raised 1.5–1.6 mm on both halves to fit the sensor/dial adapters under the PCB.
- The dial cap fits the dial bearing with interference; the cap file has 3 fit levels (`case/dial-cap`).

## Firmware

- Thumb keys on the right are listed inner → outer; the transform was swapped once because the right
  thumbs came out mirrored.
- Keys pressed through DYA Studio are stored on the **central** (the dongle, or the left half in
  dongle-less mode). Switching modes loses those edits.
