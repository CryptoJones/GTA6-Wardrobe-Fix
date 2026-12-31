#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods
echo "=== mods dir ==="
ls -la "$M" 2>&1 | head -20
echo "=== DiVIne subdir ==="
ls -la "$M/DiVIne" 2>&1 | head -30
echo "=== sha256 of installed asi ==="
sha256sum "$M/DiVIne.asi" 2>&1
sha256sum /mnt/c/Users/akclark/Downloads/vodka-trainers-virustotal/DiVIne.asi 2>&1
echo "=== local-ish: any other DiVIne.asi ==="
timeout 60 find /mnt/c/Users/akclark -iname 'DiVIne.asi' 2>/dev/null | head -10
