import sys
data=open("/tmp/divine/DiVIne.asi","rb").read()
# .rdata raw 0x15E600 vaddr 0x160000 ; map file off -> VA for rdata and .text
def off2va(o):
    if 0x15E600 <= o < 0x15E600+0x77C00: return 0x180000000+0x160000+(o-0x15E600)
    if 0x400 <= o < 0x400+0x15E200: return 0x180000000+0x1000+(o-0x400)
    return None
for pat in sys.argv[1:]:
    p=pat.encode()
    i=0; hits=[]
    while True:
        i=data.find(p,i)
        if i<0: break
        # require NUL-terminated and preceded by NUL (standalone string)
        if i>0 and data[i-1]==0 and (i+len(p)<len(data) and data[i+len(p)]==0):
            hits.append(off2va(i))
        i+=1
    print(pat, "->", [hex(h) if h else "?" for h in hits])
