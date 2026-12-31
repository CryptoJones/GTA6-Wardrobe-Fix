#!/usr/bin/env python3
"""Function inspector: disassembles a .pdata function and reports every
rip-relative operand (resolved to a string when printable) plus every call."""
import struct
import sys

from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM

PATH = "/tmp/divine/DiVIne.asi"
data = open(PATH, "rb").read()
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
    return None


def bounds(fstart):
    for a, b in FUNCS:
        if a == fstart:
            return a, b
    return None


def main():
    fstart = int(sys.argv[1], 16)
    bd = bounds(fstart)
    if not bd:
        print("no .pdata entry for %X" % fstart)
        return
    a, b = bd
    md = Cs(CS_ARCH_X86, CS_MODE_64)
    md.detail = True
    nrip = ncall = 0
    for ins in md.disasm(BODY[a - TVA:b - TVA], a):
        for op in ins.operands:
            if op.type == X86_OP_MEM and ins.reg_name(op.mem.base) == "rip":
                t = ins.address + ins.size + op.mem.disp
                nrip += 1
                s = cstr(t)
                print("  %X  %-30s -> %X%s" % (
                    ins.address, ins.op_str, t,
                    "   %r" % s if s else ""))
        if ins.mnemonic == "call" and ins.operands and ins.operands[0].type != X86_OP_MEM:
            try:
                tgt = ins.operands[0].imm
            except Exception:
                tgt = None
            if tgt:
                ncall += 1
                print("  %X  call %X" % (ins.address, tgt))
    print("### %X..%X size %d   %d rip refs, %d calls" % (a, b, b - a, nrip, ncall))


main()