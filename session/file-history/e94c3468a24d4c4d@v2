#!/usr/bin/env bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
F=$R/crates/larp-hle/src/modules/net.rs
echo "=== A. net.rs size / line count ==="
wc -lc "$F"
echo
echo "=== B. net.rs lines 1-120 (module doc) ==="
awk 'NR>=1 && NR<=120 {printf "%4d| %s\n", NR, $0}' "$F"
echo
echo "=== C. loopback / proxy / 127.0.0.1 / localhost mentions ==="
grep -n -i -E 'loopback|proxy|127\.0\.0\.1|localhost|\[::1\]|offline|not reachable' "$F" | head -60
echo
echo "=== D. getaddrinfo / connect / send / recv HLE exports ==="
grep -n -E 'hle_export!|pub extern "system" fn' "$F" | head -80
echo
echo "=== E. once() / warn strings in net.rs ==="
grep -n -E 'once\(|"[A-Z][a-z].*"' "$F" | grep -i -E 'once\(|warn|info|ignor|fail|refus|proxy|loopback|offline' | head -40
echo
echo "=== F. any other module that mentions loopback or a local proxy server ==="
grep -rn -i -E 'loopback|127\.0\.0\.1' $R/crates $R/apps --include='*.rs' | grep -v 'modules/net.rs' | head -40
echo
echo "=== G. env vars read by larp-hle ==="
grep -rn -E 'env::var|env!\(|LARP_[A-Z_]+' $R/crates/larp-hle/src --include='*.rs' | head -40
echo
echo "=== H. launcher-config.json ==="
D=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka
ls -la "$D" 2>/dev/null | head -30
for f in "$D"/launcher-config.json "$D"/config.json "$D"/settings.json; do
  [ -f "$f" ] && { echo "--- $f ---"; cat "$f"; echo; }
done
echo
echo "=== I. is anything listening that vodka would proxy to ==="
echo "(wsl side)"
(ss -ltnp 2>/dev/null || netstat -ltnp 2>/dev/null) | head -30
echo
echo "=== J. vodka env in the running process / launch scripts ==="
grep -rn -E 'LARP_|VODKA_|HTTP_PROXY|HTTPS_PROXY|NO_PROXY' "$D" 2>/dev/null | head -20
grep -rn -E 'LARP_|VODKA_|HTTP_PROXY|HTTPS_PROXY|NO_PROXY' /mnt/c/gta6-staging 2>/dev/null --include='*.ini' --include='*.json' --include='*.txt' --include='*.bat' --include='*.ps1' --include='*.cmd' | head -20
echo
echo "=== K. LARP_INFLATE + all LARP_ env names anywhere in repo ==="
grep -rhoE 'LARP_[A-Z0-9_]+' $R --include='*.rs' --include='*.toml' --include='*.md' --include='*.json' 2>/dev/null | sort | uniq -c | sort -rn | head -40
echo "=== END ==="