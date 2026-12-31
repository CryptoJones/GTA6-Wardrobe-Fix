#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates
echo "=== A) module files under larp_hle/src/modules ==="
ls -1 "$R/larp_hle/src/modules/" 2>/dev/null | clean
echo "=== B) any file mentioning xuser / signed in / gamertag ==="
grep -rail -e 'xuser' -e 'signed_in' -e 'signed in' -e 'gamertag' "$R" 2>/dev/null | head -20 | clean
echo "=== C) which service GUIDs does vodka register? (module names in the registry) ==="
grep -rn 'INTERFACES' "$R/larp_hle/src/modules/mod.rs" 2>/dev/null | head -40 | clean
echo "--- mod.rs module list ---"
grep -n 'pub mod\|pub use' "$R/larp_hle/src/modules/mod.rs" 2>/dev/null | head -60 | clean
echo "=== D) xstore.rs: what does it do on NETWORK_ERROR / LARP_OWNED ==="
grep -n 'LARP_OWNED\|NETWORK_ERROR\|0x89245301\|fn ' "$R/larp_hle/src/modules/xstore.rs" 2>/dev/null | head -40 | clean
echo "=== E) does anything in the tree implement XUserAddons / GetUser / ProfileSummary? ==="
grep -rn 'XUserAddons\|XUserGet\|ProfileSummary\|XUserShowUI\|XUserCreateUser' "$R" 2>/dev/null | head -20 | clean
echo "=== F) title exe size + does it contain the strings we care about ==="
ls -l /mnt/c/gta6-staging/Game/game_scarlett_master.exe 2>/dev/null | clean
for s in XUserAddonsGetSignedInUsers XUserShowUI XStoreShowUI XGameRuntimeInitialize XNetworkingConnect; do
  n=$(grep -ac "$s" /mnt/c/gta6-staging/Game/game_scarlett_master.exe 2>/dev/null)
  echo "  $s -> $n"
done
echo "=== G) LARP_ env vars the tree reads (full list) ==="
grep -rhoE 'LARP_[A-Z0-9_]+' "$R" 2>/dev/null | sort -u | tr '\n' ' ' | clean
echo ""
echo "done"