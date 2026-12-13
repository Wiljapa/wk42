# wk42 v1 — connections (generated from the KiCad boards)

The v1 boards were generated directly with a script (Ergogen positions + KiCad `pcbnew` API), so there is **no KiCad schematic file**. This page lists every connection taken from the routed boards (`pcb/tools/netlist.py` regenerates it). Matrix lines R0–R3 / C0–C2 are the 7 charlieplex pins.

## Right half

### XIAO nRF52840 (U1)

| Pad | Net |
|---|---|
| 1 | TB_MOTION |
| 2 | TB_CS |
| 3 | TB_SCK |
| 4 | TB_SDIO |
| 5 | R3 |
| 6 | R2 |
| 7 | R1 |
| 8 | C0 |
| 9 | C1 |
| 10 | C2 |
| 11 | R0 |
| 12 | 3V3 |
| 13 | GND |
| 19 | VBAT |
| 20 | GND |

### J2 (PinHeader_1x06_P2.54mm_Vertical)

| Pad | Net |
|---|---|
| 1 | 3V3 |
| 2 | GND |
| 3 | TB_SCK |
| 4 | TB_SDIO |
| 5 | TB_CS |
| 6 | TB_MOTION |

### SW1 (SW_SPDT_PCM12)

| Pad | Net |
|---|---|
| 2 | BAT_IN |
| 3 | VBAT |

### J1 (JST_PH_S2B-PH-SM4-TB_1x02-1MP_P2.00mm_Horizontal)

| Pad | Net |
|---|---|
| 1 | BAT_IN |
| 2 | GND |

### Keys (switch → diode → matrix lines)

Each switch goes from one matrix line through its diode (pad 1 = cathode) to another line. Charlieplex: every pair of the 7 lines reads 2 keys, one per diode direction.

| Switch | Switch pads | Diode | Diode pad 1 (K) | Diode pad 2 (A) |
|---|---|---|---|---|
| S1 | 1=R0, 2=N_S1 | D1 | C1 | N_S1 |
| S2 | 1=C0, 2=N_S2 | D2 | R0 | N_S2 |
| S3 | 1=C1, 2=N_S3 | D3 | R0 | N_S3 |
| S4 | 1=R0, 2=N_S4 | D4 | C0 | N_S4 |
| S5 | 1=R0, 2=N_S5 | D5 | C2 | N_S5 |
| S6 | 1=R1, 2=N_S6 | D6 | C1 | N_S6 |
| S7 | 1=C0, 2=N_S7 | D7 | R1 | N_S7 |
| S8 | 1=C1, 2=N_S8 | D8 | R1 | N_S8 |
| S9 | 1=C2, 2=N_S9 | D9 | R0 | N_S9 |
| S10 | 1=R1, 2=N_S10 | D10 | C0 | N_S10 |
| S11 | 1=R1, 2=N_S11 | D11 | C2 | N_S11 |
| S12 | 1=R2, 2=N_S12 | D12 | C1 | N_S12 |
| S13 | 1=C0, 2=N_S13 | D13 | R2 | N_S13 |
| S14 | 1=C1, 2=N_S14 | D14 | R2 | N_S14 |
| S15 | 1=C2, 2=N_S15 | D15 | R1 | N_S15 |
| S16 | 1=R2, 2=N_S16 | D16 | C0 | N_S16 |
| S17 | 1=R2, 2=N_S17 | D17 | C2 | N_S17 |
| S18 | 1=C2, 2=N_S18 | D18 | R2 | N_S18 |
| S19 | 1=R3, 2=N_S19 | D19 | C0 | N_S19 |
| S20 | 1=C0, 2=N_S20 | D20 | R3 | N_S20 |
| S21 | 1=R3, 2=N_S21 | D21 | C1 | N_S21 |

## Left half

### XIAO nRF52840 (U1)

| Pad | Net |
|---|---|
| 1 | R0 |
| 2 | R1 |
| 3 | R2 |
| 4 | R3 |
| 5 | C0 |
| 6 | C1 |
| 7 | C2 |
| 8 | ROT_A |
| 9 | ROT_B |
| 12 | 3V3 |
| 13 | GND |
| 19 | VBAT |
| 20 | GND |

### SW1 (SW_SPDT_PCM12)

| Pad | Net |
|---|---|
| 2 | BAT_IN |
| 3 | VBAT |

### SW2 (Roller_EVQWGD001)

| Pad | Net |
|---|---|
| A | ROT_A |
| B | GND |
| C | ROT_B |
| S1 | C1 |
| S2 | N_S99 |

### J1 (JST_PH_S2B-PH-SM4-TB_1x02-1MP_P2.00mm_Horizontal)

| Pad | Net |
|---|---|
| 1 | BAT_IN |
| 2 | GND |

### Keys (switch → diode → matrix lines)

Each switch goes from one matrix line through its diode (pad 1 = cathode) to another line. Charlieplex: every pair of the 7 lines reads 2 keys, one per diode direction.

| Switch | Switch pads | Diode | Diode pad 1 (K) | Diode pad 2 (A) |
|---|---|---|---|---|
| S1 | 1=R0, 2=N_S1 | D1 | C1 | N_S1 |
| S2 | 1=C0, 2=N_S2 | D2 | R0 | N_S2 |
| S3 | 1=C1, 2=N_S3 | D3 | R0 | N_S3 |
| S4 | 1=R0, 2=N_S4 | D4 | C0 | N_S4 |
| S5 | 1=R0, 2=N_S5 | D5 | C2 | N_S5 |
| S6 | 1=R1, 2=N_S6 | D6 | C1 | N_S6 |
| S7 | 1=C0, 2=N_S7 | D7 | R1 | N_S7 |
| S8 | 1=C1, 2=N_S8 | D8 | R1 | N_S8 |
| S9 | 1=C2, 2=N_S9 | D9 | R0 | N_S9 |
| S10 | 1=R1, 2=N_S10 | D10 | C0 | N_S10 |
| S11 | 1=R1, 2=N_S11 | D11 | C2 | N_S11 |
| S12 | 1=R2, 2=N_S12 | D12 | C1 | N_S12 |
| S13 | 1=C0, 2=N_S13 | D13 | R2 | N_S13 |
| S14 | 1=C1, 2=N_S14 | D14 | R2 | N_S14 |
| S15 | 1=C2, 2=N_S15 | D15 | R1 | N_S15 |
| S16 | 1=R2, 2=N_S16 | D16 | C0 | N_S16 |
| S17 | 1=R2, 2=N_S17 | D17 | C2 | N_S17 |
| S18 | 1=C2, 2=N_S18 | D18 | R2 | N_S18 |
| S19 | 1=R3, 2=N_S19 | D19 | C0 | N_S19 |
| S20 | 1=C0, 2=N_S20 | D20 | R3 | N_S20 |
| S21 | 1=R3, 2=N_S21 | D21 | C1 | N_S21 |
