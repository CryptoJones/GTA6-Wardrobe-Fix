#!/bin/bash
# p15: hunt for the buckme / bank app in the localization tables + HLE online modules
G=/mnt/c/gta6-staging/Game
R=/mnt/c/Users/akclark/source/repos/git.vodka.build

echo "=== A. ttdb/ui: sizes ==="
ls -la $G/data/ttdb/ui/ 2>&1

echo
echo "=== B. ttdb_ui.ttpf + platform.ttpf: strings for buck/bank/frozen/money ==="
for f in $G/data/ttdb/ui/*.ttpf; do
  echo "--- $f ---"
  LC_ALL=C grep -a -o -i -E '[ -~]{0,24}(buck|bank|frozen|freeze|money|cash|deposit|withdraw|transfer|account)[ -~]{0,24}' "$f" 2>&1 | head -60
done

echo
echo "=== C. all ttdb: any 'buck' at all ==="
LC_ALL=C grep -a -r -l -i 'buck' $G/data/ttdb/ 2>&1 | head -20

echo
echo "=== D. exe: 'buck' case-insensitive, wider net ==="
LC_ALL=C grep -a -o -i -E '[ -~]{0,20}buck[ -~]{0,20}' $G/game_scarlett_master.exe 2>&1 | sort -u | head -40

echo
echo "=== E. exe: any 'Maeve|Fleeca|Debonair|Lifeinvader|Bank' ==="
LC_ALL=C grep -a -o -i -E '[ -~]{0,24}(maeve|fleeca|debonair|lifeinvader|banx|megafood)[ -~]{0,24}' $G/game_scarlett_master.exe 2>&1 | sort -u | head -40

echo
echo "=== F. xnetworking.rs (full) ==="
cat -n $R/crates/larp-hle/src/modules/xnetworking.rs 2>&1

echo
echo "=== G. xstore.rs head 80 ==="
sed -n '1,80p' $R/crates/larp-hle/src/modules/xstore.rs 2>&1

echo
echo "=== H. xg.rs head 60 ==="
sed -n '1,60p' $R/crates/larp-hle/src/modules/xg.rs 2>&1

echo
echo "=== I. xgameruntime.rs: any 'online|presence|service' ==="
LC_ALL=C grep -n -i -E 'online|presence|service|network' $R/crates/larp-hle/src/modules/xgameruntime.rs 2>&1 | head -30

echo
echo "=== J. mod.rs (module registry) ==="
cat -n $R/crates/larp-hle/src/modules/mod.rs 2>&1

echo
echo "=== K. save blob listing (v dirs, all files) ==="
find "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/saves" -type f 2>&1 | head -60
echo "--- sizes ---"
find "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/saves" -type f -exec ls -la {} \; 2>&1 | head -60

echo
echo "=== L. any 'buck' anywhere under data/ (VODKA data dir) ==="
LC_ALL=C grep -a -r -l -i 'buck' "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data" 2>&1 | head -20

echo
echo "=== END ==="