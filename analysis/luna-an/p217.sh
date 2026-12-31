echo "=== is there DiVIne SOURCE anywhere on luna? ==="
timeout 110 find /mnt/c/Users/akclark -maxdepth 6 -iname '*divine*' \
  -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | head -40
echo "--- exit $? ---"

echo
echo "=== source dirs under akclark (top level only) ==="
ls -la /mnt/c/Users/akclark/source/repos/ 2>/dev/null | head -40
echo "--- gta6 staging ---"
ls -la /mnt/c/gta6-staging/ 2>/dev/null | head -20
ls -la /mnt/c/gta6-staging/Game/ 2>/dev/null | head -30

echo
echo "=== vodka repo: hook system ==="
V=/mnt/c/Users/akclark/source/repos/git.vodka.build
ls "$V" 2>/dev/null | head -30
echo "--- crates ---"
ls "$V/crates" 2>/dev/null | head -30
echo "--- hooks files ---"
find "$V/crates/larp-game" -name '*hook*' 2>/dev/null | head -20

echo
echo "=== game exe size ==="
ls -la /mnt/c/gta6-staging/Game/*.exe 2>/dev/null