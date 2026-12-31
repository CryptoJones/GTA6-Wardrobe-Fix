import sys,struct
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
def va2off(va):
    r=va-IB
    for v,s,rp in [(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200)]:
        if v<=r<v+s: return rp+(r-v)
tgt=int(sys.argv[1],16)
hits=[]
for p in range(0x400,0x400+0x15E200-5):
    if data[p]!=0xE8: continue
    d=struct.unpack_from("<i",data,p+1)[0]
    site=IB+0x1000+(p-0x400)
    if site+5+d==tgt: hits.append(site)
print("callers of 0x%X: %d"%(tgt,len(hits)))
for h in hits: print("  0x%X"%h)
