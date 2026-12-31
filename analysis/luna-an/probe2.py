import sys, glob, os, re, collections, math

base = sys.argv[1]

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b)
    return -sum((n/len(b))*math.log2(n/len(b)) for n in c.values())

sarcs = sorted(glob.glob(base+"/*/saves/*/*/*/SARC*/v*/0"))
print("=== SARC payloads ===")
for p in sarcs:
    b = open(p,'rb').read()
    rel = p.split('/data/')[1]
    print("=====", rel, "size", len(b), "ent %.4f" % ent(b))
    print("   len%16=%d len%64=%d len4096=%d" % (len(b)%16, len(b)%64, len(b)%4096))
    print("   head256:", b[:256].hex())
    print("   tail64 :", b[-64:].hex())
    for kw in (b'lz4', b'LZ4', b'oodle', b'Oodle', b'kraken', b'zlib', b'ZLIB', b'ASAV',
               b'buckme', b'BuckMe', b'BUCKME', b'buck', b'Buck', b'bank', b'Bank',
               b'froz', b'Froz', b'accoun', b'Accoun'):
        idxs = [m.start() for m in re.finditer(re.escape(kw), b)]
        if idxs:
            print("   KW %r x%d at %s" % (kw, len(idxs), idxs[:8]))
            for i in idxs[:3]:
                print("        ctx:", b[max(0,i-24):i+40])
    # repeated 16-byte block census (ECB / zero-pad detector)
    blocks = collections.Counter(b[i:i+16] for i in range(0, len(b)-15, 16))
    rep = [(n, k.hex()) for k, n in blocks.items() if n > 1]
    rep.sort(reverse=True)
    print("   distinct 16B blocks:", len(blocks), " repeated:", len(rep), " top:", rep[:5])
    # 4-byte run detector
    runs = collections.Counter(b[i:i+4] for i in range(0, len(b)-3, 4))
    print("   top 4B runs:", [(k.hex(), n) for k, n in runs.most_common(6)])

print()
print("=== v24 vs v25 SARC0000 common prefix ===")
a = [p for p in sarcs if 'SARC0000' in p and '/v24/' in p]
c = [p for p in sarcs if 'SARC0000' in p and '/v25/' in p]
if a and c:
    A = open(a[0],'rb').read(); C = open(c[0],'rb').read()
    n = min(len(A), len(C))
    i = 0
    while i < n and A[i] == C[i]: i += 1
    print("   common prefix bytes:", i, "of", n)
    # longest common substring via 8-byte hash sampling
    hs = {}
    for j in range(0, n-7, 8):
        hs.setdefault(A[j:j+8], []).append(j)
    same = 0; tot = 0
    for j in range(0, len(C)-7, 8):
        tot += 1
        if A[j:j+8] in hs: same += 1
    print("   sampled 8B matches at same offset: %d/%d (%.1f%%)" % (same, tot, 100.0*same/tot))

print()
print("=== game exe string hunt ===")
exe = "/mnt/c/gta6-staging/Game/game_scarlett_master.exe"
if os.path.isfile(exe):
    b = open(exe,'rb').read()
    print("   exe", len(b), "bytes")
    for kw in (b'oodle', b'OO2CORE', b'oo2core', b'Oodle', b'KRAKEN', b'kraken',
               b'lz4', b'LZ4', b'zlib', b'ASAV', b'buckme', b'BuckMe', b'BUCKME',
               b'buck', b'frozen', b'Frozen', b'FROZEN', b'bank', b'Bank',
               b'xgame', b'SARC', b'sarc', b'deflate', b'brotli', b'Brotli'):
        n = b.count(kw)
        if n:
            i = b.find(kw)
            print("   %-10r x%-6d first@%d ctx=%r" % (kw, n, i, b[max(0,i-32):i+48]))
    # all printable ascii strings containing buck/bank/froz (case-insens)
    strs = re.findall(rb'[\x20-\x7e]{4,}', b)
    hits = [s for s in strs if re.search(rb'(?i)buck|bank|froz|freeze', s)]
    print("   exe strings matching buck|bank|froz|freeze:", len(hits))
    for s in hits[:60]: print("      ", s[:120])

print()
print("=== oodle / compression DLLs ===")
for d in ("/mnt/c/gta6-staging/Game", "/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release"):
    if os.path.isdir(d):
        fs = sorted(os.listdir(d))
        print("   DIR", d, len(fs), "entries")
        for f in fs:
            if re.search(r'(?i)oo2|oodle|kraken|compress|\.dll$', f):
                print("      ", f)

print()
print("=== small RPF entropy / buckme ===")
for f in ("appdata0.rpf", "common.rpf", "script.rpf", "data.rpf", "Catalog000.bin"):
    p = "/mnt/c/gta6-staging/Game/" + f
    if os.path.isfile(p):
        with open(p,'rb') as fh: head = fh.read(1<<20)
        print("   %-18s size=%d head-1MB ent=%.3f buckme=%d" % (f, os.path.getsize(p), ent(head), head.lower().count(b'buckme')))
        print("      head64:", head[:64].hex())

print()
print("=== disk + config ===")
os.system("df -h /c 2>&1 | head -5")
mc = "/mnt/c/gta6-staging/Game/MicrosoftGame.Config"
if os.path.isfile(mc):
    print(open(mc, 'rb').read().decode('utf-8', 'replace'))