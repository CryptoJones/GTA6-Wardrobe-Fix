#!/bin/bash
S=/mnt/c/gta6-staging/Game
D=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka
echo "=== MicrosoftGame.Config ==="
cat $S/MicrosoftGame.Config 2>/dev/null
echo
echo "=== appxmanifest.xml ==="
cat $S/appxmanifest.xml 2>/dev/null
echo
echo "=== bindings.ini ==="
cat $S/bindings.ini 2>/dev/null | head -40
echo
echo "=== launcher.log: network / http / online lines ==="
L=$(ls -S $D/logs/launcher*.log 2>/dev/null | head -1); echo "log=$L"
grep -a -n -i -E 'curl|winhttp|winsock|ws2_32|socket|dns|resolve|online|offline|network|internet|http' "$L" 2>/dev/null | head -60
echo
echo "=== vodka repo: curl / xcurl / winhttp ==="
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
grep -rn -i -E 'xcurl|libhttpclient|winhttp|winsock' $R/crates $R/apps --include='*.rs' 2>/dev/null | head -40
echo
echo "=== title dll bind summary from launcher.log ==="
grep -a -n -E 'bound |missing' "$L" 2>/dev/null | head -40
