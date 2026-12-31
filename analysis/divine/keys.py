import struct,sys,re
p='/tmp/divine/DiVIne.asi'
d=open(p,'rb').read()
# sections
n=struct.unpack_from('<H',d,6)[0]
opt=struct.unpack_from('<H',d,0x14+2)[0] if False else None
pe=struct.unpack_from('<I',d,0x3c)[0]
nsec=struct.unpack_from('<H',d,pe+6)[0]
optsize=struct.unpack_from('<H',d,pe+20)[0]
so=pe+24+optsize
secs=[]
for i in range(nsec):
    o=so+40*i
    name=d[o:o+8].rstrip(b'\0').decode()
    vs,va,rs,ro=struct.unpack_from('<IIII',d,o+8)
    secs.append((name,va,vs,ro,rs))
text=[s for s in secs if s[0]=='.text'][0]
def off2rva(off):
    for name,va,vs,ro,rs in secs:
        if ro<=off<ro+rs: return va+(off-ro)
    return None
def rva2off(rva):
    for name,va,vs,ro,rs in secs:
        if va<=rva<va+max(vs,rs): return ro+(rva-va)
    return None
def cstr(rva):
    o=rva2off(rva)
    if o is None: return None
    e=d.find(b'\0',o)
    return d[o:e].decode('utf-8','replace')
PARSE=0x1800d48e0
tb, tva,_,tro,_=text
code=d[tro:tro+struct.unpack_from('<I',d,tro+16)[0]]
base=0x180000000
hits=[]
for i in range(len(code)-5):
    if code[i]==0xe8:
        rel=struct.unpack_from('<i',code,i+1)[0]
        tgt=base+tva+i+5+rel
        if tgt==PARSE:
            # search back for lea rdx,[rip+d] = 48 8d 15
            for j in range(max(0,i-24),i):
                if code[j]==0x48 and code[j+1]==0x8d and code[j+2]==0x15:
                    disp=struct.unpack_from('<i',code,j+3)[0]
                    rva=base+tva+j+7+disp-base
                    s=cstr(rva)
                    if s: hits.append((base+tva+j,s))
                    break
print(len(hits),'ini keys')
for va,s in hits: print(' 0x%x  %s'%(va-base,s))
