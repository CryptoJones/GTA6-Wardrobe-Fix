import struct,sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SEGS=[(0x1000,0x15E200,0x400),(0x160000,0x77C00,0x15E600),(0x1D8000,0x1B000,0x1D6200)]
def va2off(va):
    r=va-IB
    for v,s,rp in SEGS:
        if v<=r<v+s: return rp+(r-v)
    return None
def cstr(va):
    o=va2off(va)
    if o is None: return None
    e=data.find(b"\x00",o); s=data[o:e]
    if len(s)<3 or len(s)>220: return None
    if not all(32<=ord(c)<127 for c in s.decode("latin1")): return None
    return s.decode("latin1")
a=int(sys.argv[1],16); b=int(sys.argv[2],16)
from capstone import Cs,CS_ARCH_X86,CS_MODE_64
md=Cs(CS_ARCH_X86,CS_MODE_64); md.detail=True
off=va2off(a); code=data[off:off+(b-a)]
for i in md.disasm(code,a):
    if i.mnemonic=="lea" and len(i.operands)==2 and i.operands[0].type==1:
        o=i.operands[1]
        if o.type==2:
            t=o.mem.disp+i.address+i.size
            s=cstr(t)
            if s: print("%X  %s  ->  %r"%(i.address,i.op_str,s))
