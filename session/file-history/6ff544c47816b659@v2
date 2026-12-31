import struct, sys

PATH = "/tmp/divine/DiVIne.asi"
data = open(PATH, "rb").read()

# --- parse PE sections ---
e_lfanew = struct.unpack_from("<I", data, 0x3C)[0]
assert data[e_lfanew:e_lfanew+4] == b"PE\x00\x00", "not PE"
machine, nsec = struct.unpack_from("<HH", data, e_lfanew+4)
optsize = struct.unpack_from("<H", data, e_lfanew+20)[0]
image_base = struct.unpack_from("<Q", data, e_lfanew+24+24)[0]
sec = e_lfanew + 24 + optsize
sections = []
for i in range(nsec):
    off = sec + i*40
    name = data[off:off+8].rstrip(b"\x00").decode()
    vsize, vaddr, rsize, roff = struct.unpack_from("<IIII", data, off+8)
    sections.append((name, vaddr, vsize, roff, rsize))
    print(f"section {name:8s} vaddr=0x{vaddr:08x} vsize=0x{vsize:08x} rawoff=0x{roff:08x} rawsize=0x{rsize:08x}")
print(f"image_base=0x{image_base:x}")

def rva_to_off(rva):
    for name, va, vs, ro, rs in sections:
        if va <= rva < va+max(vs, rs):
            return ro + (rva - va)
    return None

def off_to_rva(off):
    for name, va, vs, ro, rs in sections:
        if ro <= off < ro+rs:
            return va + (off - ro)
    return None

def find_str(s):
    out = []
    start = 0
    b = s.encode()
    while True:
        i = data.find(b, start)
        if i < 0: break
        # ensure it is NUL terminated and preceded by a NUL (a real string start)
        if i+len(b) < len(data) and data[i+len(b)] == 0 and (i == 0 or data[i-1] == 0):
            out.append(i)
        start = i+1
    return out

for target in sys.argv[1:]:
    offs = find_str(target)
    print(f"\n=== '{target}' : {len(offs)} occurrence(s) ===")
    for o in offs:
        rva = off_to_rva(o)
        if rva is None:
            print(f"  file off 0x{o:x} -> not in a section (overlay?)")
            continue
        print(f"  file off 0x{o:x}  rva 0x{rva:x}  va 0x{image_base+rva:x}")
        # scan .text for rip-relative references
        for name, va, vs, ro, rs in sections:
            if name != ".text":
                continue
            blob = data[ro:ro+rs]
            hits = []
            for i in range(0, len(blob)-4):
                d = struct.unpack_from("<i", blob, i)[0]
                if d + (va + i + 4) == rva:
                    hits.append(va + i)
            for h in hits:
                print(f"    ref from .text+0x{h-va:x} (rva 0x{h:x}, va 0x{image_base+h:x})")
        if not hits if False else True:
            pass