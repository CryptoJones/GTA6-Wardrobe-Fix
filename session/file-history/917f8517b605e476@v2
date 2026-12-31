#!/bin/bash
E=/mnt/c/gta6-staging/Game/game_scarlett_master.exe
D=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/viper_appearance_menu.dll
echo "=== exe size ==="
ls -la "$E"
echo "=== ASCII 'viper' in exe ==="
grep -aoi 'viper' "$E" | wc -l
echo "=== UTF-16LE 'viper' in exe (strings -el) ==="
strings -el "$E" 2>/dev/null | grep -ci 'viper'
strings -el "$E" 2>/dev/null | grep -i 'viper' | head -20
echo "=== raw UTF-16 byte pattern v,i,p,e,r ==="
grep -aoP 'v\x00i\x00p\x00e\x00r' "$E" | wc -l
echo "=== exe section headers (looking for .viper) ==="
objdump -h "$E" 2>/dev/null | head -30 || echo "no objdump"
echo "=== DLL: exports ==="
objdump -p "$D" 2>/dev/null | grep -iA30 'Export Table' | head -40 || echo "no objdump for dll"
echo "=== DLL: does it mention DllMain / vipper symbols ==="
objdump -t "$D" 2>/dev/null | grep -iE 'viper|dllmain|DllMain' | head -20
echo "=== DLL: VIPER_LINK / input hook present? ==="
grep -aoiE 'viper_input_hook|VIPER_LINK|__viper_dispatch' "$D" | sort -u | head
echo "=== gta6-staging/Game listing ==="
ls -la /mnt/c/gta6-staging/Game/ 2>/dev/null | head -40
echo DONE