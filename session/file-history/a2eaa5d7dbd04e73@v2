#!/bin/bash
# Search the GTA6 staging tree and the vodka data dir for "buckme".
S=/mnt/c/gta6-staging
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"

echo "=== staging top level ==="
ls -la "$S" 2>&1 | head -40
echo "=== staging Game dir ==="
ls -la "$S/Game" 2>&1 | head -60

echo "=== screenshots dir ==="
ls -la "$D/data/screenshots" 2>&1 | head -30

echo "=== all files under staging, by size (top 40) ==="
find "$S" -type f -printf '%s %p\n' 2>/dev/null | sort -rn | head -40

echo "=== total size / file count of staging ==="
find "$S" -type f 2>/dev/null | wc -l
du -sh "$S" 2>/dev/null

echo "=== grep -ril buckme over staging (ascii, incl. binary) ==="
grep -ril 'buckme' "$S" 2>/dev/null | head -30

echo "=== grep -ril buckme over vodka data dir ==="
grep -ril 'buckme' "$D" 2>/dev/null | head -30

echo "=== utf16le buckme search over staging (python) ==="
python3 -I - "$S" <<'PY'
import sys,os,re
root=sys.argv[1]
pat_a=b'buckme'; pat_u='buckme'.encode('utf-16-le')
hits=[]
for dp,dn,fn in os.walk(root):
    for f in fn:
        p=os.path.join(dp,f)
        try:
            if os.path.getsize(p) > 400*1024*1024: continue
            b=open(p,'rb').read()
        except Exception: continue
        ia=b.lower().find(pat_a); iu=b.lower().find(pat_u)
        if ia>=0 or iu>=0:
            hits.append((p,ia,iu))
for p,ia,iu in hits[:40]:
    print("HIT",p,"ascii@",ia,"utf16@",iu)
print("total hits",len(hits))
PY