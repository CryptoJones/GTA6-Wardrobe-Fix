import re,sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200),
      (0x20E000,0xE200,0x1F1200),(0x21D000,0x200,0x1FF400),(0x21E000,0x237E00,0x1FF600),
      (0x456000,0x4A00,0x437400)]
def off2va(o):
    for v,s,rp in SECS:
        if rp<=o<rp+s: return IB+v+(o-rp)
    return None
pat=re.compile(rb'[\x20-\x7e]{5,}')
seen={}
for m in pat.finditer(data):
    s=m.group().decode(); va=off2va(m.start())
    if va is None: continue
    seen.setdefault(s,[]).append(va)
keys=sys.argv[1:] or [None]
out=[]
for s,vas in seen.items():
    for k in keys:
        if k is None or k.lower() in s.lower(): out.append((vas[0],s)); break
out.sort(key=lambda t:t[0])
for va,s in out: print("0x%X  %s"%(va,s[:160]))
