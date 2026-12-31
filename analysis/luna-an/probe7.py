import os, glob, zlib, math, collections, struct

base = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
out = []
def p(*a): out.append(" ".join(str(x) for x in a))
def flush():
    with open("/mnt/c/Users/akclark/probe7.out", "w") as fh:
        fh.write("\n".join(out) + "\n")

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b); n = len(b)
    return -sum(v / n * math.log2(v / n) for v in c.values())

def rd(f): return open(f, "rb").read()

# discover every container, grouped by name-hash, pick newest version
cont = collections.defaultdict(list)
for f in glob.glob(base + "/*/saves/*/*/*/v*/0"):
    parts = f.split("/")
    ver = int(parts[-2])
    cont[parts[-3]].append((ver, f))
p("=== containers ===")
for k in sorted(cont):
    vs = sorted(cont[k])
    p("%-45s versions %s" % (k, [v for v, _ in vs]))

def newest(name_frag):
    for k in cont:
        if name_frag in k:
            return sorted(cont[k])[-1][1], sorted(cont[k])
    return None, []

p("")
p("=== 1. PLAYER SAVE (full dump) ===")
pf, pvs = newest("Player")
if pf:
    p("file", pf, "versions", [v for v, _ in pvs])
    b = rd(pf)
    p("size %d entropy %.3f" % (len(b), ent(b)))
    for i in range(0, len(b), 32):
        row = b[i:i+32]
        p("%04x  %-48s  %s" % (i, " ".join("%02x" % c for c in row),
                               "".join(chr(c) if 32 <= c < 127 else "." for c in row)))
    if len(pvs) >= 2:
        old = rd(pvs[-2][1])
        n = min(len(old), len(b)); cp = 0
        while cp < n and old[cp] == b[cp]: cp += 1
        cs = 0
        while cs < n - cp and old[len(old)-1-cs] == b[len(b)-1-cs]: cs += 1
        p("diff vs v%d: prefix %d suffix %d" % (pvs[-2][0], cp, cs))
        p("  old[%d:%d] %s" % (cp, len(old)-cs, old[cp:len(old)-cs].hex()))
        p("  new[%d:%d] %s" % (cp, len(b)-cs, b[cp:len(b)-cs].hex()))

p("")
p("=== 2. SETTINGS SAVE (full text) ===")
sf, svs = newest("SettingsProfile")
if sf:
    b = rd(sf)
    p("file", sf, "size", len(b), "entropy %.3f" % ent(b))
    p("".join(chr(c) if 32 <= c < 127 else "\n" for c in b))

p("")
p("=== 3. SARC0015 newest vs previous (compression test) ===")
nf, nvs = newest("SARC0015")
if nf and len(nvs) >= 2:
    a = rd(nvs[-2][1]); b = rd(nf)
    p("%s (v%d) vs %s (v%d)" % (nvs[-2][1], nvs[-2][0], nf, nvs[-1][0]))
    p("sizes", len(a), len(b))
    n = min(len(a), len(b))
    cp = 0
    while cp < n and a[cp] == b[cp]: cp += 1
    cs = 0
    while cs < n - cp and a[len(a)-1-cs] == b[len(b)-1-cs]: cs += 1
    p("common prefix %d  common suffix %d" % (cp, cs))
    blk = 16
    same = sum(1 for i in range(0, n - blk + 1, blk) if a[i:i+blk] == b[i:i+blk])
    p("identical 16B blocks: %d / %d  (%.1f%%)" % (same, n // blk, 100.0*same/(n//blk)))
    runs, cur = [], None
    for i in range(0, n - blk + 1, blk):
        if a[i:i+blk] == b[i:i+blk]:
            cur = [i, i] if cur is None else [cur[0], i]
        else:
            if cur: runs.append(tuple(cur)); cur = None
    if cur: runs.append(tuple(cur))
    p("longest identical runs:")
    for r in sorted(runs, key=lambda t: -(t[1]-t[0]))[:20]:
        p("  %8d %8d %8d" % (r[0], r[1], r[1]-r[0]))
    flush()
    SARC = b
else:
    SARC = rd(nf) if nf else b""
    p("only one version:", nvs)

p("")
p("=== 4. SARC0000 newest vs previous ===")
of, ovs = newest("SARC0000")
if of and len(ovs) >= 2:
    a = rd(ovs[-2][1]); b = rd(of)
    n = min(len(a), len(b))
    cp = 0
    while cp < n and a[cp] == b[cp]: cp += 1
    cs = 0
    while cs < n - cp and a[len(a)-1-cs] == b[len(b)-1-cs]: cs += 1
    p("sizes", len(a), len(b), "prefix %d suffix %d" % (cp, cs))
    blk = 16
    same = sum(1 for i in range(0, n - blk + 1, blk) if a[i:i+blk] == b[i:i+blk])
    p("identical 16B blocks: %d / %d (%.1f%%)" % (same, n//blk, 100.0*same/(n//blk)))

if SARC:
    b = SARC
    p("")
    p("=== 5. SARC0015 header u32 view 0x000-0x080 ===")
    for i in range(0, 0x80, 4):
        v = struct.unpack_from("<I", b, i)[0]
        p("  +0x%03x  %10d  0x%08x" % (i, v, v))
    p("hex 0x000-0x100:")
    for i in range(0, 0x100, 32):
        p("%04x  %s" % (i, b[i:i+32].hex()))

    p("")
    p("=== 6. magic scan ===")
    for magic in (b"RPF9", b"ASAV", b"SARC", b"GA412", b"RSC7", b"RSCA", b"SCAR", b"oodle",
                  b"KRAP", b"LZ4-", b"\x28\xb5\x2f\xfd", b"\x04\x22\x4d\x18", b"BZh",
                  b"\xfd7zXZ", b"7z\xbc\xaf", b"PK\x03\x04", b"SQLite", b"OggS", b"fLaC"):
        idxs, i = [], b.find(magic)
        while i != -1 and len(idxs) < 8:
            idxs.append(i); i = b.find(magic, i+1)
        p("  %-12r x%-3d first=%s" % (magic, len(idxs), idxs[:8]))

    p("")
    p("=== 7. zlib-header candidates + inflate ===")
    found, cnt = [], 0
    for i in range(0, len(b)-2):
        cmf, flg = b[i], b[i+1]
        if (cmf & 0x0f) != 8 or cmf >> 4 > 7: continue
        if ((cmf << 8) | flg) % 31: continue
        try:
            o = zlib.decompressobj().decompress(b[i:i+8192])
            if len(o) > 64:
                found.append((i, len(o), o[:24])); cnt += 1
                if cnt > 25: break
        except Exception: pass
    p("  found %d" % len(found))
    for i, l, h in found[:20]: p("  off=%d -> %d bytes %r" % (i, l, h))

    p("")
    p("=== 8. raw-deflate scan (offsets 0..60000, 600B window) ===")
    hits = []
    for i in range(0, min(len(b), 60000) - 600):
        try:
            o = zlib.decompressobj(-15).decompress(b[i:i+600])
            if len(o) > 128:
                hits.append((i, len(o)))
                if len(hits) > 30: break
        except Exception: pass
    p("  hits %d %s" % (len(hits), hits[:20]))

    p("")
    p("=== 9. ASCII runs >= 6 ===")
    runs, cur = [], bytearray()
    for i, ch in enumerate(b):
        if 32 <= ch < 127: cur.append(ch)
        else:
            if len(cur) >= 6: runs.append((i-len(cur), cur.decode()))
            cur = bytearray()
    p("  count %d" % len(runs))
    for off, s in runs[:80]: p("  %8d  %s" % (off, s[:110]))

    p("")
    p("=== 10. UTF-16LE runs >= 5 ===")
    runs, i, cur = [], 0, []
    while i + 1 < len(b):
        lo, hi = b[i], b[i+1]
        if hi == 0 and 32 <= lo < 127:
            cur.append(chr(lo)); i += 2
        else:
            if len(cur) >= 5: runs.append((i-2*len(cur), "".join(cur)))
            cur = []; i += 1 if hi == 0 else 2
    if len(cur) >= 5: runs.append((i-2*len(cur), "".join(cur)))
    p("  count %d" % len(runs))
    for off, s in runs[:80]: p("  %8d  %s" % (off, s[:110]))

flush()
print("WROTE", len(out), "lines")