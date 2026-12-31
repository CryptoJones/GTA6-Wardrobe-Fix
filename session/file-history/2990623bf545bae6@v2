#!/bin/bash
A="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"
D="$A/data"
S="/mnt/c/gta6-staging"
R="/mnt/c/Users/akclark/source/repos/git.vodka.build"
OUT=/mnt/c/Users/akclark/p8.out
exec > "$OUT" 2>&1

echo "=== 1. settings.ini (all 260 options) ==="
cat "$D/7952987A/settings.ini" 2>/dev/null

echo ""
echo "=== 2. every file directly under data/7952987A (not saves) ==="
find "$D/7952987A" -maxdepth 2 -not -path '*/saves/*' -printf '%10s  %p\n' 2>/dev/null | sort -k2

echo ""
echo "=== 3. storage dir ==="
du -sh "$D/7952987A/storage" 2>/dev/null
find "$D/7952987A/storage" -maxdepth 3 -printf '%10s  %p\n' 2>/dev/null | head -60

echo ""
echo "=== 4. any .log anywhere under appdata (size+mtime) ==="
find "$A" -name '*.log' -printf '%10s  %TY-%Tm-%Td %TH:%TM  %p\n' 2>/dev/null | sort -rn | head -30

echo ""
echo "=== 5. config-ish files in staging root + Game (top 2 levels) ==="
find "$S" -maxdepth 2 -type f \( -name '*.ini' -o -name '*.json' -o -name '*.cfg' -o -name '*.txt' -o -name '*.log' -o -name '*.toml' -o -name '*.yaml' \) -printf '%10s  %p\n' 2>/dev/null | head -60

echo ""
echo "=== 6. vodka repo: http client HLE module files ==="
grep -rl 'libhttpclient\|httpclient\|HttpHandle\|web_request' "$R" --include='*.rs' 2>/dev/null | head -20

echo ""
echo "=== 7. vodka repo: what the http HLE does with a request (grep for stub/ok/empty) ==="
for f in $(grep -rl 'libhttpclient' "$R" --include='*.rs' 2>/dev/null | head -3); do
  echo "--- $f ---"
  wc -l "$f"
  grep -nE 'fn |stub|unimplemented|todo|return Ok|empty|404|200|localhost|127\.0\.0\.1|reqwest|ureq' "$f" | head -60
done

echo ""
echo "=== 8. vodka repo: 'script guard' implementation ==="
grep -rn 'script guard\|script_guard' "$R" --include='*.rs' 2>/dev/null | head -20

echo ""
echo "=== 9. vodka repo: ASAV / xgamesave / save container code ==="
grep -rln 'ASAV\|xgamesave\|XGameSave\|xgame_save' "$R" --include='*.rs' 2>/dev/null | head -20

echo ""
echo "=== 10. running processes ==="
ps aux 2>/dev/null | grep -iE 'vodka|game_scarlett' | grep -v grep

echo ""
echo "=== 11. save dir mtimes (is it still writing?) ==="
find "$D" -path '*/saves/*' -name 0 -printf '%TY-%Tm-%Td %TH:%TM:%TS  %10s  %p\n' 2>/dev/null | sort

echo ""
echo "=== 12. current time ==="
date -u +%FT%TZ