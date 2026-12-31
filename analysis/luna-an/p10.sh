#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== files.rs / xasync.rs http lines ==="
grep -n -i 'http' $R/crates/larp-hle/src/modules/files.rs | head -40
echo "--- xasync ---"
grep -n -i 'http' $R/crates/larp-hle/src/modules/xasync.rs | head -60
echo "=== xgamesave.rs size/head ==="
wc -l $R/crates/larp-hle/src/modules/xgamesave.rs
sed -n '1,90p' $R/crates/larp-hle/src/modules/xgamesave.rs
echo "=== compression deps in Cargo.toml ==="
grep -rn -E 'flate2|zstd|lzma|brotli|snap|oodle|zlib|rkyv|bincode|serde' $R/Cargo.toml $R/crates/*/Cargo.toml $R/apps/*/Cargo.toml 2>/dev/null | head -40
echo "=== save_import.rs ==="
wc -l $R/launcher/src-tauri/src/save_import.rs
sed -n '1,80p' $R/launcher/src-tauri/src/save_import.rs
