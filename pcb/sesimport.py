# Minimal Specctra SES importer for pcbnew (KiCad 7 python can't import SES without the GUI).
import sys, re, pcbnew
S = sys.argv[1]
b = pcbnew.LoadBoard(f"/home/claude/pcb/wk42_{S}.kicad_pcb")
txt = open(f"/home/claude/pcb/wk42_{S}.ses").read()
res = float(re.search(r"\(routes\s*\(resolution um (\d+)\)", txt).group(1))
def mm(v): return pcbnew.FromMM(float(v) / res / 1000.0)
def P(x, y): return pcbnew.VECTOR2I(mm(x), -mm(y))
toks = re.findall(r"\(|\)|\"[^\"]*\"|[^\s()]+", txt[txt.index("(network_out"):])
def parse(i):
    out = []
    while i < len(toks):
        t = toks[i]
        if t == "(":
            sub, i = parse(i + 1); out.append(sub)
        elif t == ")":
            return out, i + 1
        else:
            out.append(t.strip('"')); i += 1
    return out, i
tree, _ = parse(1)
nets = {n.GetNetname(): n for n in b.GetNetInfo().NetsByName().values()} if False else None
ni = b.GetNetInfo()
layers = {"F.Cu": pcbnew.F_Cu, "B.Cu": pcbnew.B_Cu}
nt = nv = 0
for n in tree:
    if not isinstance(n, list) or n[0] != "net":
        continue
    name = n[1]
    netobj = ni.GetNetItem(name)
    for item in n[2:]:
        if item[0] == "wire":
            path = item[1]
            assert path[0] == "path"
            layer, width = path[1], path[2]
            co = path[3:]
            pts = [(co[k], co[k + 1]) for k in range(0, len(co) - 1, 2)]
            for a, c in zip(pts, pts[1:]):
                tr = pcbnew.PCB_TRACK(b)
                tr.SetStart(P(*a)); tr.SetEnd(P(*c))
                tr.SetWidth(mm(width)); tr.SetLayer(layers[layer]); tr.SetNet(netobj)
                b.Add(tr); nt += 1
        elif item[0] == "via":
            v = pcbnew.PCB_VIA(b)
            v.SetPosition(P(item[2], item[3]))
            v.SetWidth(pcbnew.FromMM(0.6)); v.SetDrill(pcbnew.FromMM(0.3))
            v.SetLayerPair(pcbnew.F_Cu, pcbnew.B_Cu); v.SetNet(netobj)
            b.Add(v); nv += 1
b.Save(f"/home/claude/pcb/wk42_{S}_routed.kicad_pcb")
print(S, "tracks", nt, "vias", nv)
