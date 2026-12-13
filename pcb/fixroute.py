# Small two-layer grid router that completes nets the auto-router left open.
# Usage: python3 fixroute.py R|L   (works on wk42_<S>_routed.kicad_pcb in place)
import sys, heapq, math
import numpy as np, pcbnew, shapely
from shapely.geometry import Point, LineString, Polygon, box
from shapely.ops import unary_union, polygonize

S = sys.argv[1]
F = f"/home/claude/pcb/wk42_{S}_routed.kicad_pcb"
b = pcbnew.LoadBoard(F)
G = 0.1                      # grid (mm)
TW, CL, VD = 0.25, 0.23, 0.6  # track width, clearance, via diameter
EDGE = 0.4
mm = pcbnew.ToMM
LAY = {pcbnew.F_Cu: 0, pcbnew.B_Cu: 1}

# ---------- board outline ----------
segs = [LineString([(mm(d.GetStart().x), mm(d.GetStart().y)), (mm(d.GetEnd().x), mm(d.GetEnd().y))])
        for d in b.GetDrawings() if d.GetLayer() == pcbnew.Edge_Cuts]
polys = sorted(polygonize(unary_union(segs)), key=lambda p: -p.area)
outer = polys[0]
area = outer
for p in polys[1:]:
    area = area.difference(p)

# ---------- copper items: (net, layer set, shape) ----------
items = []
def padshape(p):
    poly = p.GetEffectivePolygon()
    pts = []
    for i in range(poly.OutlineCount()):
        o = poly.Outline(i)
        pts.append(Polygon([(mm(o.CPoint(k).x), mm(o.CPoint(k).y)) for k in range(o.PointCount())]))
    return unary_union(pts)
holes = []
for f in b.GetFootprints():
    for p in f.Pads():
        if p.GetAttribute() == pcbnew.PAD_ATTRIB_NPTH:
            holes.append(Point(mm(p.GetPosition().x), mm(p.GetPosition().y)).buffer(mm(p.GetDrillSize().x) / 2))
            continue
        lays = {LAY[l] for l in (pcbnew.F_Cu, pcbnew.B_Cu) if p.IsOnLayer(l)}
        shp = padshape(p)
        if p.GetAttribute() == pcbnew.PAD_ATTRIB_PTH:
            holes_pth = True
        items.append((p.GetNetname(), lays, shp))
for t in b.GetTracks():
    if t.GetClass() == "PCB_VIA":
        c = Point(mm(t.GetPosition().x), mm(t.GetPosition().y)).buffer(mm(t.GetWidth()) / 2)
        items.append((t.GetNetname(), {0, 1}, c))
    else:
        ls = LineString([(mm(t.GetStart().x), mm(t.GetStart().y)), (mm(t.GetEnd().x), mm(t.GetEnd().y))])
        items.append((t.GetNetname(), {LAY[t.GetLayer()]}, ls.buffer(mm(t.GetWidth()) / 2, cap_style=1)))

x0, y0, x1, y1 = outer.bounds
nx, ny = int((x1 - x0) / G) + 3, int((y1 - y0) / G) + 3
XS = x0 - G + np.arange(nx) * G
YS = y0 - G + np.arange(ny) * G
GX, GY = np.meshgrid(XS, YS, indexing="ij")

def raster(geom):
    if geom.is_empty:
        return np.zeros((nx, ny), bool)
    shapely.prepare(geom)
    return shapely.contains_xy(geom, GX, GY)

inside_track = raster(area.buffer(-(EDGE + TW / 2)))
inside_via = raster(area.buffer(-(EDGE + VD / 2)))
hole_geo = unary_union(holes) if holes else Polygon()
hole_t = raster(hole_geo.buffer(TW / 2 + 0.3)) if holes else np.zeros((nx, ny), bool)
hole_v = raster(hole_geo.buffer(VD / 2 + 0.3)) if holes else np.zeros((nx, ny), bool)

def net_obstacles(net):
    """blocked[layer] for tracks, and blocked via cells, ignoring copper of `net`."""
    bt, bv = [], np.zeros((nx, ny), bool)
    for L in (0, 1):
        g = unary_union([s for n, ls, s in items if n != net and L in ls])
        bt.append(raster(g.buffer(TW / 2 + CL)) | ~inside_track | hole_t)
        bv |= raster(g.buffer(VD / 2 + CL))
    bv |= ~inside_via | hole_v
    return bt, bv

def components(net):
    sh = [(ls, s) for n, ls, s in items if n == net]
    comp = list(range(len(sh)))
    def find(i):
        while comp[i] != i:
            comp[i] = comp[comp[i]]; i = comp[i]
        return i
    for i in range(len(sh)):
        for j in range(i + 1, len(sh)):
            if sh[i][0] & sh[j][0] and sh[i][1].distance(sh[j][1]) < 1e-3:
                comp[find(i)] = find(j)
    groups = {}
    for i, (ls, s) in enumerate(sh):
        groups.setdefault(find(i), []).append((ls, s))
    return list(groups.values())

def cells_of(group):
    m = [np.zeros((nx, ny), bool), np.zeros((nx, ny), bool)]
    for ls, s in group:
        r = raster(s.buffer(-0.05) if s.area > 0.1 else s)
        for L in ls:
            m[L] |= r
    return m

DIRS = [(1, 0, 1), (-1, 0, 1), (0, 1, 1), (0, -1, 1), (1, 1, 1.414), (1, -1, 1.414), (-1, 1, 1.414), (-1, -1, 1.414)]
VIA_COST = 40

def astar(start, goal, bt, bv):
    gl = np.argwhere(goal[0] | goal[1])
    gc = gl.mean(axis=0)
    dist = {}
    pq = []
    for L in (0, 1):
        for (i, j) in np.argwhere(start[L]):
            dist[(i, j, L)] = 0
            heapq.heappush(pq, (math.hypot(i - gc[0], j - gc[1]), 0, i, j, L, None))
    prev = {}
    seen = set()
    while pq:
        f, g, i, j, L, pv = heapq.heappop(pq)
        if (i, j, L) in seen:
            continue
        seen.add((i, j, L)); prev[(i, j, L)] = pv
        if goal[L][i, j]:
            path = [(i, j, L)]
            while prev[path[-1]] is not None:
                path.append(prev[path[-1]])
            return path[::-1]
        if len(seen) > 3_000_000:
            return None
        nbrs = [(i + di, j + dj, L, c) for di, dj, c in DIRS]
        if not bv[i, j]:
            nbrs.append((i, j, 1 - L, VIA_COST))
        for a, c_, M, cost in nbrs:
            if not (0 <= a < nx and 0 <= c_ < ny) or (a, c_, M) in seen:
                continue
            if bt[M][a, c_] and not goal[M][a, c_] and not start[M][a, c_]:
                continue
            ng = g + cost
            if ng < dist.get((a, c_, M), 1e18):
                dist[(a, c_, M)] = ng
                heapq.heappush(pq, (ng + math.hypot(a - gc[0], c_ - gc[1]), ng, a, c_, M, (i, j, L)))
    return None

def emit(path, net):
    netobj = b.GetNetInfo().GetNetItem(net)
    P = lambda i, j: pcbnew.VECTOR2I(pcbnew.FromMM(float(XS[i])), pcbnew.FromMM(float(YS[j])))
    new = []
    k = 0
    while k < len(path) - 1:
        i, j, L = path[k]
        if path[k + 1][2] != L:                        # via
            v = pcbnew.PCB_VIA(b); v.SetPosition(P(i, j))
            v.SetWidth(pcbnew.FromMM(VD)); v.SetDrill(pcbnew.FromMM(0.3))
            v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu); v.SetNet(netobj); b.Add(v)
            new.append((net, {0, 1}, Point(float(XS[i]), float(YS[j])).buffer(VD / 2)))
            k += 1; continue
        m = k + 1                                       # extend straight run
        d = (path[m][0] - i, path[m][1] - j)
        while m + 1 < len(path) and path[m + 1][2] == L and (path[m + 1][0] - path[m][0], path[m + 1][1] - path[m][1]) == d:
            m += 1
        a, c = path[m][0], path[m][1]
        t = pcbnew.PCB_TRACK(b); t.SetStart(P(i, j)); t.SetEnd(P(a, c))
        t.SetWidth(pcbnew.FromMM(TW)); t.SetLayer(pcbnew.F_Cu if L == 0 else pcbnew.B_Cu); t.SetNet(netobj); b.Add(t)
        new.append((net, {L}, LineString([(float(XS[i]), float(YS[j])), (float(XS[a]), float(YS[c]))]).buffer(TW / 2)))
        k = m
    items.extend(new)

nets = sorted({n for n, _, _ in items if n and n != "GND"})
total = 0; fails = []
for net in nets:
    while True:
        comps = components(net)
        if len(comps) <= 1:
            break
        comps.sort(key=lambda g: -sum(s.area for _, s in g))
        start = cells_of(comps[0])
        goal = [np.zeros((nx, ny), bool), np.zeros((nx, ny), bool)]
        for g in comps[1:]:
            c = cells_of(g); goal[0] |= c[0]; goal[1] |= c[1]
        bt, bv = net_obstacles(net)
        path = astar(start, goal, bt, bv)
        if not path:
            fails.append(net); break
        emit(path, net); total += 1
b.Save(F)
print(S, "routed", total, "fails", fails)
