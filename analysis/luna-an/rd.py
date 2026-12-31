import struct, sys
data = open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
# .rdata vaddr 0x160000 raw 0x15E600 ; .text vaddr 0x1000 raw 0x400
def va2off(va):
    r = va - IB
    if 0x1000 <= r < 0x1000+0x15E200: return 0x400 + (r-0x1000)
    if 0x160000 <= r < 0x160000+0x77B96: return 0x15E600 + (r-0x160000)
    if 0x1D8000 <= r < 0x1D8000+0x35644: return 0x1D6200 + (r-0x1D8000)
    raise Exception("bad va %x"%va)
def cstr(va):
    o=va2off(va); e=data.index(b"\x00",o); return data[o:e].decode("latin1")
for a in sys.argv[1:]:
    va=int(a,16)
    print("%016X  %r" % (va, cstr(va)))
