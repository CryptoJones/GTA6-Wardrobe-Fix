#!/bin/bash
V=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== does VODKA reference viper at all? (Cargo manifests) ==="
grep -rn --include=Cargo.toml -i 'viper' "$V" 2>/dev/null | head -30
echo "=== viper in VODKA rust sources ==="
grep -rn --include='*.rs' -i 'viper' "$V/crates" "$V/apps" 2>/dev/null | head -40
echo "=== lockfile ==="
grep -n -i 'viper' "$V/Cargo.lock" 2>/dev/null | head -20
echo "=== how does mods.rs load? ==="
sed -n '1,80p' "$V/apps/larp/src/mods.rs" 2>/dev/null
echo "=== run log: ANY line mentioning viper/asi/dll/host/link ==="
grep -aiE 'viper|\.asi|\.dll|link|host' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -25
echo "=== full mod-load context (10 lines around) ==="
grep -an -B3 -A6 'mod loaded' /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -30
echo DONE