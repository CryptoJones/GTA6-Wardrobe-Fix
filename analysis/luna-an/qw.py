import sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200),
      (0x20E000,0xE200,0x1F1200),(0x21D000,0x200,0x1FF400),(0x21E000,0x237E00,0x1FF600),(0x456000,0x4A00,0x437400)]
def va2off(va):
    r=va-IB
    for v,s,rp in SECS:
        if v<=r<v+s: return rp+(r-v)
    return None
import struct
n=int(sys.argv[1]) if sys.argv[1].lstrip("-").isdigit() else 8
for a in sys.argv[2 if sys.argv[1].lstrip("-").isdigit() else 1:]:
    va=int(a,16); o=va2off(va)
    if o is None: print("0x%X no section"%va); continue
    print("-- 0x%X (file 0x%X)"%(va,o))
    for i in range(n):
        q=struct.unpack_from("<Q",data,o+8*i)[0]
        print("   +0x%02X  0x%016X"%(8*i,q))
