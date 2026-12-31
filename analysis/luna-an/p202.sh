#!/bin/bash
set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
M=$R/target/release/mods
echo "=== locked.txt head ==="
head -c 600 "$M/DiVIne/locked.txt" 2>&1 | tr -cd '\11\12\15\40-\176'
echo; echo "=== locked.txt line count ==="
wc -l < "$M/DiVIne/locked.txt" 2>&1
echo
echo "=== found.txt ==="
cat "$M/DiVIne/found.txt" 2>&1 | tr -cd '\11\12\15\40-\176'
echo; echo "=== places.txt ==="
cat "$M/DiVIne/places.txt" 2>&1 | tr -cd '\11\12\15\40-\176'
echo; echo "=== garage.txt head ==="
head -c 400 "$M/DiVIne/garage.txt" 2>&1 | tr -cd '\11\12\15\40-\176'
echo
echo "=== plugins dir ==="
ls -la "$M/DiVIne/plugins" 2>&1 | tr -cd '\11\12\15\40-\176'
echo
echo "=== DiVIne.asi: outfit/topless/closet command strings ==="
strings -a "$M/DiVIne.asi" 2>/dev/null | grep -iE 'outfit|topless|no.?top|strip|undress|naked' | head -40
echo
echo "=== DiVIne.asi: closet menu labels ==="
strings -a "$M/DiVIne.asi" 2>/dev/null | grep -iE '^closet|closet:' | head -40
echo
echo "=== VODKA repo: hooking infrastructure ==="
grep -rniE 'minhook|detour|hook_|trampoline|ihook|larp_hook' "$R/crates" "$R/apps" --include=*.rs --include=*.toml -l 2>/dev/null | head -20
echo "--- hook crate names in Cargo.lock ---"
grep -iE '^name = ' "$R/Cargo.lock" 2>/dev/null | grep -iE 'hook|detour|inject' | head
echo
echo "=== VODKA repo: any S_APPLY / apply_outfit / clothing refs ==="
grep -rniE 'apply_outfit|s_apply|clothing|wardrobe|drawable' "$R/crates" "$R/apps" --include=*.rs 2>/dev/null | head -20