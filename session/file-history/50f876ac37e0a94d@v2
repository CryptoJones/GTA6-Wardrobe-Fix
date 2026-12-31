import sys, glob, os, re, math, collections

base = sys.argv[1]
print("BASE", base, os.path.isdir(base))

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b)
    return -sum((n/len(b))*math.log2(n/len(b)) for n in c.values())

# ---- 1. ASAV headers, no inflate ----
for pat in (base+"/*/saves/*/*/*/v*/0", base+"/*/saves/*/*/*/v*/1"):
    for p in sorted(glob.glob(pat)):
        b = open(p,'rb').read()
        rel = p.split('/data/')[1]
        print("=====", rel, "size", len(b))
        if pat.endswith('/0'):
            for off in range(0, 40, 4):
                print("   +%03d %d 0x%08x" % (off, int.from_bytes(b[off:off+4],'little'), int.from_bytes(b[off:off+4],'little')))
            print("   utf16", re.findall(rb'(?:[\x20-\x7e]\x00){4,}', b[:512])[:3])
            print("   entropy %.3f" % ent(b))
        else:
            print("   hex", b.hex())

# ---- 2. oodle / compression markers anywhere in the save tree ----
print("### compression markers in save tree")
for p in sorted(glob.glob(base+"/*/**/*", recursive=True)):
    if os.path.isfile(p) and os.path.getsize(p) < 600000:
        try:
            b = open(p,'rb').read()
        except Exception as e:
            print("   SKIP", p, e); continue
        hits = []
        for kw in (b'oodle', b'kraken', b'nike', b'mermaid', b'bitcomp', b'zlib', b'deflate',
                   b'lz4', b'lzma', b'gzip', b'encrypt', b'XVPTH', b'aes', b'AES'):
            n = b.lower().count(kw.lower())
            if n: hits.append((kw.decode(), n))
        if hits: print("   ", p.split('/data/')[1], hits)

# ---- 3. launcher.log keyword scan ----
log = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/logs/launcher.log"
if os.path.isfile(log):
    b = open(log,'rb').read()
    print("### launcher.log", len(b), "bytes")
    lines = b.split(b'\n')
    print("   lines", len(lines))
    kws = (b'save', b'xgamesave', b'container', b'quota', b'NO_ACCESS', b'BLOB_NOT_FOUND',
           b'error', b'ERROR', b'WARN', b'warn', b'panic', b'fail', b'FAIL', b'buckme',
           b'froz', b'account', b'bank')
    from collections import Counter
    cnt = Counter()
    for ln in lines:
        for k in kws:
            if k in ln: cnt[k.decode()] += 1
    print("   keyword line counts:", dict(cnt))
    # print first/last few lines and any non-larp_gpu lines
    print("   FIRST 3:"); [print("      ", l[:200]) for l in lines[:3]]
    non = [l for l in lines if l.strip() and b'larp_gpu' not in l]
    print("   non-larp_gpu lines:", len(non))
    for l in non[:40]: print("      ", l[:220])
    if len(non) > 40:
        print("      ... last 20:")
        for l in non[-20:]: print("      ", l[:220])