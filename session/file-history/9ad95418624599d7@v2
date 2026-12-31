#!/bin/bash
# p19: back up the two patch targets, dump exact patch regions, probe build toolchain.
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build
HLE=$REPO/crates/larp-hle/src/modules

echo "=== A backups (idempotent) ==="
for f in net.rs xnetworking.rs xstore.rs; do
  if [ -f "$HLE/$f.bak" ]; then
    echo "$f.bak already exists ($(wc -c < "$HLE/$f.bak") bytes)"
  else
    cp -p "$HLE/$f" "$HLE/$f.bak" && echo "$f backed up -> $f.bak"
  fi
done
ls -l "$HLE"/net.rs* "$HLE"/xnetworking.rs* 2>&1

echo
echo "=== B net.rs 125-215 (loopback_name + resolvable) ==="
sed -n '125,215p' "$HLE/net.rs"

echo
echo "=== C net.rs 700-760 (WinHttpConnect guard) ==="
sed -n '700,760p' "$HLE/net.rs"

echo
echo "=== D xnetworking.rs 25-170 ==="
sed -n '25,170p' "$HLE/xnetworking.rs"

echo
echo "=== E does net.rs do REAL socket io? ==="
grep -n 'std::net\|TcpStream\|UdpSocket\|to_socket_addrs\|fn connect\|getaddrinfo\|DnsQuery\|fn send\|fn recv' "$HLE/net.rs" | head -60

echo
echo "=== F how is the log level set? ==="
grep -rn 'RUST_LOG\|EnvFilter\|with_env_filter\|LARP_LOG' "$REPO/apps" "$REPO/launcher" 2>/dev/null | head -40

echo
echo "=== G toolchain: WSL side ==="
which cargo rustc 2>&1
cargo --version 2>&1
rustc --version 2>&1

echo
echo "=== H toolchain: Windows side ==="
/mnt/c/Users/akclark/.cargo/bin/rustc.exe --version 2>&1
/mnt/c/Users/akclark/.cargo/bin/cargo.exe --version 2>&1

echo
echo "=== I existing target dir ==="
ls -la "$REPO/target/release/" 2>&1 | head -25
du -sh "$REPO/target" 2>&1

echo
echo "=== J Cargo.lock / vendored deps present? (offline build possible?) ==="
ls -l "$REPO/Cargo.lock" 2>&1
ls -d "$REPO"/vendor 2>&1
ls -d ~/.cargo/registry 2>&1 && du -sh ~/.cargo/registry 2>&1

echo
echo "=== K any .cargo/config that pins a registry/offline? ==="
cat "$REPO/.cargo/config.toml" 2>&1
cat "$REPO/.cargo/config" 2>&1

echo END