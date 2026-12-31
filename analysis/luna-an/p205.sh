#!/bin/bash
set -u
E=/mnt/c/gta6-staging/Game/game_scarlett_master.exe
S=/tmp/exe_strings.txt

echo "=== validate: does the exe contain VODKA's _q name table? ==="
strings -a "$E" > "$S" 2>/dev/null
wc -l "$S"
for n in archetype_drawable_q frame_settings_apply_display_q tex_mip_request_eligible_q gctx_kick_q; do
  printf '%-40s %s\n' "$n" "$(grep -cxF "$n" "$S")"
done

echo
echo "=== names ending in _q, total ==="
grep -cE '_q$' "$S"

echo
echo "=== _q names matching ped / cloth / outfit / wardrobe / component / drawable / variant ==="
grep -E '_q$' "$S" | grep -iE 'ped|cloth|outfit|wardrobe|component|drawable|variant|torso|appear|dress|custom' | sort -u | head -120

echo
echo "=== any string (not just _q) matching outfit/clothing/wardrobe ==="
grep -iE 'outfit|clothing|wardrobe|changing.?room|dress' "$S" | sort -u | head -60

echo
echo "=== component-ish bare words ==="
grep -ixE 'torso|top|tops|upper|upperbody|jacket|shirt|undershirt|chest' "$S" | sort -u | head -40
echo "(end)"

echo
echo "=== gta6-staging/Game listing ==="
ls -la /mnt/c/gta6-staging/Game/ 2>&1 | head -40 | tr -cd '\11\12\15\40-\176'

echo
echo "=== is vodka still running / when did it start ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'
date