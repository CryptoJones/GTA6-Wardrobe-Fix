D=/tmp/divine_strings.txt
E=/mnt/c/gta6-staging/Game/game_scarlett_master.exe
echo "=== divine strings present? ==="
ls -la /tmp/divine_strings.txt 2>&1
echo "=== DiVIne menu / action strings ==="
grep -inE 'save|preset|outfit|naked|topless|keep|apply|wardrobe|closet|F3|menu' "$D" 2>/dev/null | head -80
echo "=== DiVIne strings containing 'an outfit of' ==="
grep -inE "an outfit of|didn't go on|going back|incomplete" "$D" 2>/dev/null | head -20
echo "=== exe offsets for the two clothing strings ==="
strings -a -t x "$E" 2>/dev/null | grep -aE 'DYNAMIC_OUTFIT|PlClthOutfit|Clth' | head -20
echo "=== exe: broader RAGE-ish clothing identifiers ==="
strings -a "$E" 2>/dev/null | grep -aE 'Clth|Component|Drawable|Variation|PedCloth|Outfit' | sort -u | head -60
echo "=== names of the 4 overlapping hashes in locked.txt ==="
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
for h in 00663C84 9232927D A66D06E4 CCE8414E; do
  echo "--- $h ---"
  grep -in "$h" "$M"/locked.txt
done
echo "=== locked.txt section headers ==="
grep -nE '^[A-Za-z].*\([0-9]+\)$' "$M"/locked.txt | head -40
