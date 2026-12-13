# Writes the custom footprints (KiCad 7 format) used by the board.
import os
LIB = "wk42.pretty"
HDR = '(footprint "{n}" (version 20221018) (generator wk42) (layer "F.Cu")\n  (attr {a})\n'
def txt(ref, at, layer="F.SilkS", hide=False, size=1.0):
    return f'  (fp_text reference "{ref}" (at {at}) (layer "{layer}"){" hide" if hide else ""} (effects (font (size {size} {size}) (thickness 0.15))))\n  (fp_text value "v" (at 0 0) (layer "F.Fab") hide (effects (font (size 1 1) (thickness 0.15))))\n'
def line(a, b, layer, w=0.12):
    return f'  (fp_line (start {a[0]} {a[1]}) (end {b[0]} {b[1]}) (stroke (width {w}) (type solid)) (layer "{layer}"))\n'
def rect(x0, y0, x1, y1, layer, w=0.12):
    return "".join(line(p, q, layer, w) for p, q in [((x0,y0),(x1,y0)),((x1,y0),(x1,y1)),((x1,y1),(x0,y1)),((x0,y1),(x0,y0))])
def npth(x, y, d):
    return f'  (pad "" np_thru_hole circle (at {x} {y}) (size {d} {d}) (drill {d}) (layers "*.Cu" "*.Mask"))\n'
def tht(n, x, y, size, drill, shape="circle"):
    return f'  (pad "{n}" thru_hole {shape} (at {x} {y}) (size {size} {size}) (drill {drill}) (layers "*.Cu" "*.Mask"))\n'

# 1) Kailh Choc hotswap, accepts Choc V1 and V2 (5.0 mm centre hole + V1 side pegs).
#    Geometry of the socket pads/holes taken from Ergogen's tested choc.js (hotswap, back side).
s = HDR.format(n="Choc_V1V2_Hotswap", a="smd") + txt("REF**", "0 8.2", "B.SilkS", True)
s += npth(0, 0, 5.0) + npth(5.5, 0, 1.9) + npth(-5.5, 0, 1.9)
s += npth(5, -3.75, 3.0) + npth(0, -5.95, 3.0)
s += '  (pad "1" smd rect (at -3.275 -5.95) (size 2.6 2.6) (layers "B.Cu" "B.Paste" "B.Mask"))\n'
s += '  (pad "2" smd rect (at 8.275 -3.75) (size 2.6 2.6) (layers "B.Cu" "B.Paste" "B.Mask"))\n'
s += rect(-7.5, -7.5, 7.5, 7.5, "Dwgs.User")          # switch body
s += rect(-8.5, -8, 8.5, 8, "Cmts.User", 0.08)         # 17x16 keycap
s += rect(-7.6, -7.6, 7.6, 7.6, "F.CrtYd", 0.05)
s += ")\n"
open(f"{LIB}/Choc_V1V2_Hotswap.kicad_mod", "w").write(s)

# 2) Seeed XIAO nRF52840, surface mounted on top. Pad positions from Seeed's official footprint.
#    VBAT/GND pads under the module get plated holes so they can be soldered from the back.
s = HDR.format(n="XIAO_nRF52840_SMD_BatHoles", a="smd") + txt("REF**", "8.9 -22.2", "F.SilkS", True)
L = [(1,-18.12),(2,-15.58),(3,-13.04),(4,-10.5),(5,-7.96),(6,-5.42),(7,-2.88)]
R = [(8,-2.88),(9,-5.42),(10,-7.96),(11,-10.5),(12,-13.04),(13,-15.58),(14,-18.12)]
for n, y in L:
    s += f'  (pad "{n}" smd roundrect (at 0.835 {y}) (size 2.75 2) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25))\n'
for n, y in R:
    s += f'  (pad "{n}" smd roundrect (at 17 {y}) (size 2.75 2) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25))\n'
s += '  (pad "19" thru_hole oval (at 4.445 -10.8135) (size 2.5 1.2) (drill 0.7) (layers "*.Cu" "*.Mask"))\n'
s += '  (pad "20" thru_hole oval (at 4.445 -12.7185) (size 2.5 1.2) (drill 0.7) (layers "*.Cu" "*.Mask"))\n'
s += rect(0, -21, 17.8, 0, "F.SilkS", 0.15)
s += rect(5.0, -22.4, 12.8, -19.5, "F.SilkS", 0.12)      # USB-C mark
s += f'  (fp_text user "USB" (at 8.9 -20.5) (layer "F.SilkS") (effects (font (size 0.8 0.8) (thickness 0.12))))\n'
s += f'  (fp_text user "XIAO nRF52840" (at 8.9 -7) (layer "F.SilkS") (effects (font (size 0.9 0.9) (thickness 0.13))))\n'
for n, y in L: s += f'  (fp_text user "D{n-1}" (at 3.2 {y}) (layer "F.SilkS") (effects (font (size 0.8 0.8) (thickness 0.12))))\n'
for (n, y), lab in zip(R, ["D7","D8","D9","D10","3V3","GND","5V"]):
    s += f'  (fp_text user "{lab}" (at 14.4 {y}) (layer "F.SilkS") (effects (font (size 0.8 0.8) (thickness 0.12))))\n'
s += f'  (fp_text user "BAT+" (at 4.445 -9.3) (layer "B.SilkS") (effects (font (size 0.8 0.8) (thickness 0.12)) (justify mirror)))\n'
s += f'  (fp_text user "BAT-" (at 4.445 -14.2) (layer "B.SilkS") (effects (font (size 0.8 0.8) (thickness 0.12)) (justify mirror)))\n'
s += rect(-0.8, -21.3, 18.6, 0.3, "F.CrtYd", 0.05)
s += ")\n"
open(f"{LIB}/XIAO_nRF52840_SMD_BatHoles.kicad_mod", "w").write(s)

# 3) Panasonic EVQWGD001 roller encoder (pads from Ergogen's scrollwheel.js). The PCB cut-out
#    for the wheel is drawn on the board outline, not here.
s = HDR.format(n="Roller_EVQWGD001", a="through_hole") + txt("REF**", "0 -8", "F.SilkS", True)
for n, x, y in [("S1",-6.85,-6.2),("S2",-5,-6.2),("A",-5.625,-3.81),("B",-5.625,-1.27),("C",-5.625,1.27),("D",-5.625,3.81)]:
    s += tht(n, x, y, 1.6, 0.9)
s += npth(-5.625, 6.3, 1.5)
s += rect(-8.4, -6.4, 8.4, 7.4, "F.SilkS", 0.12)
s += rect(7.4, -6.3, 9.8, 7.3, "Dwgs.User", 0.1)
s += f'  (fp_text user "ROLLER" (at 1 0.5) (layer "F.SilkS") (effects (font (size 1 1) (thickness 0.15))))\n'
s += ")\n"
open(f"{LIB}/Roller_EVQWGD001.kicad_mod", "w").write(s)
print("ok")
