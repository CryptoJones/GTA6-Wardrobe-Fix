#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
M=$R/mods
echo "=== 1. mods dir NOW (post-restart) ==="
ls -la "$M" 2>&1
echo ""
echo "=== 2. search for the log near the game / release / home (shallow) ==="
ls -la /mnt/c/Users/akclark/*.log 2>&1 | head -20
ls -la "$R"/*.log 2>&1 | head -20
ls -la /mnt/c/gta6-staging/*.log /mnt/c/gta6-staging/Game/*.log 2>&1 | head -20
echo ""
echo "=== 3. is the DLL loaded into vodka.exe? ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command \
 'Get-Process vodka -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Modules | Where-Object { $_.ModuleName -like "*viper*" -or $_.ModuleName -like "*DiVIne*" -or $_.ModuleName -like "*charedit*" } | Select-Object ModuleName,FileVersion | Format-Table -AutoSize' 2>&1 | tr -cd '\11\12\15\40-\176' | head -25
echo ""
echo "=== 4. ALL loaded modules of vodka.exe matching .asi/.dll in mods ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command \
 'Get-Process vodka -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Modules | Select-Object -ExpandProperty FileName | Select-String -Pattern "mods|vodka.build" | Select-Object -First 30' 2>&1 | tr -cd '\11\12\15\40-\176' | head -35
echo ""
echo "=== 5. plugins dir? ==="
ls -la "$R/plugins" /mnt/c/gta6-staging/Game/plugins 2>&1 | head -20
echo ""
echo "=== 6. p50-run.log tail (vodka runtime log) ==="
tail -30 /mnt/c/Users/akclark/p50-run.log 2>&1 | cut -c1-200
echo ""
echo "=== 7. grep p50-run.log for appearance/plugin/asi/viper ==="
grep -in "appearance\|plugin\|\.asi\|viper\|mod" /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -40 | cut -c1-220
echo ""
echo "=== 8. DONE ==="