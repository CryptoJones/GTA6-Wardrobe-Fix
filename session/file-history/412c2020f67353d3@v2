#!/bin/bash
set -u
echo "=== sessions ==="
qwinsta.exe 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== any vodka/game process ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'
tasklist.exe /FI "IMAGENAME eq game_scarlett_master.exe" /FO CSV 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== recent app crashes / errors (last 60 min) ==="
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='Application'; StartTime=(Get-Date).AddHours(-1)} -ErrorAction SilentlyContinue | Select-Object -First 25 TimeCreated,Id,ProviderName,LevelDisplayName,Message | Format-List" 2>&1 | tr -cd '\11\12\15\40-\176' | head -80
echo "=== launch log if any ==="
ls -l --time-style=full-iso /mnt/c/Users/akclark/vodka-launch.log 2>&1
tail -n 20 /mnt/c/Users/akclark/vodka-launch.log 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== bat contents ==="
cat -A /mnt/c/Users/akclark/vodka-headless.bat 2>&1 | head -30