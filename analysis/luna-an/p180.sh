set -u
echo "=== task XML ==="
schtasks.exe /Query /TN VodkaHeadless /XML 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== bat exists? ==="
ls -la --time-style=full-iso /mnt/c/Users/akclark/vodka-headless.bat
echo "=== event log: task scheduler last events ==="
powershell.exe -NoProfile -Command "Get-WinEvent -LogName 'Microsoft-Windows-TaskScheduler/Operational' -MaxEvents 12 | Select-Object TimeCreated,Id,Message | Format-List" 2>&1 | tr -cd '\11\12\15\40-\176' | head -60
