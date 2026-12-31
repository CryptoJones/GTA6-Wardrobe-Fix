import pathlib, zlib, bz2, lzma, sys, glob, os

SAVE = None
for base in glob.glob("/mnt/c/Users/akclark/AppData/**/app.skuza.vodka", recursive=True):
    if os.path.isdir(os.path.join(base, "data")):
        SAVE = base
        break
print("save root:", SAVE)

roots = []
for dirpath, dirnames, filenames in os.walk(SAVE):
    for d in dirnames:
        if "SARC00" in d or d.startswith("Player~"):
            roots.append(os.path.join(dirpath, d))
roots.sort()
print("containers:", len(roots))

def payload_of(cont):
    vs = sorted(glob.glob(os.path.join(cont, "v*")),
                key=lambda p: int(os.path.basename(p)[1:]))
    if not vs:
        return None, None
    v = vs[-1]
    idx = os.path.join(v, "1")
    raw = open(idx, "rb").read()
    import struct
    start = struct.unpack_from("<I", raw, 0x14)[0]
    stored = struct.unpack_from("<I", raw, 0x18)[0]
    logical = struct.unpack_from("<I", raw, 0x1C)[0]
    blob = open(os.path.join(v, "0"), "rb").read()[start:]
    return (os.path.basename(cont), os.path.basename(v), start, stored, logical, blob), raw

def try_decompress(data, off):
    out = []
    for name, fn in (
        ("zlib", lambda b: zlib.decompress(b)),
        ("raw-deflate", lambda b: zlib.decompress(b, -15)),
        ("gzip", lambda b: zlib.decompress(b, 47)),
        ("bz2", bz2.decompress),
        ("lzma", lzma.decompress),
    ):
        try:
            r = fn(data[off:])
            out.append((name, len(r)))
        except Exception:
            pass
    return out

for cont in roots:
    info, raw = payload_of(cont)
    if info is None:
        continue
    name, ver, start, stored, logical, blob = info
    print(f"\n--- {name} {ver} start=0x{start:x} stored={stored} logical={logical} blob={len(blob)}")
    hits = []
    # scan the first 4 KiB for any offset that yields a whole-stream decode
    for off in range(0, min(4096, len(blob))):
        r = try_decompress(blob, off)
        if r:
            hits.append((off, r))
    print("   decodable offsets in first 4KiB:", hits[:20] or "NONE")
    # what does the raw-deflate stream say if we force it?
    try:
        d = zlib.decompressobj(-15)
        r = d.decompress(blob[:65536])
        print(f"   raw-deflate partial: {len(r)} bytes, unconsumed={len(blob)-65536+d.unconsumed_tail.__len__()}")
        print("   first 48 decoded:", r[:48].hex(" "))
    except Exception as e:
        print("   raw-deflate partial FAIL:", type(e).__name__, e)
    # byte-identical prefix check against the other SARC
print("\nEND")