#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M=$R/mods
D=$M/viper_appearance_menu.dll
strings -a "$D" > /tmp/vs.txt 2>/dev/null

echo "=== 1. ALL 'fallback' lines (cap 300 cols) ==="
grep -n -- "fallback\|Fallback\|FALLBACK" /tmp/vs.txt | cut -c1-300 | head -60

echo ""
echo "=== 2. appearance-menu strings 28585-28700 (cap 1200 cols) ==="
sed -n '28585,28700p' /tmp/vs.txt | cut -c1-1200

echo ""
echo "=== 3. the 'Off: nothing is put back' full string ==="
grep -n -- "nothing is put back" /tmp/vs.txt | cut -c1-1500

echo ""
echo "=== 4. on-disk: mods tree ==="
ls -la "$M" 2>&1 | head -40
echo "--- subdirs ---"
find "$M" -maxdepth 2 -type f 2>/dev/null | head -60

echo ""
echo "=== 5. current toml files ==="
for f in "$M"/*.toml; do echo "##### $f"; cat "$f"; echo; done 2>&1 | head -80

echo ""
echo "=== 6. any *.log under target/release (newest 15) ==="
find /mnt/c/Users/akclark/source/repos/git.vodka.build/target -name '*.log' -type f 2>/dev/null | head -20

echo ""
echo "=== 7. log_file / .log names referenced by the DLL ==="
grep -n -- "\.log\|log_file\|viper\.toml\|settings\.toml\|_appearance_menu\.toml" /tmp/vs.txt | cut -c1-260 | head -40

echo ""
echo "=== 8. DONE ==="