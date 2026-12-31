"""Targeted RE helpers for game_scarlett_master.exe.

usage:
  game.py dis <va> [count]        disassemble from VA, annotate RIP-relative targets
  game.py callers <va> [...]      find direct call rel32 sites to each VA
  game.py bytes <va> [count]      hex dump at VA
  game.py strings <keyword> [...] find ASCII strings in .rdata containing a keyword
  game.py xrefs <va> [...]         find RIP-relative lea sites resolving to each VA
  game.py func <va> [...]          print the .pdata function containing each VA
"""

import re
import struct
import sys

import pefile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM

PATH = r"C:\gta6-staging\Game\game_scarlett_master.exe"
pe = pefile.PE(PATH, fast_load=True)
IB = pe.OPTIONAL_HEADER.ImageBase
data = open(PATH, "rb").read()
TEXT = next(s for s in pe.sections if s.Name.rstrip(b"\x00") == b".text")
RX = next(s for s in pe.sections if s.Name.rstrip(b"\x00") == b".rdata")
TEXT_START, TEXT_END = TEXT.PointerToRawData, TEXT.PointerToRawData + TEXT.SizeOfRawData


def off(va):
    rva = va - IB
    for section in pe.sections:
        base = section.VirtualAddress
        if base <= rva < base + max(section.Misc_VirtualSize, section.SizeOfRawData):
            delta = rva - base
            if delta < section.SizeOfRawData:
                return section.PointerToRawData + delta
    return None


def cstr(va, size=100):
    pos = off(va)
    if pos is None:
        return None
    raw = data[pos:pos + size]
    end = raw.find(b"\x00")
    if end >= 0:
        raw = raw[:end]
    if raw and all(32 <= ch < 127 for ch in raw):
        return raw.decode()
    return None


def dis(va, count=60):
    pos = off(va)
    md = Cs(CS_ARCH_X86, CS_MODE_64)
    md.detail = True
    for ins in md.disasm(data[pos:pos + count * 8], va):
        line = "  0x%X: %-8s %s" % (ins.address, ins.mnemonic, ins.op_str)
        for op in ins.operands:
            if op.type == X86_OP_MEM and ins.reg_name(op.mem.base) == "rip":
                target = ins.address + ins.size + op.mem.disp
                text = cstr(target)
                line += "   ; -> 0x%X%s" % (target, "  %r" % text if text else "")
        print(line)


def callers(va):
    hits = []
    pos = TEXT_START
    while True:
        found = data.find(b"\xe8", pos, TEXT_END)
        if found < 0:
            break
        if found + 5 <= TEXT_END:
            site = IB + 0x1000 + (found - TEXT_START)
            rel = struct.unpack_from("<i", data, found + 1)[0]
            if site + 5 + rel == va:
                hits.append(site)
        pos = found + 1
    print("callers of 0x%X: %d" % (va, len(hits)))
    for hit in hits[:60]:
        print("  0x%X" % hit)


def dump(va, count=96):
    pos = off(va)
    chunk = data[pos:pos + count]
    for step in range(0, len(chunk), 16):
        part = chunk[step:step + 16]
        print("  0x%X  %-47s  %s" % (
            va + step, " ".join("%02X" % ch for ch in part),
            "".join(chr(ch) if 32 <= ch < 127 else "." for ch in part)))


def strings(keywords):
    blob = data[RX.PointerToRawData:RX.PointerToRawData + RX.SizeOfRawData]
    for match in re.finditer(rb"[\x20-\x7e]{6,}", blob):
        text = match.group().decode()
        if any(word.lower() in text.lower() for word in keywords):
            print("  0x%X  %s" % (IB + RX.VirtualAddress + match.start(), text[:180]))


def xrefs(vas):
    wanted = {va: [] for va in vas}
    pos = TEXT_START
    while True:
        found = data.find(b"\x48\x8d", pos, TEXT_END)
        if found < 0 or found + 7 > TEXT_END:
            break
        pos = found + 2
        if data[found + 2] & 0xC7 != 0x05:
            continue
        site = IB + 0x1000 + (found - TEXT_START)
        target = site + 7 + struct.unpack_from("<i", data, found + 3)[0]
        for va in wanted:
            if abs(target - va) <= 0x20:
                wanted[va].append((site, target))
    for va in wanted:
        print("### 0x%X  %d ref(s)" % (va, len(wanted[va])))
        for site, target in wanted[va][:30]:
            print("  0x%X  -> 0x%X  (delta %+d)" % (site, target, target - va))


def funcs(vas):
    pdata = next(s for s in pe.sections if s.Name.rstrip(b"\x00") == b".pdata")
    entries = []
    for pos in range(pdata.PointerToRawData, pdata.PointerToRawData + pdata.SizeOfRawData - 11, 12):
        begin, end, _ = struct.unpack_from("<III", data, pos)
        if begin == 0 and end == 0:
            break
        entries.append((IB + begin, IB + end))
    starts = [entry[0] for entry in entries]
    for va in vas:
        index = __import__("bisect").bisect_right(starts, va) - 1
        if index >= 0 and index < len(entries) and entries[index][0] <= va < entries[index][1]:
            print("  0x%X in 0x%X..0x%X (%d bytes)" % (va, *entries[index], entries[index][1] - entries[index][0]))
        else:
            print("  0x%X no .pdata entry" % va)


def main():
    mode = sys.argv[1]
    args = sys.argv[2:]
    if mode == "dis":
        dis(int(args[0], 16), int(args[1]) if len(args) > 1 else 60)
    elif mode == "callers":
        for arg in args:
            callers(int(arg, 16))
    elif mode == "bytes":
        dump(int(args[0], 16), int(args[1]) if len(args) > 1 else 96)
    elif mode == "strings":
        strings(args)
    elif mode == "xrefs":
        xrefs([int(arg, 16) for arg in args])
    elif mode == "func":
        funcs([int(arg, 16) for arg in args])
    else:
        raise SystemExit(__doc__)


main()
