import struct, bisect, sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
e=struct.unpack_from("<I",data,0x3C)[0]; coff=e+4
nsec=struct.unpack_from("<H",data,coff+2)[0]; optsz=struct.unpack_from("<H",data,coff+16)[0]
opt=coff+20; IB=struct.unpack_from("<Q",data,opt+24)[0]; so=opt+optsz
S=[]
for i in range(nsec):
    o=so+i*40; nm=data[o:o+8].rstrip(b"\x00").decode()
    vs,va,rs,rp=struct.unpack_from("<IIII",data,o+8); S.append((nm,va,vs,rp,rs))
tx=[s for s in S if s[0]==".text"][0]; TS=IB+tx[1]; text=data[tx[3]:tx[3]+tx[4]]
pd=[s for s in S if s[0]==".pdata"][0]; F=[]
for i in range(0,pd[4]-11,12):
    b,en,_=struct.unpack_from("<III",data,pd[3]+i); F.append((IB+b,IB+en))
F.sort(); st=[f[0] for f in F]
def cont(va):
    i=bisect.bisect_right(st,va)-1
    if i>=0 and F[i][0]<=va<F[i][1]: return F[i]
    return None
def refs(t):
    h=[]
    for p in range(2,len(text)-4):
        if text[p-2]!=0x8D or (text[p-1]&0xC7)!=0x05: continue
        d=struct.unpack_from("<i",text,p)[0]
        if TS+p+4+d==t: h.append(TS+p-2)
    return h
for a in sys.argv[1:]:
    t=int(a,16); r=refs(t)
    print("### %s  %d ref(s)"%(a,len(r)))
    for x in r:
        f=cont(x)
        print("    ref %X  func %s"%(x, "%X..%X size %d"%(f[0],f[1],f[1]-f[0]) if f else "?"))
