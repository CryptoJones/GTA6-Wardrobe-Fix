#!/bin/bash
echo "=== 1. find viper_appearance_menu.log / viper.log anywhere on C: ==="
find /mnt/c/Users/akclark -maxdepth 8 \( -name 'viper_appearance_menu.log' -o -name 'viper.log' \) -type f 2>/dev/null | head -20
echo "--- system32 / windows root / C root ---"
ls -la /mnt/c/viper_appearance_menu.log /mnt/c/Users/akclark/viper_appearance_menu.log \
      /mnt/c/Windows/System32/viper_appearance_menu.log /mnt/c/Windows/viper_appearance_menu.log 2>&1 | head -10
echo "--- any dir literally named 'mods' with a viper log ---"
find /mnt/c -maxdepth 6 -type d -name mods 2>/dev/null | head -20

echo ""
echo "=== 2. VodkaHeadless task definition ==="
/mnt/c/Windows/System32/schtasks.exe /Query /TN VodkaHeadless /XML 2>&1 | tr -cd '\11\12\15\40-\176' | head -60

echo ""
echo "=== 3. running vodka.exe command line + cwd owner ==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command \
  'Get-CimInstance Win32_Process -Filter "Name=\"vodka.exe\"" | Select-ProcessId,ExecutablePath,CommandLine | Format-List' 2>&1 | tr -cd '\11\12\15\40-\176' | head -30

echo ""
echo "=== 4. gta6-staging Game dir: is there a mods folder there? ==="
ls -la /mnt/c/gta6-staging/Game/ 2>&1 | head -40

echo ""
echo "=== 5. newest files modified in last 30 min under gta6-staging and target/release ==="
find /mnt/c/gta6-staging /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release -maxdepth 3 -type f -mmin -30 2>/dev/null | head -40

echo ""
echo "=== 6. DiVIne.log tail (proves DiVIne is alive and where it writes) ==="
tail -25 /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne/DiVIne.log 2>&1 | cut -c1-220

echo ""
echo "=== 7. DONE ==="