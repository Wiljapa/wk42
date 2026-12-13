import re, math, sys, json
def parse(s):
    toks=re.findall(r'\(|\)|"(?:\\.|[^"\\])*"|[^\s()]+',s); i=0
    def rd():
        nonlocal i
        t=toks[i]; i+=1
        if t=='(':
            L=[]
            while toks[i]!=')': L.append(rd())
            i+=1; return L
        return t.strip('"') if t.startswith('"') else t
    return rd()
def find(n,k): return [c for c in n if isinstance(c,list) and c and c[0]==k]
def get(n,k):
    r=find(n,k); return r[0] if r else None
T=lambda x,y:(x-150,100-y)
def fpxf(fx,fy,fr,px,py):
    a=math.radians(-fr)  # kicad rot ccw in screen (y down) -> 
    # KiCad: positive angle = CCW on screen; with y down, rotation matrix uses -angle
    c,s=math.cos(math.radians(fr)),math.sin(math.radians(fr))
    X=fx+px*c+py*s; Y=fy-px*s+py*c
    return T(X,Y)
