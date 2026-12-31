import sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
def va2off(va):
    r=va-IB
    for v,s,rp in [(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200),(0x20E000,0xE200,0x1F1200),(0x21D000,0x200,0x1FF400),(0x21E000,0x237E00,0x1FF600),(0x456000,0x4A00,0x437400)]:
        if v<=r<v+s: return rp+(r-v)
    return None
for a in sys.argv[1:]:
    va=int(a,16); o=va2off(va)
    if o is None: print("0x%s -> no section"%a); continue
    e=data.find(b"\x00",o); s=data[o:e]
    try: t=s.decode("latin1")
    except: t="<undecodable>"
    ok = t and all(32<=ord(c)<127 for c in t)
    print("0x%s  %s  %r"%(a, "OK " if ok else "BAD", t[:120]))
