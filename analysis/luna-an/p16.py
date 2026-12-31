import glob, os, struct, re, math, collections, zlib

base = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/saves/0009000000000001/00000000-0000-0000-0000-00007952987a"

cont = {}
for f in glob.glob(base + "/*/v*/0"):
    parts = f.split("/")
    try:
        ver = int(parts[-2][1:])
    except ValueError:
        continue
    cont.setdefault(parts[-3], []).append((ver, f))
for k in cont:
    cont[k].sort()

print("=== CONTAINERS ===")
for k in sorted(cont):
    print(" ", k, [(v, os.path.getsize(p)) for v, p in cont[k]])

def rd(p):
    with open(p, "rb") as fh:
        return fh.read()

def hdr(b, label):
    print(f"\n--- {label} ({len(b)} bytes) ---")
    print(f"  stored(+0x18)={struct.unpack_from('<I',b,0x18)[0]} logical(+0x1C)={struct.unpack_from('<I',b,0x1C)[0]} filesize={len(b)}")
    print(f"  internal(ascii@0x128) = {b[0x128:0x170].split(bytes(1))[0].decode('latin1','replace')!r}")

PLAYER_KEY = [k for k in cont if k.startswith("Player")]
for k in PLAYER_KEY:
    vs = cont[k]
    bufs = {v: rd(p) for v, p in vs}
    for v, p in vs:
        hdr(bufs[v], f"{k} v{v}")

    lo, hi = vs[0][0], vs[-1][0]
    A, B = bufs[lo], bufs[hi]
    print(f"\n=== DIFF {k} v{lo} -> v{hi} ===")
    n = min(len(A), len(B))
    p = 0
    while p < n and A[p] == B[p]:
        p += 1
    s = 0
    while s < n - p and A[len(A)-1-s] == B[len(B)-1-s]:
        s += 1
    print(f"common prefix={p} (0x{p:X})  common suffix={s}  lenA={len(A)} lenB={len(B)}")
    da, db = A[p:len(A)-s], B[p:len(B)-s]
    print(f"A region {len(da)} bytes @[{p},{len(A)-s})   B region {len(db)} bytes")
    print("\n-- A region hex --")
    for i in range(0, len(da), 16):
        ch = da[i:i+16]
        print(f"  {p+i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32<=x<127 else "." for x in ch))
    print("\n-- B region hex --")
    for i in range(0, len(db), 16):
        ch = db[i:i+16]
        print(f"  {p+i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32<=x<127 else "." for x in ch))

    print(f"\n=== {k} v{hi} FULL hex dump 0x170..end ===")
    for i in range(0x170, len(B), 16):
        ch = B[i:i+16]
        print(f"  {i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32<=x<127 else "." for x in ch))

    print(f"\n=== {k} v{hi} record walk from 0x170 (u32 id / u32 len / payload) ===")
    i = 0x170
    end = len(B)
    while i + 8 <= end:
        rid = struct.unpack_from("<I", B, i)[0]
        ln = struct.unpack_from("<I", B, i+4)[0]
        if 0 < rid <= 0x100000 and ln <= 8192 and i + 8 + ln <= end:
            pay = B[i+8:i+8+ln]
            vals = []
            for j in range(0, ln-3, 4):
                u = struct.unpack_from("<I", pay, j)[0]
                f = struct.unpack_from("<f", pay, j)[0]
                fv = ("%.6g" % f) if (f == f and abs(f) < 1e12 and f != 0) else "-"
                vals.append(f"[{j//4}] u={u} f={fv}")
            print(f"  @0x{i:04X} id={rid} len={ln}  hex: " + " ".join(f"{x:02x}" for x in pay))
            for v in vals:
                print("        " + v)
            i += 8 + ln
        else:
            # try raw scan for plausible records
            i += 4
            if i > 0x170 + 40:
                # fall back: report the raw region as anonymous records
                break
    print("\n=== fallback: anonymous 4-byte scan of 0x170..end ===")
    for i in range(0x170, min(end, 0x600), 4):
        u = struct.unpack_from("<I", B, i)[0]
        f = struct.unpack_from("<f", B, i)[0]
        if u != 0 and (u > 1000 or (f == f and 100 < abs(f) < 1e9)):
            print(f"  0x{i:04X}: u32={u} (0x{u:X})  f32={f:.6g}")

# Settings container: it is PLAINTEXT. dump it all.
for k in sorted(cont):
    if "Settings" in k:
        v, pth = cont[k][-1]
        b = rd(pth)
        print(f"\n=== {k} v{v} PLAINTEXT payload from 0x170 ===")
        txt = b[0x170:].decode("utf-8", "replace")
        print(txt)

print("\n=== END ===")