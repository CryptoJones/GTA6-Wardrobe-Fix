#!/bin/bash
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
G=/mnt/c/gta6-staging/Game

echo "=== A. does luna have outbound internet AT ALL? (the decisive question) ==="
echo "--- from WSL ---"
getent hosts rockstargames.com 2>&1 | head -3
curl -sS -o /dev/null -w 'http_code=%{http_code} connect=%{time_connect}s total=%{time_total}s\n' --max-time 12 https://www.rockstargames.com/ 2>&1 | head -3
curl -sS -o /dev/null -w 'http_code=%{http_code}\n' --max-time 12 https://prod.cloud.rockstargames.com/ 2>&1 | head -3
echo "--- default route ---"
ip route 2>&1 | head -5

echo
echo "=== B. rust toolchain on the Windows box (can we rebuild vodka?) ==="
for c in cargo rustc; do
  cmd.exe /C "where $c" 2>&1 | head -2
done
ls -d $R/target/release 2>&1 | head -2
ls $R/target/release/*.exe 2>&1 | head -10
echo "--- repo HEAD / dirty? ---"
git -C $R log --oneline -3 2>&1 | head -5
git -C $R status --porcelain 2>&1 | head -20
echo "--- Cargo.toml workspace members ---"
sed -n '1,60p' $R/Cargo.toml 2>&1

echo
echo "=== C. every place net.rs / xnetworking.rs decide 'offline' (patch sites) ==="
grep -n 'loopback_name\|ERROR_WINHTTP_CANNOT_CONNECT\|WSAENETUNREACH\|WSAHOST_NOT_FOUND\|UNREACHABLE' $R/crates/larp-hle/src/modules/net.rs | head -40
echo "--- xnetworking verify_certificate + security_info ---"
grep -n 'verify_certificate\|security_info\|UNREACHABLE\|OFFLINE' $R/crates/larp-hle/src/modules/xnetworking.rs | head -30

echo
echo "=== D. is there an env var that already lets the title out? ==="
grep -rn --include='*.rs' -E 'LARP_[A-Z_]+' $R/crates/larp-hle/src/modules/net.rs $R/crates/larp-hle/src/modules/xnetworking.rs $R/crates/larp-hle/src/modules/xstore.rs 2>/dev/null | head -20
echo "--- repo-wide LARP_ inventory (p12 section K, redone here) ---"
grep -rhoE 'LARP_[A-Z0-9_]+' $R/crates $R/apps $R/launcher 2>/dev/null | sort -u

echo
echo "=== E. SARC payload: magic-byte scan for embedded compression ==="
python3 -I - <<'PY'
import glob, struct, zlib, lzma
base="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/saves/0009000000000001/00000000-0000-0000-0000-00007952987a"
MAGIC = {
    b"\x1f\x8b": "gzip",
    b"\x42\x5a\x68": "bzip2",
    b"\xb5\x2f\xfd": "zstd(old)",
    b"\x28\xb5\x2f\xfd": "zstd",
    b"\x04\x22\x4d\x18": "lz4",
    b"\x5d\x00\x00": "lzma",
}
for f in sorted(glob.glob(base + "/*/v*/0")):
    b = open(f,'rb').read()
    cont = f.split("/")[-3]; ver = f.split("/")[-2]
    off = struct.unpack_from("<I", b, 0x14)[0]
    stored = struct.unpack_from("<I", b, 0x18)[0]
    logical = struct.unpack_from("<I", b, 0x1C)[0]
    payload = b[off:]
    print(f"--- {cont} {ver}: payload@0x{off:X} len={len(payload)} stored={stored} logical={logical}")
    print(f"    payload head 64: " + " ".join(f"{x:02x}" for x in payload[:64]))
    print(f"    payload ascii : " + "".join(chr(x) if 32<=x<127 else "." for x in payload[:64]))
    # entropy of first 4096
    import math, collections
    head = payload[:4096]
    c = collections.Counter(head); n = len(head)
    ent = -sum(v/n*math.log2(v/n) for v in c.values())
    print(f"    entropy(first4096)={ent:.3f}")
    hits = collections.Counter()
    samples = {}
    for i in range(len(payload)-4):
        for m, name in MAGIC.items():
            if payload[i:i+len(m)] == m:
                hits[name] += 1
                if name not in samples:
                    samples[name] = i
    print(f"    magic hits: {dict(hits)}  first offsets: { {k:hex(v) for k,v in samples.items()} }")
    # try zlib at every 78 xx hit
    zhits = []
    for i in range(len(payload)-2):
        if payload[i] == 0x78 and payload[i+1] in (0x01,0x9c,0xda,0x5e,0x20,0x3c,0x75,0xbb):
            for wb in (-15, 15, 47):
                try:
                    d = zlib.decompressobj(wb)
                    out = d.decompress(payload[i:i+65536])
                    if len(out) > 64:
                        zhits.append((i, wb, len(out)))
                        break
                except Exception:
                    pass
    print(f"    zlib-decodable at {len(zhits)} offsets: {[(hex(i),wb,n) for i,wb,n in zhits[:10]]}")
    # byte histogram of payload start to see if it is a table
    print(f"    distinct byte values in payload: {len(set(payload))}")
PY

echo
echo "=== F. the 4-byte 'blobs' file and the manifest — what do they say? ==="
for f in $(find /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/saves -type f \( -name blobs -o -name manifest \) 2>/dev/null | sort); do
  echo "--- $f ($(stat -c %s "$f") bytes) ---"
  od -A d -t x1z "$f" | head -8
done

echo
echo "=== G. LARP_OWNED: how does vodka grant content? ==="
grep -rn --include='*.rs' -B3 -A12 'LARP_OWNED' $R/crates $R/apps 2>/dev/null | head -60

echo "=== END ==="