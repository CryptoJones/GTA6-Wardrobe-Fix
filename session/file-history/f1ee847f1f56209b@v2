#!/bin/bash
# Targeted buckme hunt: small RPFs + names inside big RPF headers.
G=/mnt/c/gta6-staging/Game
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"

echo "=== small-file grep (skip >600MB) ==="
python3 -I - "$G" <<'PY'
import sys,os
root=sys.argv[1]
pa=b'buckme'; pu='buckme'.encode('utf-16-le')
for dp,dn,fn in os.walk(root):
    for f in fn:
        p=os.path.join(dp,f)
        try: sz=os.path.getsize(p)
        except Exception: continue
        if sz>600*1024*1024: continue
        try: b=open(p,'rb').read()
        except Exception: continue
        ia=b.lower().find(pa); iu=b.lower().find(pu)
        if ia>=0 or iu>=0: print("HIT",p,sz,"ascii@",ia,"utf16@",iu)
print("small-file scan done")
PY

echo "=== names inside big RPFs (first 8MB of each = dir table) ==="
for f in levels.rpf packs.rpf data.rpf navmeshes.rpf anim.rpf; do
  [ -f "$G/$f" ] || continue
  n=$(head -c 8388608 "$G/$f" | tr -c '[:print:]' '\n' | grep -i -c buckme 2>/dev/null)
  echo "$f buckme-name-hits=$n"
done

echo "=== all file names in script.rpf / common.rpf / appdata0.rpf ==="
for f in script.rpf common.rpf appdata0.rpf; do
  [ -f "$G/$f" ] || continue
  echo "--- $f ---"
  head -c 4194304 "$G/$f" | tr -c '[:print:]' '\n' | grep -E '.{4,}' | head -60
done

echo "=== screenshots dir ==="
ls -la "$D/data/screenshots" 2>&1 | head -30
echo "=== data dir tree (2 levels) ==="
find "$D/data" -maxdepth 2 2>/dev/null | head -60
echo "=== vodka logs anywhere ==="
find "$D" -maxdepth 3 -name '*.log' -o -maxdepth 3 -name '*.txt' 2>/dev/null | head -20
echo "=== buckme filename search over C:\\Users\\akclark (names only) ==="
find /mnt/c/Users/akclark -maxdepth 6 -iname '*buckme*' 2>/dev/null | head -20
find /mnt/c/gta6-staging -maxdepth 6 -iname '*buckme*' 2>/dev/null | head -20
echo "=== DONE ==="