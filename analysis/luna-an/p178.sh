set -u
echo "=== now (luna local) ==="
date
echo "=== run log mtime ==="
ls -la --time-style=full-iso /mnt/c/Users/akclark/p50-run.log
echo "=== last 3 non-networking log lines ==="
grep -v xnetworking /mnt/c/Users/akclark/p50-run.log 2>/dev/null | tail -6
echo "=== task detail ==="
schtasks.exe /Query /TN VodkaHeadless /V /FO LIST 2>&1 | tr -cd '\11\12\15\40-\176' | grep -iE 'Last Run|Last Result|Next Run|Status|Mode|Run As|Author|Logon Mode|Schedule Type|Start'
