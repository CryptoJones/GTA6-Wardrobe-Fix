#!/bin/bash
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
python3 -I - "$D" <<'PY'
import sys, glob, os, re, zlib
base = sys.argv[1]
pats = [base+"/7952987A/saves/*/*/v*/0", base+"/7952987A.bak-20261229/saves/*/*/v*/0"]
for pat in pats:
    for p in sorted(glob.glob(pat)):
        b = open(p,'rb').read()
        sz = len(b)
        rel = p.split('/data/')[1]
        print("=====", rel, "size", sz)
        for off in range(0, 40, 4):
            print("   +%03d %d 0x%08x" % (off, int.from_bytes(b[off:off+4],'little'), int.from_bytes(b[off:off+4],'little')))
        print("   utf16name", re.findall(rb'(?:[\x20-\x7e]\x00){4,}', b[:512])[:3])
        # entropy
        import math, collections
        c = collections.Counter(b); H = -sum((n/sz)*math.log2(n/sz) for n in c.values())
        print("   entropy %.3f  nonzero-after-512 %s" % (H, sum(1 for x in b[512:] if x)/max(1,len(b)-512)))
        # try inflate at offsets beyond header
        found = []
        for start in range(0, 1024):
            for wbits in (15, -15, 47):
                try:
                    d = zlib.decompressobj(wbits)
                    out = d.decompress(b[start:])
                    if len(out) > 4096:
                        found.append((len(out), start, wbits))
                except Exception:
                    pass
        found.sort(reverse=True)
        print("   inflate hits:", found[:5] if found else "none")
PY