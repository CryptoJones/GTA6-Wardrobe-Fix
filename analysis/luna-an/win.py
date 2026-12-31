import sys, struct
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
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
    try: t=s.decode("latin1")
    except: return None
    if not t or not all(32<=ord(c)<127 for c in t): return None
    return t
fstart=int(sys.argv[1],16); a=int(sys.argv[2],16); b=int(sys.argv[3],16)
md=Cs(CS_ARCH_X86,CS_MODE_64); md.detail=True
off=va2off(fstart)
for i in md.disasm(data[off:off+(b-fstart)], fstart):
    if not (a<=i.address<b): continue
    note=""
    for op in i.operands:
        if op.type==2 and op.mem.base==0 and i.mnemonic in ("lea","mov","cmp","call","jmp"):
            pass
        if i.mnemonic=="lea" and len(i.operands)==2 and i.operands[1].type==2:
            t=i.operands[1].mem.disp+i.address+i.size
            s=cstr(t)
            if s: note="   ; %r"%s
    print("0x%X: %-8s %s%s"%(i.address,i.mnemonic,i.op_str,note))
