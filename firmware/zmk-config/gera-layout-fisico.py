#!/usr/bin/env python3
"""Gera boards/shields/wk42/wk42-layouts.dtsi (physical layout do DYA/ZMK Studio)
a partir das posições reais das teclas nas PCBs v1 (KiCad) + dial e trackball.
Uso: python3 gera-layout-fisico.py [previa.png]   (a prévia precisa de Pillow)"""
import re, sys, math
import os
HERE = os.path.dirname(os.path.abspath(__file__))
PCB = os.path.join(HERE, '../../pcb/')
SHIFT = 135.0            # mm: afasta a metade direita (cabe dial + bola entre as metades)
DIAL = (191.0, 113.0, 20.0)   # roller/dial da v1 na placa esquerda (x, y, tamanho mm)
BOLA = (108.0, 117.0, 25.0)   # bola da v1 na placa direita (BALL = -42,-17 do ergogen)
U = 100 / 18; W, H = 95, 90  # 1u = 18 mm; tecla 17,1 x 16,2 mm

def sw(f):
    d = {}
    for b in open(PCB + f).read().split('(footprint "')[1:]:
        if b.startswith('Choc'):
            a = re.search(r'\(at ([-\d. ]+)\)', b).group(1).split()
            d[re.search(r'reference "([^"]+)"', b).group(1)] = (float(a[0]), float(a[1]), float(a[2]) if len(a) > 2 else 0.0)
    return d
L, R = sw('wk42_L.kicad_pcb'), sw('wk42_R.kicad_pcb')
Lrows = [['S9','S5','S3','S1','S2','S4'], ['S15','S11','S8','S6','S7','S10'], ['S18','S17','S14','S12','S13','S16']]
Rrows = [['S4','S2','S1','S3','S5','S9'], ['S10','S7','S6','S8','S11','S15'], ['S16','S13','S12','S14','S17','S18']]
rd = lambda k: (R[k][0] + SHIFT, R[k][1], R[k][2])
keys = []   # (cx, cy, kicad_rot, w_mm|None)
for i in range(3):
    keys += [L[k] + (None,) for k in Lrows[i]] + [rd(k) + (None,) for k in Rrows[i]]
keys += [L[k] + (None,) for k in ['S19','S20','S21']] + [rd(k) + (None,) for k in ['S21','S20','S19']]
keys.append((DIAL[0], DIAL[1], 0.0, DIAL[2]))                 # 42 clique do dial
keys.append((BOLA[0] + SHIFT, BOLA[1], 0.0, BOLA[2]))         # 43 trackball (só desenho)
xmin = min(k[0] for k in keys); ymin = min(k[1] for k in keys)
p = lambda v: f"({int(round(v))})" if round(v) < 0 else str(int(round(v)))
lines, rects = [], []
for cx, cy, r, mm in keys:
    w, h = (W, H) if mm is None else (round(mm * U),) * 2
    X, Y = (cx - xmin) * U + 80, (cy - ymin) * U + 60
    zr = -r * 100              # KiCad: + = anti-horário; ZMK: + = horário
    rects.append((w, h, X - w / 2, Y - h / 2, zr, X, Y))
    if zr == 0: lines.append(f"<&key_physical_attrs {w:3d} {h:3d} {p(X-w/2):>5} {p(Y-h/2):>5}     0     0     0>")
    else:       lines.append(f"<&key_physical_attrs {w:3d} {h:3d} {p(X-w/2):>5} {p(Y-h/2):>5} {p(zr):>6} {p(X):>5} {p(Y):>5}>")
out = f'''#include <physical_layouts.dtsi>

/*
 * GERADO por gera-layout-fisico.py (não editar à mão).
 * Posições e ângulos reais da placa v1: mindinho/externa a 4°, polegares a 10° e 22°.
 * 42 = dial (lugar do roller da v1), 43 = trackball (só desenho, RC(7,1) nunca dispara).
 * Metade direita afastada {SHIFT:.0f} mm. Versão em grade: wk42-layouts-antes-angulo.dtsi
 */
/ {{
    layout_0: layout_0 {{
        compatible = "zmk,physical-layout";
        display-name = "wk42";
        transform = <&default_transform>;
        keys
            = ''' + ',\n              '.join(lines) + ''';
    };
};
'''
open(os.path.join(HERE, 'boards/shields/wk42/wk42-layouts.dtsi'), 'w').write(out)
print(len(lines), 'teclas')
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw, ImageFont
    S = 0.6; mx = max(r[2] + r[0] for r in rects) + 80; my = max(r[3] + r[1] for r in rects) + 80
    im = Image.new('RGB', (int(mx * S), int(my * S)), '#1e1e2e'); d = ImageDraw.Draw(im)
    f = ImageFont.truetype('DejaVuSans.ttf', 14)
    for i, (w, h, x, y, r, rx, ry) in enumerate(rects):
        a = math.radians(r / 100)
        P = [(rx + (px - rx) * math.cos(a) - (py - ry) * math.sin(a), ry + (px - rx) * math.sin(a) + (py - ry) * math.cos(a))
             for px, py in [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]]
        P = [(px * S, py * S) for px, py in P]
        d.polygon(P, fill='#45475a' if i < 42 else '#a6476a', outline='#cdd6f4')
        d.text((sum(q[0] for q in P) / 4, sum(q[1] for q in P) / 4), ['', '', ][0] + ('dial' if i == 42 else 'bola' if i == 43 else str(i)), fill='white', font=f, anchor='mm')
    im.save(sys.argv[1]); print(sys.argv[1])
