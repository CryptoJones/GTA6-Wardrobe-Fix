#!/bin/bash
# Confirm the staged sources carry the new logs, and that the built binary has them.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
MOD=$REPO/crates/larp-hle/src/modules

echo "=== A. source patches present ==="
printf 'xnet security_info log : '; grep -ac 'security information' $MOD/xnetworking.rs
printf 'net  hostname log      : '; grep -ac 'looked up a name' $MOD/net.rs

echo "=== B. build result ==="
tail -25 /mnt/c/Users/akclark/build.out 2>/dev/null | tr -d '\r'

echo "=== C. new strings in the shipped binary ==="
BIN=$REPO/target/release/vodka.exe
DEPS=$REPO/target/release/deps/vodka.exe
for f in "$DEPS" "$BIN"; do
  echo "--- $f"
  ls -l "$f" 2>/dev/null | tr -s ' '
  printf '  security information : '; grep -ac 'security information' "$f" 2>/dev/null
  printf '  looked up a name     : '; grep -ac 'looked up a name' "$f" 2>/dev/null
  printf '  connectivity hint    : '; grep -ac 'connectivity hint reported' "$f" 2>/dev/null
  printf '  may reach the host   : '; grep -ac 'may reach the host network' "$f" 2>/dev/null
done

echo "=== D. vodka running? ==="
tasklist /FO CSV /NH 2>/dev/null | grep -i vodka | tr -d '\r'
echo "(end)"