import struct,sys,bisect
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SEGS=[(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200)]
def va2off(va):
    r=va-IB
    for v,s,rp in SEGS:
        if v<=r<v+s: return rp+(r-v)
def off2va(o):
    for v,s,rp in SEGS:
        if rp<=o<rp+s: return IB+v+(o-rp)
def cstr(va):
    o=va2off(va)
    if o is None: return None
    e=data.find(b"\x00",o); s=data[o:e]
    if len(s)<3 or len(s)>220: return None
    try: t=s.decode("latin1")
    except: return None
    if not all(32<=ord(c)<127 for c in t): return None
    return t
a=int(sys.argv[1],16); b=int(sys.argv[2],16)
TS=IB+0x1000
seen=set()
for p in range(2,len(data)-4):
    if data[p-2]!=0x8D or (data[p-1]&0xC7)!=0x05: continue
    va=TS+(p-0x400+0x400-0x400)  # placeholder
    va=IB+0x1000+(p-0x400)
    if va<a or va>=b: continue
    d=struct.unpack_from("<i",data,p)[0]
    t=IB+0x1000+(p-0x400)+4+d
    s=cstr(t)
    if s and t not in seen:
        seen.add(t)
        print("0x%X  lea -> 0x%X  %r"%(va,t,s))
