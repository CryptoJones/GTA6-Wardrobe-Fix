import struct
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
def off2va(o): return IB+0x1000+(o-0x400)
def cstr(t):
    if not (IB+0x160000<=t<IB+0x160000+0x77C00): return None
    o=0x15E600+(t-IB-0x160000); e=data.find(b"\x00",o); s=data[o:e]
    try: u=s.decode("latin1")
    except: return None
    return u if 0<len(u)<80 and all(32<=ord(c)<127 for c in u) else None
TGT=IB+0xD48E0
rows=[]
for p in range(0,len(data)-5):
    if data[p]!=0xE8: continue
    d=struct.unpack_from("<i",data,p+1)[0]
    va=off2va(p)
    if va+5+d!=TGT: continue
    # find preceding 40 bytes of code; locate lea rip-rel targets in order
    lo=max(0,p-40)
    leas=[]
    for q in range(lo,p-3):
        if data[q]==0x8D and (data[q+1]&0xC7)==0x05:
            d2=struct.unpack_from("<i",data,q+2)[0]
            leas.append(IB+0x1000+(q-0x400)+4+d2)
    rows.append((va,leas))
print("%d ini-register call sites"%len(rows))
for va,leas in rows:
    ks=[cstr(t) for t in leas]
    print("0x%08X  %s  %s"%(va," ".join("%X"%t for t in leas),ks))
