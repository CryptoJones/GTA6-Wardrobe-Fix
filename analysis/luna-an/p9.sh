#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== A. repo files matching httpclient ==="
grep -ril 'httpclient' "$R" --include='*.rs' --include='*.toml' --include='*.md' 2>/dev/null | head -30
echo
echo "=== B. repo files matching libhttp ==="
grep -ril 'libhttp' "$R" --include='*.rs' 2>/dev/null | head -30
echo
echo "=== C. any file (any ext) mentioning HttpOpenRequest/HttpSendRequest/HttpQueryInfo ==="
grep -rl 'HttpSendRequest\|HttpOpenRequest\|HttpQueryInfo\|HttpReadData\|HttpCloseHandle' "$R" 2>/dev/null | head -30
echo
echo "=== D. title dll list in repo ==="
grep -rn 'libhttpclient\|bink2scarlett\|xboxbvhbuilder\|fidelityfx' "$R" --include='*.rs' 2>/dev/null | head -40
echo
echo "=== E. xgamesave.rs head (first 120 lines) ==="
sed -n '1,120p' "$R/crates/larp-hle/src/modules/xgamesave.rs" 2>&1
echo
echo "=== F. xgamesave dir ==="
ls -la "$R/crates/larp-hle/src/modules/xgamesave/" 2>&1
echo
echo "=== G. save_import.rs head ==="
sed -n '1,80p' "$R/launcher/src-tauri/src/save_import.rs" 2>&1
echo
echo "=== H. grep repo for 'compress' / codec names ==="
grep -rn 'brotli\|Brotli\|zstd\|Zstd\|lzma\|Lzma\|snappy\|oodle\|Oodle\|kraken\|crush' "$R" --include='*.rs' --include='*.toml' 2>/dev/null | head -30
echo
echo "=== I. Cargo.toml dependencies (compression-related) ==="
grep -rn 'flate2\|brotli\|zstd\|lz4\|lzma\|snap\|bzip2\|xz' "$R"/Cargo.toml "$R"/crates/*/Cargo.toml "$R"/apps/*/Cargo.toml 2>/dev/null | head -40