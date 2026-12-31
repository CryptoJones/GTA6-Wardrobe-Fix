import struct,sys,bisect
from capstone import *
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(".text",0x1000,0x15E200,0x400),(".rdata",0x160000,0x77C00,0x15E600),
      (".data",0x1D8000,0x1B000,0x1D6200),(".pdata",0x20E000,0xE200,0x1F1200),
      (".fptable",0x21D000,0x200,0x1FF400),(".rsrc",0x21E000,0x237E00,0x1FF600),
      (".reloc",0x456000,0x4A00,0x437400)]
SEC={nm:(v,s,rp) for nm,v,s,rp in SECS}
def va2off(va):
    r=va-IB
    for nm,v,s,rp in SECS:
        if v<=r<v+s: return rp+(r-v)
tv,tp,_=SEC[".text"]; pv,ps,prp=SEC[".pdata"]
funcs=[]
o=prp
while o<prp+ps-11:
    b,e,u=struct.unpack_from("<III",data,o)
    if b==0 and e==0: break
    funcs.append((IB+tv+b, IB+tv+e))
    o+=12
funcs.sort()
starts=[f[0] for f in funcs]
print("functions: %d  span 0x%X..0x%X"%(len(funcs),funcs[0][0],funcs[-1][1]),file=sys.stderr)
md=Cs(CS_ARCH_X86,CS_MODE_64); md.detail=True
tg={int(a,16):[] for a in sys.argv[1:]}
nins=0; nbad=0
for (a,b) in funcs:
    off=va2off(a); code=data[off:va2off(b)]
    for ins in md.disasm(code,a):
        nins+=1
        for op in ins.operands:
            if op.type==3 and ins.reg_name(op.mem.base)=="rip":
                t=ins.address+ins.size+op.mem.disp
                if t in tg: tg[t].append((ins.address,ins.mnemonic,ins.op_str))
        if ins.mnemonic.startswith("ud"): nbad+=1
print("instructions decoded: %d"%nins,file=sys.stderr)
for t in sorted(tg):
    print("### %X  %d ref(s)"%(t,len(tg[t])))
    for a,m,os_ in tg[t][:20]: print("    0x%X  %s %s"%(a,m,os_))
