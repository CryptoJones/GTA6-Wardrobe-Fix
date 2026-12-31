#!/bin/bash
# p122: dump the small plaintext containers in full; header-dump the SARC pair.
R=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A
S=$R/saves/0009000000000001/00000000-0000-0000-0000-00007952987a

echo "=== A. Player v37 manifest ==="
cat "$S/Player~333dc56ddffd8ea0/v37/manifest"; echo
echo "=== B. Player v37/1 (296B) ==="
cat "$S/Player~333dc56ddffd8ea0/v37/1"; echo
echo "=== C. Player v37/0 strings (2012B) ==="
strings -a -n 3 "$S/Player~333dc56ddffd8ea0/v37/0" | head -60
echo "=== D. Player v37/0 hex head 320 ==="
xxd -l 320 "$S/Player~333dc56ddffd8ea0/v37/0"
echo "=== E. SettingsProfileSettings v42 strings ==="
strings -a -n 3 "$S/SettingsProfileSettings~0b4e25fca06268d0/v42/0" | head -50
echo "=== F. SARC0000 v27 hex head 128 ==="
xxd -l 128 "$S/SARC0000~f3a9b4e1a0576c96/v27/0"
echo "=== G. SARC0015 v1018 hex head 128 ==="
xxd -l 128 "$S/SARC0015~f3ad35e1a05a7da0/v1018/0"
echo "=== H. SARC manifests ==="
cat "$S/SARC0000~f3a9b4e1a0576c96/v27/manifest"; echo
cat "$S/SARC0015~f3ad35e1a05a7da0/v1018/manifest"; echo
echo "P122 DONE"