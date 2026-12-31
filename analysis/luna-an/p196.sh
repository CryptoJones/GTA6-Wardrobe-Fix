#!/bin/bash
set -u
D='/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne'
echo "=== before ==="
ls -l "$D/DiVIne.ini"
grep -n 'keep_clothes' "$D/DiVIne.ini"
cp -p "$D/DiVIne.ini" "$D/DiVIne.ini.bak-20261230"
sed -i 's/^keep_clothes=.*/keep_clothes=0/' "$D/DiVIne.ini"
echo "=== after ==="
grep -n 'keep_clothes' "$D/DiVIne.ini"
ls -l "$D/"
echo "=== kill vodka ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
taskkill.exe /F /IM vodka.exe 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 3
echo "=== relaunch detached ==="
powershell.exe -NoProfile -Command "Start-Process -FilePath 'C:\Users\akclark\vodka-headless.bat' -WindowStyle Normal" 2>&1 | tr -cd '\11\12\15\40-\176'
sleep 20
echo "=== running? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'