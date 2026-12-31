import struct, sys, subprocess

PATH = "/tmp/divine/DiVIne.asi"
data = open(PATH, "rb").read()

# --- PE parse ---
e_lfanew = struct.unpack_from("<I", data, 0x3C)[0]
assert data[e_lfanew:e_lfanew+4] == b"PE\x00\x00", "not PE"
coff = e_lfanew + 4
nsec = struct.unpack_from("<H", data, coff+2)[0]
optsz = struct.unpack_from("<H", data, coff+16)[0]
opt = coff + 20
magic = struct.unpack_from("<H", data, opt)[0]
image_base = struct.unpack_from("<Q", data, opt+24)[0] if magic == 0x20b else struct.unpack_from("<I", data, opt+28)[0]
print(f"PE32+={magic==0x20b} image_base=0x{image_base:X} sections={nsec} optsize={optsz}")

sec_off = opt + optsz
sections = []
for i in range(nsec):
    o = sec_off + i*40
    name = data[o:o+8].rstrip(b"\x00").decode()
    vsize, vaddr, rsize, rptr = struct.unpack_from("<IIII", data, o+8)
    sections.append((name, vaddr, vsize, rptr, rsize))
    print(f"  {name:10s} vaddr=0x{vaddr:08X} vsize=0x{vsize:08X} raw=0x{rptr:08X} rawsize=0x{rsize:08X}")

def off2va(off):
    for name, va, vs, rp, rs in sections:
        if rp <= off < rp+rs:
            return image_base + va + (off - rp), name
    return None, None

def va2off(va):
    rva = va - image_base
    for name, v, vs, rp, rs in sections:
        if v <= rva < v+vs:
            return rp + (rva - v)
    return None

# --- find strings by content, report VA ---
TARGETS = {
    b"closet: %08X left the body incomplete, going back": None,
    b"closet: an outfit left the body incomplete, going back": None,
    b"closet: %s %08X by %s: %s, %zu -> %zu parts, %zu gave way": None,
    b"basetops": None,
    b"%s%08X:%08X": None,
}
for t in TARGETS:
    i = data.find(b"\x00"+t+b"\x00")
    if i < 0: i = data.find(t)
    va, sec = off2va(i+1 if data[i:i+1]==b"\x00" else i)
    TARGETS[t] = (va, sec)
    print(f"  str {t[:44]!r:48s} -> VA 0x{va:X} ({sec})")

# --- .pdata function table ---
pd = [s for s in sections if s[0] == ".pdata"][0]
pd_off, pd_size = pd[3], pd[4]
funcs = []
for i in range(0, pd_size - 11, 12):
    b, e, u = struct.unpack_from("<III", data, pd_off+i)
    funcs.append((image_base+b, image_base+e))
funcs.sort()
print(f".pdata: {len(funcs)} functions")

import bisect
starts = [f[0] for f in funcs]
def containing(va):
    i = bisect.bisect_right(starts, va) - 1
    if i >= 0 and funcs[i][0] <= va < funcs[i][1]:
        return funcs[i], i
    return None, None

# --- scan .text for RIP-relative LEA / mov to target VA ---
tx = [s for s in sections if s[0] == ".text"][0]
tname, tva, tvs, trp, trs = tx
tstart, tend = image_base+tva, image_base+tva+trs
text = data[trp:trp+trs]

def find_refs(target_va):
    hits = []
    # REX.W 8D 0D/05/15/1D/25/2D/35/3D  = lea reg,[rip+x]
    for i in range(len(text)-7):
        b = text[i]
        if b in (0x8D, 0x8B, 0x3B) and (text[i+1] & 0xC7) == 0x05:
            disp = struct.unpack_from("<i", text, i+2)[0]
            insn_len = 3 + (1 if (b & 0xE0) == 0x40 else 0)  # rough; REX handled below
            # handle possible REX prefix before opcode
            if i > 0 and 0x40 <= text[i-1] <= 0x4F:
                pass
            calc = tstart + i + 4 + disp
            if calc == target_va:
                hits.append(tstart + i)
    return hits

for t, (va, sec) in TARGETS.items():
    refs = find_refs(va)
    print(f"\n### {t[:50]!r}  VA 0x{va:X}: {len(refs)} ref(s)")
    seen = set()
    for r in refs:
        f, idx = containing(r)
        key = f[0] if f else r
        if key in seen: continue
        seen.add(key)
        if f:
            print(f"    ref at 0x{r:X}  in func 0x{f[0]:X}..0x{f[1]:X} (size {f[1]-f[0]}) idx={idx}")
        else:
            print(f"    ref at 0x{r:X}  (no enclosing func)")