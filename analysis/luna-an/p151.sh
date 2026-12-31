#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
G=/mnt/c/gta6-staging/Game
M=$R/mods
D=$M/viper_appearance_menu.dll

echo "=== 0. mods dir listing ==="
ls -la "$M" 2>&1 | head -30
echo "--- .store.toml / .disabled ---"
ls -la "$M/.store.toml" "$M/.disabled" 2>&1 | head -20

echo ""
echo "=== 1. does the DLL contain the config KEYS at all? ==="
strings -a "$D" > /tmp/vs.txt 2>/dev/null
echo "strings lines: $(wc -l < /tmp/vs.txt)"
for s in preset_mode clothing_only body_only 'preset_1' 'preset_2' 'keys' 'mod' 'viper_appearance_menu.toml' 'keep_anchor_accessory' 'anchor'; do
  c=$(grep -o -- "$s" /tmp/vs.txt 2>/dev/null | wc -l | tr -d ' ')
  echo "  [$s] -> $c"
done

echo ""
echo "=== 2. strings context: preset_mode / preset_ ==="
grep -n -- "preset_mode" /tmp/vs.txt | head -5
echo "---"
grep -n -- "preset_1" /tmp/vs.txt | head -5
echo "--- toml-ish lines ---"
grep -n -- "\.toml\|\[mod\]\|\[keys\]" /tmp/vs.txt | head -20

echo ""
echo "=== 3. is the DLL actually LOADED in the vodka process? ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command 'Get-Process vodka -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ("PID " + $_.Id); $_.Modules | Where-Object { $_.ModuleName -match "viper|DiVIne|dinput|xinput|version" } | ForEach-Object { Write-Output ("  MOD " + $_.ModuleName + "  " + $_.FileName) } }' 2>&1 | tr -cd '\11\12\15\40-\176' | head -30

echo ""
echo "=== 4. all non-Microsoft modules of vodka ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command 'Get-Process vodka -ErrorAction SilentlyContinue | ForEach-Object { $_.Modules | Where-Object { $_.FileName -notmatch "Windows\\System32|Windows\\SysWOW64" } | ForEach-Object { Write-Output ("  " + $_.FileName) } }' 2>&1 | tr -cd '\11\12\15\40-\176' | head -40

echo ""
echo "=== 5. Game dir: any viper config/log? ==="
ls -la "$G" 2>&1 | head -40

echo ""
echo "=== 6. DiVIne outfits.txt ==="
wc -c "$M/DiVIne/outfits.txt" 2>&1
head -c 3000 "$M/DiVIne/outfits.txt" 2>&1 | tr -cd '\11\12\15\40-\176'
echo ""
echo "--- locked.txt head ---"
head -c 800 "$M/DiVIne/locked.txt" 2>&1 | tr -cd '\11\12\15\40-\176'

echo ""
echo "=== 7. DiVIne.asi: keep_clothes / rest_save / outfit strings ==="
strings -a -n 5 "$M/DiVIne.asi" > /tmp/dv.txt 2>/dev/null
echo "strings lines: $(wc -l < /tmp/dv.txt)"
grep -n -- "keep_clothes\|rest_save\|outfit\|topless\|no_top\|shirt" /tmp/dv.txt | head -40

echo ""
echo "=== 8. current viper_appearance_menu.toml ==="
ls -la "$M/viper_appearance_menu.toml" 2>&1
cat -A "$M/viper_appearance_menu.toml" 2>&1

echo ""
echo "=== DONE ==="