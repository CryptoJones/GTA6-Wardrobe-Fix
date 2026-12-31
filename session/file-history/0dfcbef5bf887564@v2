#!/bin/bash
# grep the vodka repo for save-format and buckme clues. Run under WSL.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
cd "$R" || { echo "NO REPO"; exit 1; }

echo "=== tree: crates ==="
ls crates 2>/dev/null

echo
echo "=== ASAV (magic) ==="
grep -ril --binary-files=without-match 'ASAV' crates apps docs launcher scripts 2>/dev/null | head -20

echo
echo "=== buckme (case-insensitive, all files) ==="
grep -ril --binary-files=without-match 'buckme' . --exclude-dir=target --exclude-dir=.git --exclude-dir=.cargo 2>/dev/null | head -20

echo
echo "=== frozen ==="
grep -ril --binary-files=without-match 'frozen' crates apps docs launcher scripts 2>/dev/null | head -20

echo
echo "=== save/asav codec hints: zstd|lz4|lzma|brotli in Cargo.toml ==="
grep -rn --include=Cargo.toml -E 'zstd|lz4|lzma|brotli|flate2|snap|quicklz' . --exclude-dir=target 2>/dev/null | head -30

echo
echo "=== files mentioning 'asav' or 'save' in crates (names) ==="
find crates apps -type f -name '*.rs' 2>/dev/null | grep -iE 'save|asav|profil|storage|container' | head -40

echo
echo "=== docs listing ==="
ls docs 2>/dev/null | head -40

echo "(end)"