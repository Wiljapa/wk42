# Versao ESQUERDA do reforcos.py: APOIOS (pinos embaixo da PCB) e CLIPES -> wk42_L_reforcos.scad  (2026-12-02)
# uso: ~/.venv-3d/bin/python -I ferramentas/reforcos_L.py <wk42_L.kicad_pcb> ferramentas/wk42_L_dados.scad ferramentas/wk42_L_reforcos.scad
import sys, json, math, re, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sexp import parse, find, get, fpxf
from shapely.geometry import Polygon, Point, box
from shapely.ops import unary_union
from shapely import affinity
import numpy as np
pcb = parse(open(sys.argv[1]).read()); dados = open(sys.argv[2]).read()
arr = lambda n: json.loads(re.search(n + r'\s*=\s*(\[.*?\]);', dados, re.S).group(1))
PTS = arr('CONTORNO_L'); C = Polygon(PTS); R = Polygon(arr('RASGO_BAT_L')); RD = Polygon(arr('RASGO_DIAL_L')); TECLAS = arr('TECLAS_L')
DIAL = (41, -13); TORRES = [(-31, -7), (24, -16)]
ADAPT = affinity.rotate(box(DIAL[0]-7.4, DIAL[1]-3.5, DIAL[0]+7.4, DIAL[1]+3.5), 85, origin=DIAL)   # plaquinha do dial (13,8 x 6) + folga
def P(fp, px, py):
    at = get(fp, 'at'); return fpxf(float(at[1]), float(at[2]), float(at[3]) if len(at) > 3 else 0, px, py)
keep = []
for fp in find(pcb, 'footprint'):
    n = fp[1]
    if n == 'Choc_V1V2_Hotswap':
        pts = []
        for x, y, h in [(-3.275, -5.95, 1.3), (8.275, -3.75, 1.3)]:
            pts += [P(fp, x + dx, y + dy) for dx in (-h, h) for dy in (-h, h)]
        for x, y, r in [(0, -5.95, 2.4), (5, -3.75, 2.4)]:
            pts += [P(fp, x + r*math.cos(t*math.pi/8), y + r*math.sin(t*math.pi/8)) for t in range(16)]
        keep.append(Polygon(pts).convex_hull.buffer(0.6))
        for x, y, r in [(0, 0, 3.3), (-5.5, 0, 1.75), (5.5, 0, 1.75)]:
            keep.append(Point(P(fp, x, y)).buffer(r))
    cy = [g for g in fp if isinstance(g, list) and g[0] == 'fp_line' and get(g, 'layer')[1] == 'B.CrtYd']
    if cy:
        pts = []
        for g in cy:
            s = get(g, 'start'); e = get(g, 'end'); pts += [P(fp, float(s[1]), float(s[2])), P(fp, float(e[1]), float(e[2]))]
        keep.append(Polygon(pts).convex_hull.buffer(0.5))
    for p in find(fp, 'pad'):
        if p[2] == 'thru_hole' or (p[2] == 'np_thru_hole' and n != 'Choc_V1V2_Hotswap'):
            pa = get(p, 'at'); sz = get(p, 'size')
            keep.append(Point(P(fp, float(pa[1]), float(pa[2]))).buffer(max(float(sz[1]), float(sz[2]))/2 + 0.8))
keep += [R.buffer(0.8), RD.buffer(1.0), ADAPT.buffer(0.8)]
for t in TORRES: keep.append(Point(t).buffer(3.0))
livre = C.buffer(-0.3).difference(unary_union(keep))
cands = [(x, y) for x in np.arange(-103, 56, 0.5) for y in np.arange(-36, 49, 0.5)
         if livre.contains(Point(x, y)) and livre.boundary.distance(Point(x, y)) >= 1.9]
apoios = []
for t in TECLAS:
    best = min(((math.hypot(x - t[0], y - t[1]), x, y) for x, y in cands), default=None)
    if best and best[0] <= 9 and all(math.hypot(best[1] - a[0], best[2] - a[1]) > 7 for a in apoios):
        apoios.append((best[1], best[2]))
# CLIPES: espelho dos lugares da direita (parede do mindinho x2, borda de cima x3, de baixo x2, lado do XIAO x1)
LUGARES = [(2, 0.25), (2, 0.75), (208, 0.5), (237, 0.5), (196, 0.5), (13, 0.5), (33, 0.5), (160, 0.78)]
clipes = []
for i, f in LUGARES:
    a, b = PTS[i], PTS[(i+1) % len(PTS)]
    x, y = a[0] + f*(b[0]-a[0]), a[1] + f*(b[1]-a[1])
    ang = math.degrees(math.atan2(a[1]-b[1], a[0]-b[0]))   # contorno anti-horario: sentido invertido -> +Y local para fora
    nx, ny = -math.sin(math.radians(ang)), math.cos(math.radians(ang))
    assert not C.contains(Point(x + nx, y + ny)), ('clipe virado para dentro', i)
    clipes.append((round(x, 3), round(y, 3), round(ang, 2)))
sw = unary_union([affinity.rotate(box(t[0]-7.8, t[1]-7.8, t[0]+7.8, t[1]+7.8), t[2], origin=(t[0], t[1])) for t in TECLAS])
for x, y, a in clipes:
    r = affinity.rotate(box(-4.4, 0.3, 4.4, 2.0), a, origin=(0, 0)); r = affinity.translate(r, x, y)
    print('clipe', (x, y, a), 'dist vao switch %.2f' % r.distance(sw), 'dist torre %.1f' % min(math.dist((x, y), t) for t in TORRES))
with open(sys.argv[3], 'w') as o:
    o.write('// gerado por ferramentas/reforcos_L.py\n')
    o.write('APOIOS = %s;\n' % json.dumps([[round(x, 2), round(y, 2)] for x, y in apoios]))
    o.write('CLIPES = %s;\n' % json.dumps([list(c) for c in clipes]))
print(len(apoios), 'apoios', len(clipes), 'clipes')
