# Extrai Edge.Cuts e footprints de wk42_R.kicad_pcb -> JSON em coordenadas de layout (x-150, 100-y)
import re, sys, json, math
src = open(sys.argv[1]).read()
T = lambda x,y: (x-150, 100-y)
segs=[]
for m in re.finditer(r'\(gr_line\s+\(start ([-\d.]+) ([-\d.]+)\)\s+\(end ([-\d.]+) ([-\d.]+)\)[^()]*\(stroke[^)]*\)[^)]*\)\)?\s*\(layer "Edge.Cuts"\)', src):
    a,b,c,d=map(float,m.groups()); segs.append([T(a,b),T(c,d)])
for m in re.finditer(r'\(gr_arc\s+\(start ([-\d.]+) ([-\d.]+)\)\s+\(mid ([-\d.]+) ([-\d.]+)\)\s+\(end ([-\d.]+) ([-\d.]+)\)[\s\S]{0,120}?\(layer "Edge.Cuts"\)', src):
    v=list(map(float,m.groups())); P=[T(v[0],v[1]),T(v[2],v[3]),T(v[4],v[5])]
    (ax,ay),(bx,by),(cx,cy)=P
    d=2*(ax*(by-cy)+bx*(cy-ay)+cx*(ay-by))
    ux=((ax*ax+ay*ay)*(by-cy)+(bx*bx+by*by)*(cy-ay)+(cx*cx+cy*cy)*(ay-by))/d
    uy=((ax*ax+ay*ay)*(cx-bx)+(bx*bx+by*by)*(ax-cx)+(cx*cx+cy*cy)*(bx-ax))/d
    r=math.hypot(ax-ux,ay-uy); n=lambda t:t%(2*math.pi)
    a0=math.atan2(ay-uy,ax-ux); am=math.atan2(by-uy,bx-ux); a1=math.atan2(cy-uy,cx-ux)
    span=n(a1-a0) if n(am-a0)<n(a1-a0) else -n(a0-a1)
    k=max(4,int(abs(span)*r/0.5))
    pts=[(ux+r*math.cos(a0+span*i/k),uy+r*math.sin(a0+span*i/k)) for i in range(k+1)]; pts[0]=P[0]; pts[-1]=P[2]
    segs.append(pts)
for m in re.finditer(r'\(gr_circle\s+\(center ([-\d.]+) ([-\d.]+)\)\s+\(end ([-\d.]+) ([-\d.]+)\)[\s\S]{0,120}?\(layer "Edge.Cuts"\)', src):
    print("circle", T(*map(float,m.groups()[:2])))
key=lambda p:(round(p[0],2),round(p[1],2))
loops=[];used=[False]*len(segs)
for i in range(len(segs)):
    if used[i]: continue
    used[i]=True; L=list(segs[i]); ch=True
    while ch and key(L[0])!=key(L[-1]):
        ch=False
        for j in range(len(segs)):
            if used[j]: continue
            s=segs[j]
            if key(s[0])==key(L[-1]): L+=s[1:];used[j]=ch=True
            elif key(s[-1])==key(L[-1]): L+=s[::-1][1:];used[j]=ch=True
    loops.append(L)
area=lambda l:0.5*abs(sum(l[k][0]*l[k+1][1]-l[k+1][0]*l[k][1] for k in range(len(l)-1)))
loops.sort(key=area,reverse=True)
fps=[]
for m in re.finditer(r'\(footprint "([^"]+)"[\s\S]{0,300}?\(at ([-\d.]+) ([-\d.]+)(?: ([-\d.]+))?\)[\s\S]{0,2000}?\(property "Reference" "([^"]+)"|\(footprint "([^"]+)"[\s\S]{0,300}?\(at ([-\d.]+) ([-\d.]+)(?: ([-\d.]+))?\)[\s\S]{0,2000}?\(fp_text reference "([^"]+)"', src):
    g=[x for x in m.groups() if x is not None] if False else m.groups()
    if g[0]: name,x,y,r,ref=g[0:5]
    else: name,x,y,r,ref=g[5:10]
    fps.append(dict(name=name,ref=ref,xy=T(float(x),float(y)),rot=float(r or 0)))
json.dump(dict(loops=loops,areas=[area(l) for l in loops],fps=fps),open(sys.argv[2],'w'))
print(len(segs),"segs",len(loops),"loops",[round(area(l)) for l in loops[:6]],"closed",key(loops[0][0])==key(loops[0][-1]))
xs=[p[0] for p in loops[0]];ys=[p[1] for p in loops[0]];print("bbox",min(xs),max(xs),min(ys),max(ys))
for f in fps: print(f['name'],f['ref'],[round(v,2) for v in f['xy']],f['rot'])
