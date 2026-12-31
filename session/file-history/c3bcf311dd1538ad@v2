#!/bin/bash
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
for d in 7952987A 7952987A.bak-20261229; do
  echo "########## $d"
  find "$D/$d" -type f -printf '%s  %TY-%Tm-%Td_%TH:%TM  %p\n' 2>/dev/null | sort -k3
done
echo "########## diff of file lists"
diff <(cd "$D/7952987A" && find . -type f | sort) <(cd "$D/7952987A.bak-20261229" && find . -type f | sort)
echo "########## SARC headers"
python3 -I - <<'PY'
import os,glob
base="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
for d in ("7952987A","7952987A.bak-20261229"):
    for p in sorted(glob.glob(base+"/"+d+"/saves/*/*/v*/0")):
        b=open(p,'rb').read()
        sz=len(b)
        hdr=[int.from_bytes(b[o:o+4],'little') for o in range(0,36,4)]
        print(d, p.split('/data/')[1], "size",sz)
        print("   ", hdr)
PY