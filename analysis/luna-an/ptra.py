import struct,sys,bisect
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(".text",0x1000,0x15E200,0x400),(".rdata",0x160000,0x77C00,0x15E600),
      (".data",0x1D8000,0x1B000,0x1D6200),(".pdata",0x20E000,0xE200,0x1F1200),
      (".fptable",0x21D000,0x200,0x1FF400),(".rsrc",0x21E000,0x237E00,0x1FF600),
      (".reloc",0x456000,0x4A00,0x437400)]
tg={}
for a in sys.argv[1:]: tg[int(a,16)]=[]
for nm,v,s,rp in SECS:
    for off in range(rp,rp+s-7,8):
        q=struct.unpack_from("<Q",data,off)[0]
        if q in tg:
            tg[q].append((nm,IB+v+(off-rp)))
for t in sorted(tg):
    print("### %X -> %d"%(t,len(tg[t])))
    for nm,va in tg[t]: print("    ptr at %s 0x%X"%(nm,va))
