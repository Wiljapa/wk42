# Case (OpenSCAD)

| File | What |
|---|---|
| `case-wk42.scad` | right half (`PECA` = 1 top, 2 bottom, 0 assembled, 3 exploded) |
| `case-wk42-L.scad` | left half (same `PECA` values) |
| `cup/copo-wk42.scad`, `cup/anel-copo.scad` | 25 mm trackball cup (3 bearings) and its ring |
| `dial-cap/dial-cap.scad` | cap for the sekigon dial, 3 fit levels on one plate |
| `reset-pin/reset-pin.scad` | pin to press the XIAO reset button through the case |
| `tools/` | Python scripts that read the KiCad boards and generate the support pins / snap clips (`*_reforcos.scad`) and board data (`*_dados.scad`) |
| `stl/` | ready-to-print files |

Printed in PETG with a 0.4 nozzle on a Qidi Q2. Tops: printed top face down; the WK42 logo relief can be
printed in a second colour with a pause at the first relief layer. Bottoms: floor down. No supports needed
except as noted in the files. Comments in the `.scad` files are in Portuguese.
