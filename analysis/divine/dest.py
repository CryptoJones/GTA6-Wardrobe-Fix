import struct
p='/tmp/divine/DiVIne.asi'
d=open(p,'rb').read()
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
def off2rva(off):
    for name,va,vs,ro,rs in secs:
        if ro<=off<ro+rs: return va+(off-ro)
def rva2off(rva):
    for name,va,vs,ro,rs in secs:
        if va<=rva<va+max(vs,rs): return ro+(rva-va)
def cstr(rva):
    o=rva2off(rva)
    if o is None: return None
    e=d.find(b'\0',o)
    s=d[o:e]
    try: return s.decode('utf-8')
    except: return None
base=0x180000000
PARSE=0x1800d48e0
text=[s for s in secs if s[0]=='.text'][0]
_,tva,_,tro,trs=text
code=d[tro:tro+trs]
res=[]
for i in range(len(code)-5):
    if code[i]==0xe8:
        rel=struct.unpack_from('<i',code,i+1)[0]
        if base+tva+i+5+rel!=PARSE: continue
        rcx_rva=dest=flag=None; dflt=None
        # scan forward from call for up to 40 bytes
        for j in range(i+5,min(len(code),i+40)):
            if code[j]==0x48 and code[j+1]==0x8d and code[j+2]==0x05:
                disp=struct.unpack_from('<i',code,j+3)[0]
                dflt=base+tva+j+7+disp-base
            elif code[j]==0xc6 and code[j+1]==0x05:
                disp=struct.unpack_from('<i',code,j+2)[0]
                flag=base+tva+j+6+disp-base
            elif code[j]==0x48 and code[j+1]==0x89 and code[j+2]==0x05:
                disp=struct.unpack_from('<i',code,j+3)[0]
                dest=base+tva+j+7+disp-base
        res.append((i,dest,flag,dflt))
# also key names
keys=[]
for i,dest,flag,dflt in res:
    nm=None
    for j in range(max(0,i-24),i):
        if code[j]==0x48 and code[j+1]==0x8d and code[j+2]==0x15:
            disp=struct.unpack_from('<i',code,j+3)[0]
            r=base+tva+j+7+disp-base
            nm=cstr(r); break
    keys.append((nm,dest,flag,dflt))
# find readers of a given global rva (rip-relative lea/mov referencing it)
def readers(rva,want_lea=True):
    out=[]
    for i in range(len(code)-8):
        if code[i]==0x48 and code[i+1]==0x8d and code[i+2] in (0x05,0x0d,0x15,0x1d,0x25,0x2d,0x35,0x3d):
            disp=struct.unpack_from('<i',code,i+3)[0]
            if base+tva+i+7+disp-base==rva: out.append(base+tva+i-base)
        elif code[i]==0x8b and code[i+1]==0x05:
            disp=struct.unpack_from('<i',code,i+2)[0]
            if base+tva+i+6+disp-base==rva: out.append(base+tva+i-base)
        elif code[i]==0x8a and code[i+1]==0x05:
            disp=struct.unpack_from('<i',code,i+2)[0]
            if base+tva+i+6+disp-base==rva: out.append(base+tva+i-base)
    return out
for nm,dest,flag,dflt in keys:
    if nm in ('keep_clothes','replace_last','fitness_keep','rest_save','shop_preview','controller'):
        print('%-16s dest=%s flag=%s dflt=%r' % (nm, hex(dest) if dest else '-', hex(flag) if flag else '-', cstr(dflt) if dflt else '-'))
        if dest:
            rd=readers(dest)
            print('   readers of dest: %d -> %s' % (len(rd), [hex(x) for x in rd[:12]]))
