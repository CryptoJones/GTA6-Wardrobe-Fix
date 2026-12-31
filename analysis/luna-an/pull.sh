#!/bin/bash
# Show the ASAV / xgamesave header + codec definitions in the vodka repo.
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
cd "$R" || exit 1

echo "=== ASAV magic as bytes: 41 53 41 56 / 0x56415341 ==="
grep -rn --binary-files=without-match -E '0x56415341|"ASAV"|b"ASAV"|ASAV' crates apps --include='*.rs' 2>/dev/null | head -20

echo
echo "=== larp-deflate: public API ==="
ls crates/larp-deflate/src 2>/dev/null
grep -rn 'pub fn' crates/larp-deflate/src 2>/dev/null | head -30

echo
echo "=== xgamesave.rs head (120 lines) ==="
sed -n '1,120p' crates/larp-hle/src/modules/xgamesave.rs 2>/dev/null

echo
echo "=== xgamesave/layout.rs: struct/enum defs ==="
grep -n -E 'pub struct|pub enum|pub fn|const ' crates/larp-hle/src/modules/xgamesave/layout.rs 2>/dev/null | head -60

echo
echo "=== grep 'deflate|compress|zstd|lz4' inside xgamesave + dstorage ==="
grep -rn -iE 'deflate|compress|zstd|lz4|inflate' crates/larp-hle/src/modules/xgamesave.rs crates/larp-hle/src/modules/xgamesave/ crates/larp-hle/src/modules/dstorage.rs crates/larp-hle/src/modules/dstorage/ 2>/dev/null | head -40

echo
echo "=== Cargo.toml deps of larp-hle and larp-deflate ==="
cat crates/larp-deflate/Cargo.toml 2>/dev/null
echo "--- larp-hle ---"
cat crates/larp-hle/Cargo.toml 2>/dev/null

echo "(end)"