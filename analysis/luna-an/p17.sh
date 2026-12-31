#!/bin/bash
G=/mnt/c/gta6-staging/Game
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
LIVE=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A
BAK=/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A.bak-20261229

echo "=== A. how does vodka set its log level? ==="
LC_ALL=C grep -rn --include='*.rs' -E 'RUST_LOG|EnvFilter| tracing_subscriber|with_env_filter|LevelFilter' $R/crates $R/apps $R/launcher 2>/dev/null | head -40

echo
echo "=== B. Player v26 (backup tree) vs v31 (live tree) ==="
python3 -I - "$BAK" "$LIVE" <<'PY'
import sys, glob, os, struct
bak, live = sys.argv[1], sys.argv[2]
def find(root, name):
    out = []
    for f in glob.glob(root + "/saves/*/*/*/v*/0"):
        if name in f:
            out.append((int(f.split("/")[-2][1:]), f))
    out.sort()
    return out
for nm in ("Player", "SettingsProfileSettings"):
    a = find(bak, nm); b = find(live, nm)
    print(f"--- {nm}: bak {[(v,os.path.getsize(p)) for v,p in a]}  live {[(v,os.path.getsize(p)) for v,p in b]}")
    if not a or not b:
        continue
    va, pa = a[-1]; vb, pb = b[-1]
    A = open(pa,'rb').read(); B = open(pb,'rb').read()
    print(f"    comparing v{va} ({len(A)}) -> v{vb} ({len(B)})")
    n = min(len(A), len(B)); p = 0
    while p < n and A[p]==B[p]: p += 1
    s = 0
    while s < n-p and A[len(A)-1-s]==B[len(B)-1-s]: s += 1
    print(f"    common prefix={p} (0x{p:X})  common suffix={s}")
    for lbl, buf in (("OLD", A), ("NEW", B)):
        print(f"    -- {lbl} 0x170..0x200 --")
        for i in range(0x170, min(len(buf), 0x200), 16):
            ch = buf[i:i+16]
            print(f"      {i:04X}  " + " ".join(f"{x:02x}" for x in ch) + "   " + "".join(chr(x) if 32<=x<127 else "." for x in ch))
    # byte-level diff list
    diffs = [i for i in range(n) if A[i]!=B[i]]
    print(f"    differing byte count={len(diffs)}  first 64: {[hex(i) for i in diffs[:64]]}")
PY

echo
echo "=== C. ASAV display names, every version, every container ==="
python3 -I - "$BAK" "$LIVE" <<'PY'
import sys, glob, os, struct
for root in sys.argv[1:]:
    print(f"## {root}")
    for f in sorted(glob.glob(root + "/saves/*/*/*/v*/0")):
        b = open(f,'rb').read()
        ver = f.split("/")[-2]
        cont = f.split("/")[-3]
        disp = b[0x28:0x128]
        # utf16 until NUL
        s = ""
        for i in range(0, len(disp)-1, 2):
            c = struct.unpack_from("<H", disp, i)[0]
            if c == 0: break
            s += chr(c) if 32 <= c < 127 else "?"
        print(f"  {cont:40s} {ver:5s} size={len(b):8d} stored={struct.unpack_from('<I',b,0x18)[0]:8d} logical={struct.unpack_from('<I',b,0x1C)[0]:8d} name={s!r}")
PY

echo
echo "=== D. exe: buckme / buck-me / phone-app name variants ==="
LC_ALL=C grep -a -o -i -E '[ -~]{0,16}(buck ?me|buckme|buck_me)[ -~]{0,16}' $G/game_scarlett_master.exe | sort -u | head -40
echo "--- (count) ---"
LC_ALL=C grep -a -c -i 'buckme' $G/game_scarlett_master.exe

echo
echo "=== E. exe: strings around the found BANK/BUCK hits, wider ==="
LC_ALL=C grep -a -o -E '[ -~]{6,}' $G/game_scarlett_master.exe | LC_ALL=C grep -i -E 'buck|ur bucks|bucks' | sort -u | head -60

echo
echo "=== F. ttdb_ui.ttpf: context bytes around 'BUCK' and 'URBUCKS' ==="
LC_ALL=C grep -a -b -o 'URBUcKS' $G/data/ttdb/ui/ttdb_ui.ttpf | head -5
LC_ALL=C grep -a -b -o 'JBaNk'    $G/data/ttdb/ui/ttdb_ui.ttpf | head -5
echo "--- hexdump around first URBUcKS ---"
OFF=$(LC_ALL=C grep -a -b -o 'URBUcKS' $G/data/ttdb/ui/ttdb_ui.ttpf | head -1 | cut -d: -f1)
echo "offset=$OFF"
if [ -n "$OFF" ]; then
  START=$(( OFF - 256 )); [ $START -lt 0 ] && START=0
  dd if=$G/data/ttdb/ui/ttdb_ui.ttpf bs=1 skip=$START count=640 2>/dev/null | od -A d -t x1z | head -50
fi

echo
echo "=== G. xstore.rs FULL ==="
cat -n $R/crates/larp-hle/src/modules/xstore.rs

echo
echo "=== H. xnetworking.rs FULL ==="
cat -n $R/crates/larp-hle/src/modules/xnetworking.rs

echo
echo "=== I. mod.rs FULL (module registry) ==="
cat -n $R/crates/larp-hle/src/modules/mod.rs

echo
echo "=== J. xgameruntime.rs FULL ==="
cat -n $R/crates/larp-hle/src/modules/xgameruntime.rs

echo
echo "=== K. any HLE module that serves a URL / http / rest / cloud ==="
LC_ALL=C grep -rn --include='*.rs' -i -E 'https?://|rest\.|cloud|endpoint|api\.' $R/crates/larp-hle/src 2>/dev/null | head -40

echo
echo "=== L. save tree full listing (all files, all versions) ==="
find $LIVE $BAK -type f 2>/dev/null | sort | while read -r f; do
  printf "%10d  %s\n" "$(stat -c %s "$f")" "$f"
done

echo
echo "=== M. does the game write anything named buck/bank in the data dir? ==="
find /mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka -type f 2>/dev/null | LC_ALL=C grep -i -E 'buck|bank|store|purchase' | head -20

echo "=== END ==="