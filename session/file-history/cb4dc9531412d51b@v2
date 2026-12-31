import sys, zlib, os

p = sys.argv[1]
b = open(p,'rb').read()
print("file", p, len(b))
print("head", b[:64].hex())
print("magic", b[:4], "ver", int.from_bytes(b[4:8],'little'))
# header u32s
for off in range(0,64,4):
    v = int.from_bytes(b[off:off+4],'little')
    print("  +%03d  %d  0x%08x" % (off, v, v))

# try zlib at every offset, raw-deflate too
best=[]
for start in range(0, 512):
    for wbits in (15, -15, 47):
        try:
            d = zlib.decompressobj(wbits)
            out = d.decompress(b[start:])
            if len(out) > 1024:
                best.append((len(out), start, wbits, out))
        except Exception:
            pass
best.sort(reverse=True, key=lambda t: t[0])
for n,start,wbits,out in best[:6]:
    print("HIT start=%d wbits=%d out=%d" % (start,wbits,n))

if not best:
    print("no zlib hit; trying gzip / bz2 / lzma")
    import gzip,bz2,lzma
    for name,fn in (("gzip",lambda x: gzip.decompress(x)),("bz2",lambda x: bz2.decompress(x)),
                    ("lzma",lambda x: lzma.decompress(x))):
        for start in (0,128,256):
            try:
                o=fn(b[start:]); print(" ",name,start,len(o))
            except Exception: pass
    sys.exit(0)

out = best[0][3]
open('/tmp/luna-dec/sarc.out','wb').write(out)
print("wrote /tmp/luna-dec/sarc.out", len(out))
# scan for keywords
for kw in (b'buckme', b'BuckMe', b'BUCKME', b'bank', b'froz', b'Froz', b'account', b'Account',
           b'freeze', b'Frozen', b'frozen'):
    print(kw, out.count(kw))
# ascii strings sample
import re
strs = re.findall(rb'[\x20-\x7e]{5,}', out)
print("ascii strings:", len(strs))
for s in strs[:60]:
    print("   ", s[:100])
# utf16
u = re.findall(rb'(?:[\x20-\x7e]\x00){4,}', out)
print("utf16 strings:", len(u))
for s in u[:60]:
    print("   U", s.decode('utf-16-le', 'replace')[:100])