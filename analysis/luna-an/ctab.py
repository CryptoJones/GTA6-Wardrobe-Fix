import struct,sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200),
      (0x20E000,0xE200,0x1F1200),(0x21D000,0x200,0x1FF400),(0x21E000,0x237E00,0x1FF600),
      (0x456000,0x4A00,0x437400)]
def va2off(va):
    r=va-IB
    for v,s,rp in SECS:
        if v<=r<v+s: return rp+(r-v)
    return None
def cstr(va,n=64):
    o=va2off(va)
    if o is None: return None
    b=data[o:o+n]; z=b.find(b"\x00")
    if z>=0: b=b[:z]
    try: return b.decode()
    except: return None
base=int(sys.argv[1],16); cnt=int(sys.argv[2])
for i in range(cnt):
    a=base+16*i
    o=va2off(a)
    if o is None: break
    p,q=struct.unpack_from("<QQ",data,o)
    s=cstr(p) if IB<=p<IB+0x500000 else None
    print("0x%X  ptr=0x%016X  q=0x%016X  %s"%(a,p,q,repr(s) if s else ""))
