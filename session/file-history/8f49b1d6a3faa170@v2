import glob, os, sys, struct

base = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
# find the saves root
cands = glob.glob(base + "/*/saves/*") + glob.glob(base + "/saves/*")
roots = []
for c in cands:
    if os.path.isdir(c):
        roots.append(c)
print("save roots:", roots)

cont = {}
for f in glob.glob(base + "/*/saves/*/*/*/v*/0") + glob.glob(base + "/saves/*/*/*/v*/0"):
    parts = f.split("/")
    try:
        ver = int(parts[-2][1:])
    except ValueError:
        continue
    cname = parts[-3]
    cont.setdefault(cname, []).append((ver, f))
for k in cont:
    cont[k].sort()

print("\n=== CONTAINERS ===")
for k in sorted(cont):
    print(" ", k, [(v, os.path.getsize(p)) for v, p in cont[k]])

def rd(p):
    with open(p, "rb") as fh:
        return fh.read()

def hdr(b, label):
    print(f"\n--- {label} ({len(b)} bytes) ---")
    for off in range(0, 0x30, 4):
        print(f"  +0x{off:03X} = {struct.unpack_from('<I', b, off)[0]}")
    # names
    u = b[0x28:0x128]
    s = u.decode("utf-16-le", "replace").split("\x00")[0]
    a = b[0x128:0x170].split(b"\x00")[0].decode("latin1", "replace")
    print(f"  display(utf16@0x28) = {s!r}")
    print(f"  internal(ascii@0x128) = {a!r}")
    print(f"  +0x168 u32 = {struct.unpack_from('<I', b, 0x168)[0]}  filesize={len(b)}")
    print(f"  stored(+0x18)={struct.unpack_from('<I',b,0x18)[0]} logical(+0x1C)={struct.unpack_from('<I',b,0x1C)[0]}")

PLAYER = "Player"
if PLAYER in cont:
    vs = cont[PLAYER]
    bufs = {v: rd(p) for v, p in vs}
    for v, p in vs:
        hdr(bufs[v], f"Player v{v}  ({p})")

    lo, hi = vs[0][0], vs[-1][0]
    A, B = bufs[lo], bufs[hi]
    print(f"\n=== DIFF Player v{lo} -> v{hi} ===")
    print(f"len {len(A)} -> {len(B)}")
    n = min(len(A), len(B))
    # common prefix / suffix
    p = 0
    while p < n and A[p] == B[p]:
        p += 1
    s = 0
    while s < n - p and A[len(A)-1-s] == B[len(B)-1-s]:
        s += 1
    print(f"common prefix = {p} bytes (0x{p:X}), common suffix = {s} bytes")
    print(f"differing region: [{p}, {len(A)-s}) in A, [{p}, {len(B)-s}) in B")
    da, db = A[p:len(A)-s], B[p:len(B)-s]
    print(f"A region {len(da)} bytes, B region {len(db)} bytes")
    print("\n-- A region hex --")
    for i in range(0, len(da), 16):
        ch = da[i:i+16]
        print(f"  {p+i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32 <= x < 127 else "." for x in ch))
    print("\n-- B region hex --")
    for i in range(0, len(db), 16):
        ch = db[i:i+16]
        print(f"  {p+i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32 <= x < 127 else "." for x in ch))

    # full dump of the newest Player from 0x170
    print(f"\n=== Player v{hi} full dump 0x170..end ===")
    for i in range(0x170, len(B), 16):
        ch = B[i:i+16]
        print(f"  {i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32 <= x < 127 else "." for x in ch))

    # interpret the record table: walk u32 ids and following payloads
    print(f"\n=== Player v{hi} record walk from 0x170 ===")
    i = 0x170
    end = len(B)
    while i + 4 <= end:
        rid = struct.unpack_from("<I", B, i)[0]
        if rid == 0 or rid > 0x100000:
            i += 4
            continue
        # assume: u32 id, u32 len, payload
        if i + 8 > end:
            break
        ln = struct.unpack_from("<I", B, i+4)[0]
        if ln > 4096 or i + 8 + ln > end:
            i += 4
            continue
        pay = B[i+8:i+8+ln]
        vals = []
        for j in range(0, ln - 3, 4):
            u = struct.unpack_from("<I", pay, j)[0]
            f = struct.unpack_from("<f", pay, j)[0]
            vals.append(f"{u}/{'%.4g'%f if f==f and abs(f)<1e12 else '?'}")
        print(f"  @0x{i:04X} id={rid} len={ln}  " + " ".join(f"{x:02x}" for x in pay))
        print(f"          as u32/f32: " + "  ".join(vals))
        i += 8 + ln
        if i % 16:
            i += 16 - (i % 16)

# SettingsProfileSettings header + compression check
for k in sorted(cont):
    if "Settings" in k:
        v, pth = cont[k][-1]
        b = rd(pth)
        hdr(b, f"{k} v{v}")
        # entropy of payload
        import math, collections
        pay = b[0x170:]
        c = collections.Counter(pay)
        H = -sum((n/len(pay))*math.log2(n/len(pay)) for n in c.values()) if pay else 0
        print(f"  payload entropy = {H:.3f} over {len(pay)} bytes")
        print(f"  zero-run fraction = {pay.count(0)/len(pay):.3f}")
        # try zlib at several offsets
        import zlib
        for off in (0x170, 0x16C, 0x168, 0x100, 0x00, 0x18):
            for wb in (-15, 15, 47):
                try:
                    d = zlib.decompress(b[off:], wb)
                    print(f"  ZLIB OK off=0x{off:X} wbits={wb} -> {len(d)} bytes")
                except Exception:
                    pass
        # ascii strings
        import re
        strs = re.findall(rb"[ -~]{5,}", b)
        print(f"  ascii strings ({len(strs)}):")
        for s2 in strs[:60]:
            print("   ", s2.decode())

print("\n=== END ===")