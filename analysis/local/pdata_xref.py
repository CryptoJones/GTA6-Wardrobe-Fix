"""RIP-relative xref sweep over every .pdata function (avoids linear-sweep desync)."""

import struct
import sys
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM

PATH = r"C:\tmp\divine\DiVIne.asi"
IB = 0x180000000
SECS = [
    (".text", 0x1000, 0x15E200, 0x400),
    (".rdata", 0x160000, 0x77C00, 0x15E600),
    (".data", 0x1D8000, 0x1B000, 0x1D6200),
    (".pdata", 0x20E000, 0xE200, 0x1F1200),
    (".fptable", 0x21D000, 0x200, 0x1FF400),
    (".rsrc", 0x21E000, 0x237E00, 0x1FF600),
    (".reloc", 0x456000, 0x4A00, 0x437400),
]
TEXT_RVA, TEXT_SIZE, TEXT_RAW = 0x1000, 0x15E200, 0x400
PDATA_SIZE, PDATA_RAW = 0xE200, 0x1F1200


def va2off(va):
    rva = va - IB
    for _, vaddr, vsize, raw in SECS:
        if vaddr <= rva < vaddr + vsize:
            return raw + (rva - vaddr)
    return None


def cstr(va, size=120):
    off = va2off(va)
    if off is None:
        return None
    raw = data[off:off + size]
    end = raw.find(b"\x00")
    if end >= 0:
        raw = raw[:end]
    if raw and all(32 <= ch < 127 for ch in raw):
        return raw.decode()
    return None


def functions():
    out = []
    for off in range(PDATA_RAW, PDATA_RAW + PDATA_SIZE - 11, 12):
        begin, end, _ = struct.unpack_from("<III", data, off)
        if begin == 0 and end == 0:
            break
        out.append((IB + begin, IB + end))
    return out


data = open(PATH, "rb").read()
targets = {int(arg, 16): [] for arg in sys.argv[1:]}
near = {va: [] for va in targets}
md = Cs(CS_ARCH_X86, CS_MODE_64)
md.detail = True
funcs = functions()

for start, end in funcs:
    off = va2off(start)
    if off is None or end <= start:
        continue
    code = data[off:off + min(end - start, TEXT_RAW + TEXT_SIZE - off)]
    for ins in md.disasm(code, start):
        for op in ins.operands:
            if op.type != X86_OP_MEM or ins.reg_name(op.mem.base) != "rip":
                continue
            target = ins.address + ins.size + op.mem.disp
            if target in targets:
                targets[target].append((ins.address, ins.mnemonic, ins.op_str, start))
            for va in near:
                delta = target - va
                if -0x40 <= delta <= 0x40:
                    near[va].append((ins.address, ins.mnemonic, ins.op_str, start, target, delta))

print("functions:", len(funcs))
for va in sorted(targets):
    print("### %X exact=%d near=%d  %r" % (va, len(targets[va]), len(near[va]), cstr(va)))
    for address, mnemonic, ops, func in targets[va][:15]:
        print("    EXACT 0x%X  %s %s  (func 0x%X)" % (address, mnemonic, ops, func))
    for address, mnemonic, ops, func, target, delta in near[va][:15]:
        print("    NEAR  0x%X  %s %s  (func 0x%X) -> %X delta %+d" % (address, mnemonic, ops, func, target, delta))
