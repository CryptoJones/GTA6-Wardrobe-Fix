#!/bin/bash
echo "===TASK XML==="
/mnt/c/Windows/System32/schtasks.exe /Query /TN VodkaHeadless /XML 2>&1 | tr -cd '\11\12\15\40-\176' | head -45
echo ""
echo "===GAME DIR==="
ls /mnt/c/gta6-staging/Game/ 2>&1 | head -30
echo ""
echo "===vodka.exe cmdline==="
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command 'Get-CimInstance Win32_Process -Filter "Name=''vodka.exe''" | Format-List ProcessId,ExecutablePath,CommandLine' 2>&1 | tr -cd '\11\12\15\40-\176' | head -25
echo ""
echo "===DONE==="