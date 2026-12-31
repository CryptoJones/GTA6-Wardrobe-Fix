#!/usr/bin/env python3
# Generalized rip-relative xref finder: disassembles all of .text with capstone
# and reports every instruction whose operand resolves to any of the target VAs.
# usage: xall.py <VA>...      (hex)
import struct, bisect, sys
from capstone import Cs, CS_ARCH_X86, CS_MODE_64

data = open("/tmp/divine/DiVIne.asi", "rb").read()
e = struct.unpack_from("<I", data, 0x3C)[0]
coff = e + 4
nsec = struct.unpack_from("<H", data, coff + 2)[0]
optsz = struct.unpack_from("<H", data, coff + 16)[0]
opt = coff + 20
IB = struct.unpack_from("<Q", data, opt + 24)[0]
so = opt + optsz
S = []
for i in range(nsec):
    o = so + i * 40
    nm = data[o:o + 8].rstrip(b"\x00").decode()
    vs, va, rs, rp = struct.unpack_from("<IIII", data, o + 8)
    S.append((nm, va, vs, rp, rs))
tx = [s for s in S if s[0] == ".text"][0]
TS = IB + tx[1]
text = data[tx[3]:tx[3] + tx[4]]
pd = [s for s in S if s[0] == ".pdata"][0]
F = []
for i in range(0, pd[4] - 11, 12):
    b, en, _ = struct.unpack_from("<III", data, pd[3] + i)
    F.append((IB + b, IB + en))
F.sort(); st = [f[0] for f in F]
def cont(va):
    i = bisect.bisect_right(st, va) - 1
    if i >= 0 and F[i][0] <= va < F[i][1]:
        return F[i]
    return None

targets = {}
for a in sys.argv[1:]:
    targets[int(a, 16)] = []

md = Cs(CS_ARCH_X86, CS_MODE_64)
md.detail = True
hits = 0
for ins in md.disasm(text, TS):
    for op in ins.operands:
        if op.type == 3:  # X86_OP_MEM
            if ins.reg_name(op.mem.base) == "rip":
                t = ins.address + ins.size + op.mem.disp
                if t in targets:
                    targets[t].append((ins.address, ins.mnemonic, ins.op_str))
                    hits += 1

for t in sorted(targets):
    r = targets[t]
    print("### %X  %d ref(s)" % (t, len(r)))
    for (a, m, o) in r:
        f = cont(a)
        print("    %X  %-22s %s     [%s]" % (
            a, m + " " + o,
            "%X..%X" % (f[0], f[1]) if f else "?",
            "%X..%X size %d" % (f[0], f[1], f[1] - f[0]) if f else "?"))