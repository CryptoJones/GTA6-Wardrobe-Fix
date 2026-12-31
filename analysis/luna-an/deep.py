import struct,sys
from capstone import *
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
SECS=[(".text",0x1000,0x15E200,0x400),(".rdata",0x160000,0x77C00,0x15E600),
      (".data",0x1D8000,0x1B000,0x1D6200),(".pdata",0x20E000,0xE200,0x1F1200),
      (".fptable",0x21D000,0x200,0x1FF400),(".rsrc",0x21E000,0x237E00,0x1FF600),
      (".reloc",0x456000,0x4A00,0x437400)]
tg=[int(a,16) for a in sys.argv[1:]]

# 1) qword scan at ANY byte alignment
for nm,v,s,rp in SECS:
    for off in range(rp,rp+s-7):
        q=struct.unpack_from("<Q",data,off)[0]
        if q in tg:
            print("QWORD-PTR %s 0x%X -> %X"%(nm,IB+v+(off-rp),q))
# 2) 32-bit RVA scan at any alignment
for nm,v,s,rp in SECS:
    if nm==".text": continue
    for off in range(rp,rp+s-3):
        r=struct.unpack_from("<I",data,off)[0]
        for t in tg:
            if IB+r==t:
                print("RVA32 %s 0x%X -> %X"%(nm,IB+v+(off-rp),t))
# 3) rip-relative targets, exact + near-miss
md=Cs(CS_ARCH_X86,CS_MODE_64); md.detail=True
TS=IB+0x1000
to=0x400; text=data[to:to+0x15E200]
hits={t:[] for t in tg}
near={t:[] for t in tg}
for ins in md.disasm(text,TS):
    for op in ins.operands:
        if op.type==3 and ins.reg_name(op.mem.base)=="rip":
            t=ins.address+ins.size+op.mem.disp
            if t in hits: hits[t].append((ins.address,ins.mnemonic,ins.op_str))
            for tt in tg:
                d=t-tt
                if -0x40<=d<=0x40 and tt in hits:
                    near[tt].append((ins.address,ins.mnemonic,ins.op_str,t,d))
for t in tg:
    print("### %X  exact=%d near=%d"%(t,len(hits[t]),len(near[t])))
    for a,m,o in hits[t][:12]: print("    EXACT 0x%X  %s %s"%(a,m,o))
    for a,m,o,tt,d in near[t][:12]: print("    NEAR   0x%X  %s %s  (target %X, delta %+d)"%(a,m,o,tt,d))
