set -u
cd /mnt/c/Users/akclark
echo "=== run bat directly, capture output, 20s ==="
timeout 20 cmd.exe /c 'C:\Users\akclark\vodka-headless.bat' > /mnt/c/Users/akclark/p181-out.txt 2>&1
echo "exit=$?"
echo "=== captured output ==="
tr -cd '\11\12\15\40-\176' < /mnt/c/Users/akclark/p181-out.txt | head -40
echo "=== vodka now? ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== log mtime ==="
ls -la --time-style=full-iso /mnt/c/Users/akclark/p50-run.log
