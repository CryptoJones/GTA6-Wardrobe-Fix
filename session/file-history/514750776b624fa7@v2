import sys, os, glob, zlib, struct, math, collections

base = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
out = []
def p(*a):
    out.append(" ".join(str(x) for x in a))

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b); n = len(b)
    return -sum(v / n * math.log2(v / n) for v in c.values())

sarcs = sorted(glob.glob(base + "/*/saves/*/*/SARC*/v*/0"))
p("=== SARC payloads ===")
p("count", len(sarcs))
for f in sarcs:
    p("%9d  %s" % (os.path.getsize(f), f.replace(base, "")))

newest = sarcs[-1]
d = open(newest, "rb").read()
p("newest:", newest)
p("size", len(d))
p("head 256:", d[:256].hex())
p("tail 64:", d[-64:].hex())
p("entropy first 4096", round(ent(d[:4096]), 3))

p("--- zlib attempts (full) ---")
hits = 0
for wb in (-15, 15, 47, -9, -10, -11, -12, -13, -14):
    for off in range(0, 65):
        try:
            r = zlib.decompressobj(wb)
            o = r.decompress(d[off:])
            if len(o) > 1000:
                p("ZLIB OK wbits=%d off=%d -> %d bytes head=%r" % (wb, off, len(o), o[:64]))
                hits += 1
        except Exception:
            pass
p("zlib full hits:", hits)

p("--- zlib partial (4096 in) ---")
for wb in (-15, 15, 47):
    for off in (0, 2, 4, 6, 8, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64):
        try:
            r = zlib.decompressobj(wb)
            o = r.decompress(d[off:off + 4096])
            if o:
                p("partial wb=%d off=%d -> %d bytes head=%r" % (wb, off, len(o), o[:48]))
        except Exception:
            pass

p("--- gzip/bz2/lzma/zstd at offsets ---")
import bz2, lzma
for off in range(0, 33):
    try:
        o = bz2.decompress(d[off:]); p("BZ2 ok off=%d -> %d" % (off, len(o)))
    except Exception: pass
    try:
        o = lzma.decompress(d[off:]); p("LZMA ok off=%d -> %d" % (off, len(o)))
    except Exception: pass
try:
    import zstandard as zstd
    for off in range(0, 33):
        try:
            o = zstd.ZstdDecompressor().stream_reader(d[off:]).read()
            p("ZSTD ok off=%d -> %d" % (off, len(o)))
        except Exception: pass
except Exception as e:
    p("zstandard not available:", e)

blk = collections.Counter(d[i:i+16] for i in range(0, min(len(d), 65536) - 15, 16))
dups = [(k.hex(), v) for k, v in blk.items() if v > 1]
p("dup 16B blocks in first 64KB:", len(dups), dups[:5])

z = 0; best = 0; where = 0
for i, b in enumerate(d[:65536]):
    if b == 0:
        z += 1
        if z > best: best, where = z, i
    else:
        z = 0
p("longest zero run first 64KB:", best, "ending at", where)

idx = os.path.join(os.path.dirname(newest), "1")
p("--- index file ---")
p(idx, os.path.exists(idx))
if os.path.exists(idx):
    i = open(idx, "rb").read()
    p("index size", len(i))
    p("index hex:", i.hex())
    p("index ascii:", "".join(chr(c) if 32 <= c < 127 else "." for c in i))

p("--- ALL save payloads under data tree ---")
allp = sorted(glob.glob(base + "/*/saves/*/*/*/v*/0"))
p("count", len(allp))
for f in allp:
    try: s = os.path.getsize(f)
    except Exception: continue
    p("%9d  %s" % (s, f.replace(base, "")))

p("--- small/readable payloads: head bytes ---")
for f in allp:
    try:
        s = os.path.getsize(f)
    except Exception:
        continue
    if s > 200000: continue
    b = open(f, "rb").read()
    p("### %s size=%d entropy=%.3f" % (f.replace(base, ""), s, ent(b)))
    p("  head128:", b[:128].hex())
    p("  ascii:", "".join(chr(c) if 32 <= c < 127 else "." for c in b[:400]))

with open("/mnt/c/Users/akclark/probe5.out", "w") as fh:
    fh.write("\n".join(out) + "\n")
print("WROTE", len(out), "lines")