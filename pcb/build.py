# Builds the left or right wk42 PCB (placement, outline, nets) with KiCad's pcbnew API.
# Usage: python3 build.py R|L
import sys, math, yaml, pcbnew
from shapely.geometry import Polygon, Point, box
from shapely.ops import unary_union
from shapely import affinity

SIDE = sys.argv[1]
INSET = len(sys.argv) > 2 and sys.argv[2] == "inset"
MIR = SIDE == "L"
SYSLIB = "/usr/share/kicad/footprints"
MYLIB = "/home/claude/pcb/wk42.pretty"
OX, OY = 150.0, 100.0                       # KiCad sheet offset (mm)

pts = yaml.safe_load(open("/home/claude/wk42/out15/points/points.yaml"))

# ---------- geometry in layout coordinates (mm, y up, right-hand orientation) ----------
BALL = (-42.0, -17.0)
ROLLER = (-41.0, -13.0)                      # mirrored for the left half
XIAO_BOX = (-28.7, 25.8, -10.9, 46.8)        # 17.8 x 21, USB at the top edge
SLOT = box(-24.5, -9, -11, 23.5)             # battery slot (12 x 30 cell)
STRIP = box(-30.5, -15, -9, 48)

def mx(x): return -x if MIR else x
def mr(r): return -r if MIR else r

def K(x, y):                                 # layout (y up) -> KiCad (y down)
    return pcbnew.VECTOR2I(pcbnew.FromMM(OX + x), pcbnew.FromMM(OY - y))

def rot(dx, dy, th):                         # rotate a KiCad-local offset by orientation th (ccw on screen)
    t = math.radians(th)
    return dx * math.cos(t) + dy * math.sin(t), -dx * math.sin(t) + dy * math.cos(t)

board = pcbnew.BOARD()
ds = board.GetDesignSettings()
ds.SetCopperLayerCount(2)

nets = {}
def net(name):
    if name not in nets:
        n = pcbnew.NETINFO_ITEM(board, name)
        board.Add(n)
        nets[name] = n
    return nets[name]

def load(lib, name):
    fp = pcbnew.FootprintLoad(lib, name)
    assert fp is not None, name
    return fp

def place(fp, ref, x, y, th, back=False):
    """x, y in layout coords (already mirrored); th = KiCad orientation in degrees."""
    fp.SetReference(ref)
    board.Add(fp)
    fp.SetPosition(K(x, y))
    if back:
        fp.SetLayerAndFlip(pcbnew.B_Cu)
    fp.SetOrientationDegrees(th)
    return fp

def setnet(fp, pad, name):
    for p in fp.Pads():
        if p.GetNumber() == pad:
            p.SetNet(net(name))

def kpad(fp, num):
    for p in fp.Pads():
        if p.GetNumber() == num:
            return p
    raise KeyError(num)

# ---------- duplex matrix ----------
# gpios order for ZMK charlieplex: R0 R1 R2 R3 C0 C1 C2
# rows: top=R0 home=R1 bottom=R2 thumbs=R3 ; column pairs share one pin, one key each diode direction
COLPAIR = {"inner": ("C0", "F"), "index": ("C0", "B"), "middle": ("C1", "F"),
           "ring": ("C1", "B"), "pinky": ("C2", "F"), "outer": ("C2", "B")}
ROW = {"top": "R0", "home": "R1", "bottom": "R2"}
THUMB = {"thumbnear_k_t": ("C0", "F"), "thumbmid_k_t": ("C0", "B"), "thumbfar_k_t": ("C1", "F")}

keys = []            # (name, x, y, r, row, col, dir)
for name, p in pts.items():
    if name.startswith("matrix_"):
        _, col, row = name.split("_")
        c, d = COLPAIR[col]
        keys.append((name, p["x"], p["y"], p["r"], ROW[row], c, d))
    else:
        c, d = THUMB[name]
        keys.append((name, p["x"], p["y"], p["r"], "R3", c, d))
keys.sort(key=lambda k: (-k[2], k[1]))

def diode_for(ref, x, y, th, drive, recv):
    node = f"N_{ref}"
    d = load(SYSLIB + "/Diode_SMD.pretty", "D_SOD-123")
    place(d, "D" + ref[1:], x, y, th, back=True)
    setnet(d, "1", recv)      # cathode -> receiving pin
    setnet(d, "2", node)      # anode   -> switch
    return node

matrix_map = []      # for firmware: (key name, ZMK RC(row, col))
IDX = {"R0": 0, "R1": 1, "R2": 2, "R3": 3, "C0": 4, "C1": 5, "C2": 6}
for i, (name, x, y, r, rw, c, d) in enumerate(keys, 1):
    X, Y, TH = mx(x), y, mr(r)
    drive, recv = (rw, c) if d == "F" else (c, rw)
    ref = f"S{i}"
    sw = load(MYLIB, "Choc_V1V2_Hotswap")
    place(sw, ref, X, Y, TH)
    sw.Reference().SetVisible(False)
    dx, dy = rot(8.1, 0.6, TH)
    node = diode_for(ref, X + dx, Y - dy, TH + 90, drive, recv)
    dfp = board.FindFootprintByReference("D" + ref[1:])
    a, sp = kpad(dfp, "2").GetPosition(), kpad(sw, "2").GetPosition()
    k_ = kpad(dfp, "1").GetPosition()
    if (a - sp).EuclideanNorm() > (k_ - sp).EuclideanNorm():     # anode must face the socket pad
        dfp.SetOrientationDegrees(TH + 270)
    setnet(sw, "1", drive)
    setnet(sw, "2", node)
    matrix_map.append((name, IDX[drive], IDX[recv]))

# ---------- controller ----------
x0, y0, x1, y1 = XIAO_BOX
xl = min(mx(x0), mx(x1))                       # footprint origin = bottom-left corner of the module
xiao = load(MYLIB, "XIAO_nRF52840_SMD_BatHoles")
place(xiao, "U1", xl, y0, 0)
if SIDE == "R":
    pinmap = {"1": "TB_MOTION", "2": "TB_CS", "3": "TB_SCK", "4": "TB_SDIO",
              "5": "R3", "6": "R2", "7": "R1", "8": "C0", "9": "C1", "10": "C2", "11": "R0"}
else:
    pinmap = {"1": "R0", "2": "R1", "3": "R2", "4": "R3", "5": "C0", "6": "C1", "7": "C2",
              "8": "ROT_A", "9": "ROT_B"}
for pnum, n in pinmap.items():
    setnet(xiao, pnum, n)
setnet(xiao, "12", "3V3"); setnet(xiao, "13", "GND"); setnet(xiao, "20", "GND"); setnet(xiao, "19", "VBAT")

# ---------- power: battery connector (back, under the XIAO) + slide switch ----------
xc = xl + 12.3
jst = load(SYSLIB + "/Connector_JST.pretty", "JST_PH_S2B-PH-SM4-TB_1x02-1MP_P2.00mm_Horizontal")
place(jst, "J1", xc, y0 + 5.4, 180, back=True)
setnet(jst, "1", "BAT_IN"); setnet(jst, "2", "GND")

sw_pwr = load(SYSLIB + "/Button_Switch_SMD.pretty", "SW_SPDT_PCM12")
edge = mx(-30.5)
place(sw_pwr, "SW1", edge + (2.45 if not MIR else -2.45), 14.0, 270 if not MIR else 90)
setnet(sw_pwr, "2", "BAT_IN"); setnet(sw_pwr, "3", "VBAT")

# ---------- right: trackball header + cup holes / left: roller ----------
extra_holes = []
if SIDE == "R":
    bx, by = BALL
    hdr = load(SYSLIB + "/Connector_PinHeader_2.54mm.pretty", "PinHeader_1x06_P2.54mm_Vertical")
    place(hdr, "J2", bx + 6.35, by, 270)        # horizontal row centred on the ball
    for pn, n in zip("123456", ["3V3", "GND", "TB_SCK", "TB_SDIO", "TB_CS", "TB_MOTION"]):
        setnet(hdr, pn, n)
    for a in (90, 210, 330):
        extra_holes.append((bx + 15.5 * math.cos(math.radians(a)), by + 15.5 * math.sin(math.radians(a))))
    feature = Point(BALL).buffer(19)
    cutouts = []
else:
    rx, ry = mx(ROLLER[0]), ROLLER[1]
    TH = 210                                     # wheel faces the thumb keys
    rol = load(MYLIB, "Roller_EVQWGD001")
    place(rol, "SW2", rx, ry, TH)
    # click goes into the duplex matrix: drive C1, receive R3 (C1 reverse slot)
    dx, dy = rot(1.0, 2.5, TH)
    node = diode_for("S99", rx + dx, ry - dy, TH, "C1", "R3")
    setnet(rol, "S1", "C1"); setnet(rol, "S2", node)
    setnet(rol, "A", "ROT_A"); setnet(rol, "B", "GND"); setnet(rol, "C", "ROT_B")
    matrix_map.append(("roller_click", IDX["C1"], IDX["R3"]))
    def tf(poly):                                # footprint-local KiCad coords -> layout coords
        t = math.radians(TH)
        out = []
        for (u, v) in poly.exterior.coords:
            a, b = u * math.cos(t) + v * math.sin(t), -u * math.sin(t) + v * math.cos(t)
            out.append((rx + a, ry - b))
        return Polygon(out)
    feature = tf(box(-8.4 - 2.5, -6.6 - 3.5, 9.8 + 2.5, 7.6 + 2.5))
    cutouts = [tf(box(7.4, -6.3, 9.8, 7.3)).buffer(0.3, join_style=2).buffer(-0.3)]

# ---------- outline ----------
def keysq(x, y, r):
    return affinity.translate(affinity.rotate(box(-10.25, -9.75, 10.25, 9.75), r, origin=(0, 0)), x, y)
geo = [keysq(mx(k[1]), k[2], mr(k[3])) for k in keys]
strip = affinity.scale(STRIP, -1, 1, origin=(0, 0)) if MIR else STRIP
slot = affinity.scale(SLOT, -1, 1, origin=(0, 0)) if MIR else SLOT
body = unary_union(geo + [strip, feature]).buffer(4).buffer(-4).buffer(-3).buffer(3)
outline = Polygon(body.exterior.coords)
slot_r = slot.buffer(-2).buffer(2)

def draw_poly(poly):
    c = list(poly.exterior.coords) if hasattr(poly, "exterior") else list(poly.coords)
    for a, b in zip(c, c[1:]):
        s = pcbnew.PCB_SHAPE(board)
        s.SetShape(pcbnew.SHAPE_T_SEGMENT)
        s.SetLayer(pcbnew.Edge_Cuts)
        s.SetWidth(pcbnew.FromMM(0.1))
        s.SetStart(K(*a)); s.SetEnd(K(*b))
        board.Add(s)
outline = outline.simplify(0.02)
g = 0.25 if INSET else 0.0
draw_poly(outline.buffer(-g) if g else outline)
draw_poly(slot_r.buffer(g).simplify(0.02))
for c in cutouts:
    draw_poly(c.buffer(g).simplify(0.02))

# ---------- mounting holes: case holes picked automatically where there is room ----------
obst = []
for fp in board.GetFootprints():
    for p in fp.Pads():
        pos = p.GetPosition()
        X, Y = pcbnew.ToMM(pos.x) - OX, OY - pcbnew.ToMM(pos.y)
        sz = max(pcbnew.ToMM(p.GetSize().x), pcbnew.ToMM(p.GetSize().y))
        obst.append(Point(X, Y).buffer(sz / 2))
def kloc(poly, X, Y, TH):
    return affinity.translate(affinity.rotate(poly, TH, origin=(0, 0)), X, Y)
for k in keys:
    X, Y, TH = mx(k[1]), k[2], mr(k[3])
    obst.append(kloc(box(-7.6, -7.6, 7.6, 7.6), X, Y, TH))            # switch body
    obst.append(kloc(box(-4.7, 2.3, 9.7, 7.4), X, Y, TH))             # socket on the back (y up)
    obst.append(kloc(box(7.2, -3.1, 9.0, 0.7), X, Y, TH))            # diode
xa = min(mx(x0), mx(x1))
obst.append(box(xa - 0.8, y0 - 0.5, xa + 18.6, y1 + 0.5))     # controller
obst.append(slot_r.buffer(1.0))
obst.append(feature.buffer(0.5))
blocked = unary_union(obst)
inner = outline.buffer(-4.0)
cands = []
gx = range(int(outline.bounds[0]), int(outline.bounds[2]) + 1)
gy = range(int(outline.bounds[1]), int(outline.bounds[3]) + 1)
for X in gx:
    for Y in gy:
        P = Point(X, Y)
        if inner.contains(P) and P.distance(blocked) > 2.5:
            cands.append((X, Y))
chosen = []
# greedy farthest-point selection, starting from the corner furthest from the controller
if cands:
    start = max(cands, key=lambda c: (c[0] - xa) ** 2 + (c[1] - y1) ** 2)
    chosen.append(start)
    while len(chosen) < 5:
        best = max(cands, key=lambda c: min((c[0]-a)**2 + (c[1]-b)**2 for a, b in chosen))
        if min((best[0]-a)**2 + (best[1]-b)**2 for a, b in chosen) < 25 ** 2:
            break
        chosen.append(best)
for i, (X, Y) in enumerate(chosen + extra_holes, 1):
    h = load(SYSLIB + "/MountingHole.pretty", "MountingHole_2.2mm_M2")
    place(h, f"H{i}", X, Y, 0)
    h.Reference().SetVisible(False)

# ---------- silkscreen ----------
def text(s, x, y, size=1.2, layer=pcbnew.F_SilkS, th=0):
    t = pcbnew.PCB_TEXT(board)
    t.SetText(s); t.SetLayer(layer)
    t.SetPosition(K(x, y))
    t.SetTextSize(pcbnew.VECTOR2I(pcbnew.FromMM(size), pcbnew.FromMM(size)))
    t.SetTextThickness(pcbnew.FromMM(size * 0.15))
    t.SetTextAngleDegrees(th)
    if layer == pcbnew.B_SilkS:
        t.SetMirrored(True)
    board.Add(t)
text(f"wk42 {SIDE} v1", mx(-27.4), 4.0, 1.0, pcbnew.B_SilkS, 90)
for pnum, sym in (("1", "+"), ("2", "-")):
    pp = kpad(jst, pnum).GetPosition()
    text(sym, pcbnew.ToMM(pp.x) - OX, OY - pcbnew.ToMM(pp.y) + 3.4, 1.4, pcbnew.B_SilkS)
text("ON", mx(-27.5), 18.5, 0.9, pcbnew.F_SilkS)
if SIDE == "R":
    text("3V3 GND SCK SDIO CS MOT", BALL[0], BALL[1] - 3.0, 0.8, pcbnew.F_SilkS)
    text("PAW3222", BALL[0], BALL[1] + 3.0, 0.9, pcbnew.F_SilkS)

# ---------- design rules / net classes ----------
ds.m_TrackMinWidth = pcbnew.FromMM(0.2)
ds.m_MinClearance = pcbnew.FromMM(0.2)
ds.m_ViasMinSize = pcbnew.FromMM(0.6)
ds.m_MinThroughDrill = pcbnew.FromMM(0.3)
ds.m_CopperEdgeClearance = pcbnew.FromMM(0.4)
ns = ds.m_NetSettings
dflt = ns.m_DefaultNetClass
dflt.SetTrackWidth(pcbnew.FromMM(0.25)); dflt.SetClearance(pcbnew.FromMM(0.2))
dflt.SetViaDiameter(pcbnew.FromMM(0.6)); dflt.SetViaDrill(pcbnew.FromMM(0.3))
out = f"/home/claude/pcb/wk42_{SIDE}{'_inset' if INSET else ''}.kicad_pcb"
board.Save(out)
yaml.safe_dump({"side": SIDE, "matrix": matrix_map, "holes": len(chosen) + len(extra_holes),
                "outline_mm": [round(v, 1) for v in outline.bounds]},
               open(f"/home/claude/pcb/wk42_{SIDE}_info.yaml", "w"))
print(out, "keys", len(keys), "holes", len(chosen), "+", len(extra_holes),
      "size %.1f x %.1f" % (outline.bounds[2] - outline.bounds[0], outline.bounds[3] - outline.bounds[1]))
