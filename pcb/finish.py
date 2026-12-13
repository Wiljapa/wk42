# Adds GND pours on both layers, fills them and writes a DRC report.
import sys, pcbnew
S = sys.argv[1]
b = pcbnew.LoadBoard(f"/home/claude/pcb/wk42_{S}_routed.kicad_pcb")
gnd = b.GetNetInfo().GetNetItem("GND")
bb = b.GetBoardEdgesBoundingBox()
for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
    z = pcbnew.ZONE(b)
    z.SetLayer(layer); z.SetNet(gnd)
    z.SetLocalClearance(pcbnew.FromMM(0.3))
    z.SetMinThickness(pcbnew.FromMM(0.25))
    z.SetPadConnection(pcbnew.ZONE_CONNECTION_THERMAL)
    z.SetThermalReliefGap(pcbnew.FromMM(0.4)); z.SetThermalReliefSpokeWidth(pcbnew.FromMM(0.5))
    z.SetIslandRemovalMode(pcbnew.ISLAND_REMOVAL_MODE_ALWAYS)
    ol = z.Outline(); ol.NewOutline()
    m = pcbnew.FromMM(2)
    for x, y in ((bb.GetLeft()-m, bb.GetTop()-m), (bb.GetRight()+m, bb.GetTop()-m),
                 (bb.GetRight()+m, bb.GetBottom()+m), (bb.GetLeft()-m, bb.GetBottom()+m)):
        ol.Append(x, y)
    b.Add(z)
for f in b.GetFootprints():
    for p in f.Pads():
        if p.GetNetname() == "GND" and f.GetReference() in ("J2",):
            p.SetZoneConnection(pcbnew.ZONE_CONNECTION_FULL)
pcbnew.ZONE_FILLER(b).Fill(b.Zones())
out = f"/home/claude/pcb/wk42_{S}_final.kicad_pcb"
b.Save(out)
ok = pcbnew.WriteDRCReport(b, f"/home/claude/pcb/drc_{S}.rpt", pcbnew.EDA_UNITS_MILLIMETRES, True)
print(S, "drc written", ok)
