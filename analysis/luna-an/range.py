import sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(".text",0x1000,0x15E200,0x400),(".rdata",0x160000,0x77C00,0x15E600),
      (".data",0x1D8000,0x1B000,0x1D6200),(".pdata",0x20E000,0xE200,0x1F1200),
      (".fptable",0x21D000,0x200,0x1FF400),(".rsrc",0x21E000,0x237E00,0x1FF600),
      (".reloc",0x456000,0x4A00,0x437400)]
def va2off(va):
    r=va-IB
    for nm,v,s,rp in SECS:
        if v<=r<v+s: return rp+(r-v)
    return None
lo=int(sys.argv[1],16); hi=int(sys.argv[2],16)
o=va2off(lo)
if o is None: sys.exit("no section")
b=data[o:va2off(hi)] if va2off(hi) else data[o:]
i=0
while i<len(b):
    z=b.find(b"\x00",i)
    if z<0: break
    s=b[i:z]
    if s and all(32<=c<127 for c in s) and len(s)>=2:
        print("0x%X  %r"%(lo+i,s.decode()))
    i=z+1
