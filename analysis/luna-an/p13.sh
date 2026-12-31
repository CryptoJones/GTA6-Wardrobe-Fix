#!/usr/bin/env bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
D=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka
S=/mnt/c/gta6-staging/Game
L=$(ls -S "$D"/logs/launcher*.log | head -1)
echo "log=$L  ($(wc -c <"$L") bytes)"
echo
echo "=== A. launcher.log: every 'network:' line ==="
grep -a -n 'network:' "$L" | head -60
echo "(count: $(grep -a -c 'network:' "$L"))"
echo
echo "=== B. launcher.log: xuser / profile / gamertag / xuid / sign / live / account ==="
grep -a -n -i -E 'xuser|gamertag|xuid|signed|sign-in|signin|account|xbox live|xbl|profile' "$L" | head -60
echo
echo "=== C. launcher.log: winhttp / ws2_32 / dns / getaddrinfo / connect ==="
grep -a -n -i -E 'winhttp|ws2_32|wsa[a-z]|getaddrinfo|gethostbyname|enetunreach|host_not_found|cannot_connect' "$L" | head -40
echo
echo "=== D. net.rs 715-760 (WinHttpConnect) ==="
awk 'NR>=715 && NR<=760 {printf "%4d| %s\n", NR, $0}' $R/crates/larp-hle/src/modules/net.rs
echo
echo "=== E. net.rs 140-215 (connect / lookup policy) ==="
awk 'NR>=140 && NR<=215 {printf "%4d| %s\n", NR, $0}' $R/crates/larp-hle/src/modules/net.rs
echo
echo "=== F. save tree: profile / xuid path segments ==="
find "$D"/data -maxdepth 6 -type d -path '*saves*' 2>/dev/null | head -30
echo
echo "=== G. xuser module: what profile does the title get? ==="
ls -la $R/crates/larp-hle/src/modules/ | head -40
echo "--- xuser.rs head ---"
awk 'NR<=90 {printf "%4d| %s\n", NR, $0}' $R/crates/larp-hle/src/modules/xuser.rs 2>/dev/null
echo
echo "=== H. strings in game exe: buck / bank / frozen ==="
grep -a -o -i -E '[ -~]{0,24}(buckme|buck ?me|bank|frozen|freeze)[ -~]{0,24}' "$S/game_scarlett_master.exe" 2>/dev/null | sort -u | head -60
echo
echo "=== I. strings in script.rpf / common.rpf: buckme ==="
for f in "$S/script.rpf" "$S/common.rpf" "$S/appdata0.rpf" "$S/resources.pri" "$S/Catalog000.bin"; do
  [ -f "$f" ] && { echo "--- $(basename "$f") ---"; grep -a -o -i -E '[ -~]{0,20}(buckme|buck)[ -~]{0,20}' "$f" | sort -u | head -20; }
done
echo
echo "=== J. data/ and pack/ tree (names only, depth 3) ==="
find "$S/data" "$S/pack" -maxdepth 3 2>/dev/null | head -80
echo
echo "=== K. launcher.log tail (last 40 lines) ==="
tail -40 "$L"
echo "=== END ==="