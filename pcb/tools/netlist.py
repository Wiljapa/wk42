"""Gera docs/schematic.md a partir das placas KiCad (a v1 foi gerada por script, sem esquematico).
Rodar na raiz do repo: python3 pcb/tools/netlist.py"""
import os, re, sys, collections
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "case", "tools"))
from sexp import parse, find, get

def ler(lado):
    b = parse(open(f"pcb/wk42_{lado}.kicad_pcb").read())
    out = []
    for fp in find(b, "footprint"):
        ref = next((p[2] for p in find(fp, "property") if p[1] == "Reference"), None) \
            or next((t[2] for t in find(fp, "fp_text") if t[1] == "reference"), "?")
        pads = {}
        for pd in find(fp, "pad"):
            n = get(pd, "net")
            if n: pads[pd[1]] = n[2] if len(n) > 2 else n[1]
        out.append((ref, fp[1], pads))
    return out

def secao(lado, nome):
    fps = ler(lado); L = [f"## {nome}\n"]
    xiao = next(f for f in fps if f[1].startswith("XIAO"))
    L += ["### XIAO nRF52840 (U1)\n", "| Pad | Net |", "|---|---|"]
    for k, v in sorted(xiao[2].items(), key=lambda kv: (len(kv[0]), kv[0])): L.append(f"| {k} | {v} |")
    outros = [f for f in fps if not f[1].startswith(("XIAO", "Choc", "D_SOD", "MountingHole"))]
    for ref, nm, pads in outros:
        L += [f"\n### {ref} ({nm})\n", "| Pad | Net |", "|---|---|"] + [f"| {k} | {v} |" for k, v in pads.items()]
    sw = {f[0]: f[2] for f in fps if f[1].startswith("Choc")}
    di = {f[0]: f[2] for f in fps if f[1].startswith("D_SOD")}
    L += ["\n### Keys (switch → diode → matrix lines)\n", "Each switch goes from one matrix line through its diode (pad 1 = cathode) to another line. "
          "Charlieplex: every pair of the 7 lines reads 2 keys, one per diode direction.\n",
          "| Switch | Switch pads | Diode | Diode pad 1 (K) | Diode pad 2 (A) |", "|---|---|---|---|---|"]
    for ref in sorted(sw, key=lambda r: int(re.sub(r"\D", "", r) or 0)):
        sp = sw[ref]; meio = [v for v in sp.values() if v.startswith("N_")]
        dl = [r for r, p in di.items() if meio and meio[0] in p.values()]
        dref = dl[0] if dl else "?"; dp = di.get(dref, {})
        L.append(f"| {ref} | {', '.join(f'{k}={v}' for k, v in sp.items())} | {dref} | {dp.get('1','')} | {dp.get('2','')} |")
    return "\n".join(L) + "\n"

hdr = ("# wk42 v1 — connections (generated from the KiCad boards)\n\n"
       "The v1 boards were generated directly with a script (Ergogen positions + KiCad `pcbnew` API), so there is "
       "**no KiCad schematic file**. This page lists every connection taken from the routed boards "
       "(`pcb/tools/netlist.py` regenerates it). Matrix lines R0–R3 / C0–C2 are the 7 charlieplex pins.\n\n")
open("docs/schematic.md", "w").write(hdr + secao("R", "Right half") + "\n" + secao("L", "Left half"))
print("ok")
