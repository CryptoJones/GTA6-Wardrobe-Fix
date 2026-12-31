#!/usr/bin/env python3
# List every rip-relative reference inside a function range, resolving
# printable targets to strings.  usage: fstr.py <func_start_va> [count_ctx]
import struct, sys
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


def rdva(va, n=120):
    for nm, v, vs, rp, rs in S:
        if v <= va < v + vs:
            off = rp + (va - v)
            b = data[off:off + n]
            z = b.find(b"\x00")
            if z >= 0:
                b = b[:z]
            if len(b) >= 3 and all(32 <= c < 127 for c in b):
                return b.decode()
            return "<nonprint %02X%02X%02X>" % (b[0], b[1], b[2]) if b else "<empty>"
    return None


fstart = int(sys.argv[1], 16)
tx = [s for s in S if s[0] == ".text"][0]
TS = IB + tx[1]
text = data[tx[3]:tx[3] + tx[4]]
pd = [s for s in S if s[0] == ".pdata"][0]
F = []
for i in range(0, pd[4] - 11, 12):
    b, en, _ = struct.unpack_from("<III", data, pd[3] + i)
    F.append((IB + b, IB + en))
fend = None
for a, b in F:
    if a == fstart:
        fend = b
if fend is None:
    print("no pdata entry for %X" % fstart)
    sys.exit(1)
print("### function %X..%X  size %d" % (fstart, fend, fend - fstart))

md = Cs(CS_ARCH_X86, CS_MODE_64)
md.detail = True
idx = text.index if False else None
start_off = fstart - TS
for ins in md.disasm(text[start_off:fend - TS], fstart):
    for op in ins.operands:
        if op.type == 3 and ins.reg_name(op.mem.base) == "rip":
            t = ins.address + ins.size + op.mem.disp
            s = rdva(t, 90)
            if s is not None:
                print("  %X  %-24s -> %X  %r" % (ins.address, ins.op_str, t, s))