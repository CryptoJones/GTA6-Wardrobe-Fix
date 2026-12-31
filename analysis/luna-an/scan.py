import os,sys,collections,math
root=sys.argv[1]
def ent(b):
    c=collections.Counter(b); n=len(b)
    return -sum(v/n*math.log2(v/n) for v in c.values())
for dp,dn,fn in os.walk(root):
    for f in sorted(fn):
        p=os.path.join(dp,f)
        b=open(p,'rb').read()
        rel=os.path.relpath(p,root)
        print(f"{len(b):>9}  {ent(b):5.2f}  {rel}")
