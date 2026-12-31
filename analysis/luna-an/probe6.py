import os, glob, zlib, math, collections, struct

base = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
out = []
def p(*a): out.append(" ".join(str(x) for x in a))
def flush():
    with open("/mnt/c/Users/akclark/probe6.out", "w") as fh:
        fh.write("\n".join(out) + "\n")

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b); n = len(b)
    return -sum(v / n * math.log2(v / n) for v in c.values())

D = base + "/7952987A/saves/0009000000000001/00000000-0000-0000-0000-00007952987a"
DB = base + "/7952987A.bak-20261229/saves/0009000000000001/00000000-0000-0000-0000-00007952987a"

def rd(f):
    return open(f, "rb").read()

# ---------- 1. Player save: full dump + diff ----------
p("=== 1. PLAYER SAVE ===")
pl_new = rd(D + "/Player~333dc56ddffd8ea0/v31/0")
pl_old = rd(DB + "/Player~333dc56ddffd8ea0/v26/0")
for tag, b in (("v26", pl_old), ("v31", pl_new)):
    p("--- %s size=%d entropy=%.3f ---" % (tag, len(b), ent(b)))
    for i in range(0, len(b), 32):
        row = b[i:i+32]
        p("%04x  %-48s  %s" % (i, " ".join("%02x" % c for c in row),
                               "".join(chr(c) if 32 <= c < 127 else "." for c in row)))
# common prefix/suffix
n = min(len(pl_old), len(pl_new))
cp = 0
while cp < n and pl_old[cp] == pl_new[cp]: cp += 1
cs = 0
while cs < n - cp and pl_old[len(pl_old)-1-cs] == pl_new[len(pl_new)-1-cs]: cs += 1
p("Player v26 vs v31: common prefix %d, common suffix %d" % (cp, cs))
p("Player differing region: [%d,%d)" % (cp, len(pl_new) - cs))
p("  old: %s" % pl_old[cp:len(pl_old)-cs].hex())
p("  new: %s" % pl_new[cp:len(pl_new)-cs].hex())

# ---------- 2. Settings dump ----------
p("")
p("=== 2. SETTINGS PROFILE ===")
st = rd(D + "/SettingsProfileSettings~0b4e25fca06268d0/v42/0")
p("size", len(st))
txt = "".join(chr(c) if 32 <= c < 127 else "\n" for c in st)
p("ascii view:")
p(txt)

# ---------- 3. SARC version diff (decisive compression test) ----------
p("")
p("=== 3. SARC0015 v859 vs v890 ===")
a = rd(DB + "/SARC0015~f3ad35e1a05a7da0/v859/0")
b = rd(D + "/SARC0015~f3ad35e1a05a7da0/v890/0")
p("sizes", len(a), len(b))
n = min(len(a), len(b))
cp = 0
while cp < n and a[cp] == b[cp]: cp += 1
cs = 0
while cs < n - cp and a[len(a)-1-cs] == b[len(b)-1-cs]: cs += 1
p("common prefix %d  common suffix %d  (sizes %d/%d)" % (cp, cs, len(a), len(b)))
blk = 16
same = sum(1 for i in range(0, n - blk + 1, blk) if a[i:i+blk] == b[i:i+blk])
p("identical 16B blocks: %d / %d  (%.1f%%)" % (same, n // blk, 100.0 * same / (n // blk)))
# where do identical blocks cluster?
runs = []
cur = None
for i in range(0, n - blk + 1, blk):
    if a[i:i+blk] == b[i:i+blk]:
        if cur is None: cur = [i, i]
        else: cur[1] = i
    else:
        if cur: runs.append(tuple(cur)); cur = None
if cur: runs.append(tuple(cur))
p("identical runs (start,end,len):")
for r in sorted(runs, key=lambda t: -(t[1]-t[0]))[:25]:
    p("  %8d %8d %8d" % (r[0], r[1], r[1]-r[0]))

p("")
p("=== 3b. SARC0000 v24 vs v25 ===")
c = rd(DB + "/SARC0000~f3a9b4e1a0576c96/v24/0")
d = rd(D + "/SARC0000~f3a9b4e1a0576c96/v25/0")
p("sizes", len(c), len(d))
n = min(len(c), len(d))
cp = 0
while cp < n and c[cp] == d[cp]: cp += 1
cs = 0
while cs < n - cp and c[len(c)-1-cs] == d[len(d)-1-cs]: cs += 1
p("common prefix %d  common suffix %d" % (cp, cs))
same = sum(1 for i in range(0, n - blk + 1, blk) if c[i:i+blk] == d[i:i+blk])
p("identical 16B blocks: %d / %d  (%.1f%%)" % (same, n // blk, 100.0 * same / (n // blk)))

# ---------- 4. SARC header + string scan ----------
p("")
p("=== 4. SARC0015 v890 structure ===")
p("header 0x000-0x080 u32 view:")
for i in range(0, 0x80, 4):
    v = struct.unpack_from("<I", b, i)[0]
    p("  +0x%03x  %10d  0x%08x" % (i, v, v))
p("header hex 0x000-0x100:")
for i in range(0, 0x100, 32):
    p("%04x  %s" % (i, b[i:i+32].hex()))

p("--- fourcc / magic scan over whole payload ---")
for magic in (b"RPF9", b"ASAV", b"SARC", b"GA412", b"RSC7", b"RSCA", b"SCAR", b"Oodle", b"oodle",
              b"KRAP", b"LZ4-", b"\x28\xb5\x2f\xfd", b"\x04\x22\x4d\x18", b"BZh", b"\xfd7zXZ",
              b"7z\xbc\xaf", b"PK\x03\x04", b"SQLite", b"OggS", b"fLaC", b"\x1f\x8b"):
    idxs = []
    i = b.find(magic)
    while i != -1 and len(idxs) < 8:
        idxs.append(i); i = b.find(magic, i + 1)
    p("  %-10r x%d  first=%s" % (magic, len(idxs), idxs[:8]))

p("--- zlib-header candidates (CMF/FLG valid) + inflate ---")
cnt = 0
found = []
for i in range(0, len(b) - 2):
    cmf, flg = b[i], b[i+1]
    if (cmf & 0x0f) != 8: continue
    if ((cmf << 8) | flg) % 31: continue
    if cmf >> 4 > 7: continue
    try:
        r = zlib.decompressobj()
        o = r.decompress(b[i:i+8192])
        if len(o) > 64:
            found.append((i, len(o), o[:32]))
            cnt += 1
            if cnt > 30: break
    except Exception:
        pass
p("  zlib-stream starts found: %d" % len(found))
for i, l, h in found[:20]:
    p("  off=%d -> %d bytes head=%r" % (i, l, h))

p("--- raw-deflate scan: every offset, first 512 bytes out ---")
hits = []
for i in range(0, min(len(b), 200000) - 600):
    try:
        r = zlib.decompressobj(-15)
        o = r.decompress(b[i:i+600])
        if len(o) > 128:
            hits.append((i, len(o)))
            if len(hits) > 40: break
    except Exception:
        pass
p("  raw deflate hits: %d  %s" % (len(hits), hits[:20]))

p("--- printable ASCII runs >= 6 ---")
runs = []
cur = bytearray()
for i, ch in enumerate(b):
    if 32 <= ch < 127:
        cur.append(ch)
    else:
        if len(cur) >= 6: runs.append((i - len(cur), cur.decode()))
        cur = bytearray()
p("  count", len(runs))
for off, s in runs[:60]:
    p("  %8d  %s" % (off, s[:120]))

p("--- UTF-16LE runs >= 5 chars ---")
runs = []
i = 0
cur = []
while i + 1 < len(b):
    lo, hi = b[i], b[i+1]
    if hi == 0 and 32 <= lo < 127:
        cur.append(chr(lo)); i += 2
    else:
        if len(cur) >= 5: runs.append((i - 2*len(cur), "".join(cur)))
        cur = []; i += 1 if hi == 0 else 2
if len(cur) >= 5: runs.append((i - 2*len(cur), "".join(cur)))
p("  count", len(runs))
for off, s in runs[:60]:
    p("  %8d  %s" % (off, s[:120]))

flush()
print("WROTE", len(out), "lines")