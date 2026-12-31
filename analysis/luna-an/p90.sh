#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
S=/mnt/c/Windows/System32
echo "=== bindings accepted? (mnk line + any parse complaint) ==="
grep -a 'gameinput::mnk' $L | head -3 | clean | cut -c1-230
grep -aiE 'binding.*(invalid|unknown|warn|ignor|fail)|unknown key' $L | head -5 | clean | cut -c1-200
echo "--- net lines ---"
grep -a 'net=true' $L | head -2 | clean | cut -c1-160

echo
echo "=== run the held-Enter injection ==="
$S/schtasks.exe /End /TN VodkaEnter8 2>&1 | clean
sleep 2
$S/schtasks.exe /Run /TN VodkaEnter8 2>&1 | clean
sleep 55
cat /mnt/c/Users/akclark/enter8.out 2>/dev/null | clean | cut -c1-200
