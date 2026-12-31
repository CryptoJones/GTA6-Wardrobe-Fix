import struct
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
def off2va(o): return IB+0x1000+(o-0x400)
def va2off(va): return 0x400+(va-IB-0x1000)
def rd(o,n): return data[o:o+n]
def cstr_va(va):
    if not (IB+0x160000<=va<IB+0x160000+0x77C00): return None
    o=0x15E600+(va-IB-0x160000); e=data.find(b"\x00",o); s=data[o:e]
    return s.decode("latin1") if 0<len(s)<80 and all(32<=ord(c)<127 for c in s.decode("latin1")) else None
# find E8 rel32 calls to 0x1800D48E0
TGT=IB+0xD48E0
res=[]
for p in range(0,len(data)-5):
    if data[p]!=0xE8: continue
    d=struct.unpack_from("<i",data,p+1)[0]
    va=off2va(p)
    if va is None: continue
    if va+5+d==TGT:
        res.append((p,va))
print("callers of ini-register: %d"%len(res))
for p,va in res:
    # scan back up to 24 bytes for two lea rip-rel
    leas=[]
    for q in range(p-1,p-26,-1):
        if data[q]==0x8D and (data[q+1]&0xC7)==0x05:
            d2=struct.unpack_from("<i",data,q+2)[0]
            t=IB+0x1000+(q-0x400)+4+d2
            leas.append((q,t))
        if len(leas)==2: break
    leas.reverse()
    ks=[cstr_va(t) for _,t in leas]
    print("0x%08X  leas=%s  strs=%s"%(va,[hex(t) for _,t in leas],ks))
