import struct, bisect

PATH = "/tmp/divine/DiVIne.asi"
data = open(PATH, "rb").read()

e_lfanew = struct.unpack_from("<I", data, 0x3C)[0]
coff = e_lfanew + 4
nsec = struct.unpack_from("<H", data, coff+2)[0]
optsz = struct.unpack_from("<H", data, coff+16)[0]
opt = coff + 20
image_base = struct.unpack_from("<Q", data, opt+24)[0]
sec_off = opt + optsz
sections = []
for i in range(nsec):
    o = sec_off + i*40
    name = data[o:o+8].rstrip(b"\x00").decode()
    vsize, vaddr, rsize, rptr = struct.unpack_from("<IIII", data, o+8)
    sections.append((name, vaddr, vsize, rptr, rsize))

tx = [s for s in sections if s[0] == ".text"][0]
tva, trp, trs = tx[1], tx[3], tx[4]
tstart = image_base + tva
text = data[trp:trp+trs]

pd = [s for s in sections if s[0] == ".pdata"][0]
funcs = []
for i in range(0, pd[4]-11, 12):
    b, e, u = struct.unpack_from("<III", data, pd[3]+i)
    funcs.append((image_base+b, image_base+e))
funcs.sort()
starts = [f[0] for f in funcs]

def containing(va):
    i = bisect.bisect_right(starts, va) - 1
    if i >= 0 and funcs[i][0] <= va < funcs[i][1]:
        return funcs[i], i
    return None, None

def find_refs(target_va):
    """disp32 at file pos p; RIP = tstart+p+4; target = RIP+disp."""
    hits = []
    for p in range(2, len(text)-4):
        if text[p-2] != 0x8D:            # lea opcode
            continue
        if (text[p-1] & 0xC7) != 0x05:   # mod=00 rm=101 (rip-relative)
            continue
        disp = struct.unpack_from("<i", text, p)[0]
        if tstart + p + 4 + disp == target_va:
            hits.append(tstart + p - 2)
    return hits

TARGETS = [
    ("goingback-piece",  b"closet: %08X left the body incomplete, going back"),
    ("goingback-outfit", b"closet: an outfit left the body incomplete, going back"),
    ("gaveway",          b"closet: %s %08X by %s: %s, %zu -> %zu parts, %zu gave way"),
    ("basetops",         b"basetops"),
    ("pairfmt",          b"%s%08X:%08X"),
    ("kept-for-save",    b"closet: kept for the save"),
    ("lookntaken",       b"closet: the look wasn't taken for the save"),
    ("bodyuppers",       b"bodyuppers"),
]

for label, t in TARGETS:
    i = data.find(b"\x00"+t+b"\x00")
    start = i+1 if (i >= 0 and data[i:i+1] == b"\x00") else data.find(t)
    rva_off = start
    # map file offset -> va
    va = None
    for name, v, vs, rp, rs in sections:
        if rp <= rva_off < rp+rs:
            va = image_base + v + (rva_off - rp); break
    refs = find_refs(va) if va else []
    print(f"\n### {label:18s} 0x{va:X}  {len(refs)} ref(s)")
    seen = set()
    for r in refs:
        f, idx = containing(r)
        k = f[0] if f else r
        if k in seen: continue
        seen.add(k)
        if f:
            print(f"    ref 0x{r:X}  func 0x{f[0]:X}..0x{f[1]:X}  size {f[1]-f[0]}  (idx {idx}/{len(funcs)})")
        else:
            print(f"    ref 0x{r:X}  (no enclosing func)")