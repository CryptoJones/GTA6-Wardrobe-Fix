#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
S=/mnt/c/Windows/System32
echo "=== restore mods (ruled out as culprit) ==="
if [ -d $R/mods.off ]; then mv $R/mods.off $R/mods && echo "mods.off -> mods"; fi
ls -d $R/mods* 2>&1 | clean
echo
echo "=== run PrintWindow capture test ==="
$S/schtasks.exe /End /TN VodkaEnter10 2>&1 | clean
sleep 2
$S/schtasks.exe /Create /TN VodkaEnter10 /TR C:\\Users\\akclark\\enter10.bat /SC ONCE /ST 23:59 /F 2>&1 | clean
$S/schtasks.exe /Run /TN VodkaEnter10 2>&1 | clean
sleep 25
cat /mnt/c/Users/akclark/enter10.out 2>/dev/null | clean | cut -c1-200
