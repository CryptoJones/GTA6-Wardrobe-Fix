#!/bin/bash
V=/mnt/c/Users/akclark/source/repos/git.vodka.build
R=$V/target/release
echo "=== mods.rs: any GetProcAddress / init / dispatch beyond LoadLibraryW? ==="
grep -n -iE 'getprocaddress|init|dispatch|export|call|viper|asi' "$V/apps/larp/src/mods.rs" 2>/dev/null | head -30
echo "=== DiVIne.log content ==="
cat "$R/mods/DiVIne/DiVIne.log" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== DiVIne.log mtime now ==="
ls -la "$R/mods/DiVIne/" 2>&1
echo "=== any viper launcher / patcher binary on this box? ==="
ls -la /mnt/c/Users/akclark/ 2>/dev/null | grep -iE 'viper|vodka' | head -20
find /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release -maxdepth 1 -iname '*viper*' 2>/dev/null
echo "=== does the GAME exe carry any viper marker? (120MB grep) ==="
grep -ac -i 'viper' /mnt/c/gta6-staging/Game/game_scarlett_master.exe 2>/dev/null
echo "=== mods folder listing ==="
ls -la "$R/mods/" 2>&1
echo "=== is there a .viper archive / staged payload? ==="
find "$R" -maxdepth 2 -iname '*.viper' -o -maxdepth 2 -iname 'viper*' 2>/dev/null | head
echo DONE