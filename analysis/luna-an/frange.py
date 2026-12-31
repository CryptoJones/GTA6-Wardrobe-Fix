#!/usr/bin/env python3
"""Disassemble a window inside a .pdata function, using the function's own
entry point as the sweep origin so instruction boundaries are correct.
usage: frange.py <func_start_va> <from_va> <to_va>"""
import struct
import sys

from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM

data = open("/tmp/divine/DiVIne.asi", "rb").read()
e = struct.unpack_from("<I", data, 0x3C)[0]
coff = e + 4
nsec = struct.unpack_from("<H", data, coff + 2)[0]
optsz = struct.unpack_from("<H", data, coff + 16)[0]
opt = coff + 20
IB = struct.unpack_from("<Q", data, opt + 24)[0]
so = opt + optsz
SEC = []
for i in range(nsec):
    o = so + i * 40
    nm = data[o:o + 8].rstrip(b"\x00").decode()
    vsize, vaddr, rawsz, rawptr = struct.unpack_from("<IIII", data, o + 8)
    SEC.append((nm, vaddr, vsize, rawptr, rawsz))
TXT = [s for s in SEC if s[0] == ".text"][0]
TVA = IB + TXT[1]
BODY = data[TXT[3]:TXT[3] + TXT[4]]
PDATA = [s for s in SEC if s[0] == ".pdata"][0]
FUNCS = []
for i in range(0, PDATA[4] - 11, 12):
    b, en, _ = struct.unpack_from("<III", data, PDATA[3] + i)
    FUNCS.append((IB + b, IB + en))
FUNCS.sort()


def cstr(va, n=96):
    for nm, vaddr, vsize, rawptr, rawsz in SEC:
        rva = va - IB
        if vaddr <= rva < vaddr + vsize:
            off = rawptr + (rva - vaddr)
            b = data[off:off + n]
            z = b.find(b"\x00")
            if z >= 0:
                b = b[:z]
            if b and all(32 <= c < 127 for c in b):
                return b.decode()
    return None


fs = int(sys.argv[1], 16)
lo = int(sys.argv[2], 16)
hi = int(sys.argv[3], 16)
fe = None
for a, b in FUNCS:
    if a == fs:
        fe = b
if fe is None:
    print("no pdata for %X" % fs)
    sys.exit(1)
md = Cs(CS_ARCH_X86, CS_MODE_64)
md.detail = True
for ins in md.disasm(BODY[fs - TVA:fe - TVA], fs):
    if ins.address < lo:
        continue
    if ins.address >= hi:
        break
    note = ""
    for op in ins.operands:
        if op.type == X86_OP_MEM and ins.reg_name(op.mem.base) == "rip":
            t = ins.address + ins.size + op.mem.disp
            s = cstr(t)
            if s:
                note = "   ; %r" % s
    print("  %X: %-38s%s" % (ins.address, ins.mnemonic + " " + ins.op_str, note))