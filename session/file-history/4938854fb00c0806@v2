import sys, glob, os, struct, json, re

base = sys.argv[1]
out = open("/mnt/c/Users/akclark/probe8.out", "w")
def P(*a):
    s = " ".join(str(x) for x in a)
    out.write(s + "\n"); out.flush()

def rd(p):
    with open(p, "rb") as f: return f.read()

# discover every container version
cont = {}
for f in glob.glob(base + "/*/saves/*/*/*/v*/0"):
    parts = f.split("/")
    ver = int(parts[-2][1:])          # 'v31' -> 31
    cname = parts[-3]                  # 'Player~333dc56d...'
    cont.setdefault(cname, []).append((ver, f))
for k in cont: cont[k].sort()

P("=== A. ALL CONTAINERS (name, #versions, newest v, newest size) ===")
for k in sorted(cont):
    vs = cont[k]
    p = vs[-1][1]
    P("  %-50s n=%-4d newest=v%-5d size=%d" % (k, len(vs), vs[-1][0], os.path.getsize(p)))
P("")

def find(frag):
    for k in cont:
        if frag in k: return cont[k][-1][1], cont[k]
    return None, []

def hexdump(b, start=0, width=16, limit=None):
    n = len(b) if limit is None else min(len(b), limit)
    for i in range(start, n, width):
        chunk = b[i:i+width]
        hx = " ".join("%02x" % c for c in chunk)
        asc = "".join(chr(c) if 32 <= c < 127 else "." for c in chunk)
        P("  %08x  %-48s  |%s|" % (i, hx, asc))

# ---- 1. Player ASAV, full ----
p, vs = find("Player~")
if p:
    b = rd(p)
    P("=== 1. PLAYER ASAV  %s  (%d bytes, %d versions) ===" % (os.path.basename(os.path.dirname(p)), len(b), len(vs)))
    P("  versions: %s" % [v for v, _ in vs])
    P("  header u32s:")
    for i in range(0, min(0x60, len(b)), 4):
        P("    +0x%03x = %d (0x%08x)" % (i, struct.unpack_from("<I", b, i)[0], struct.unpack_from("<I", b, i)[0]))
    P("  full hex:")
    hexdump(b)
    P("  --- printable runs >= 4 ---")
    for m in re.finditer(rb"[\x20-\x7e]{4,}", b):
        P("    @%06x %r" % (m.start(), m.group().decode("latin1")))
    P("  --- utf16le runs >= 3 ---")
    for m in re.finditer(rb"(?:[\x20-\x7e]\x00){3,}", b):
        P("    @%06x %r" % (m.start(), m.group().decode("utf-16-le")))
    P("")

# ---- 2. SettingsProfileSettings, full ----
p, vs = find("SettingsProfileSettings~")
if p:
    b = rd(p)
    P("=== 2. SETTINGSPROFILESETTINGS  (%d bytes, %d versions) ===" % (len(b), len(vs)))
    P("  header u32s 0x00-0x40:")
    for i in range(0, min(0x40, len(b)), 4):
        P("    +0x%03x = %d" % (i, struct.unpack_from("<I", b, i)[0]))
    body = b[0x28:]
    P("  body as text (best effort):")
    try:
        P(body.decode("utf-8", "replace"))
    except Exception as e:
        P("  decode err %s" % e)
    P("")

# ---- 3. SARC0015 newest: header + compression verdict ----
p, vs = find("SARC0015~")
if p:
    b = rd(p)
    P("=== 3. SARC0015  %s  size=%d  versions=%s ===" % (os.path.basename(os.path.dirname(p)), len(b), [v for v,_ in vs]))
    P("  header u32s 0x00-0x80:")
    for i in range(0, 0x80, 4):
        P("    +0x%03x = %d (0x%08x)" % (i, struct.unpack_from("<I", b, i)[0], struct.unpack_from("<I", b, i)[0]))
    P("  hex 0x000-0x200:")
    hexdump(b, 0, 16, 0x200)
    # find payload start: first offset where a plausible payload begins
    P("  --- index file '1' for this container ---")
    d = os.path.dirname(p)
    for fn in sorted(os.listdir(d)):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp):
            P("    %s  %d bytes" % (fn, os.path.getsize(fp)))
    idx = os.path.join(d, "1")
    if os.path.exists(idx):
        ib = rd(idx)
        P("    index hex 0x00-0x60:")
        hexdump(ib, 0, 16, 0x60)
        P("    index u32s:")
        for i in range(0, min(0x40, len(ib)), 4):
            P("      +0x%03x = %d" % (i, struct.unpack_from("<I", ib, i)[0]))
        P("    index utf16 tail: %r" % ib[0x28:].decode("utf-16-le", "replace"))
    P("")
    # version diff: compare newest vs previous for identical blocks
    if len(vs) >= 2:
        a = rd(vs[-2][1]); c = b
        P("  --- version diff v%d(%d) vs v%d(%d) ---" % (vs[-2][0], len(a), vs[-1][0], len(c)))
        n = min(len(a), len(c))
        cp = 0
        while cp < n and a[cp] == c[cp]: cp += 1
        P("    common prefix = %d bytes" % cp)
        cs = 0
        while cs < n - cp and a[n-1-cs] == c[n-1-cs]: cs += 1
        P("    common suffix = %d bytes" % cs)
        blk = 16
        tot = same = 0
        for i in range(0, n - blk, blk):
            tot += 1
            if a[i:i+blk] == c[i:i+blk]: same += 1
        P("    identical 16B blocks: %d/%d (%.1f%%)" % (same, tot, 100.0*same/max(tot,1)))

P("")

# ---- 4. small readable files ----
APP = "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka"
FILES = [
    APP + "/data/7952987A/crashes.log",
    APP + "/data/7952987A/storage/settings/settings.xml",
    APP + "/data/7952987A/game-window.json",
    APP + "/data/7952987A/vram-observed.json",
]
for f in FILES:
    if os.path.exists(f):
        P("=== 4. %s (%d bytes) ===" % (f, os.path.getsize(f)))
        try: P(rd(f).decode("utf-8", "replace"))
        except Exception as e: P("  err %s" % e)
        P("")

# ---- 5. crash logs in temp ----
td = APP + "/data/7952987A/temp"
if os.path.isdir(td):
    for fn in sorted(os.listdir(td)):
        if fn.endswith(".crash.log"):
            fp = os.path.join(td, fn)
            P("=== 5. %s (%d bytes) ===" % (fn, os.path.getsize(fp)))
            try: P(rd(fp).decode("utf-8", "replace"))
            except Exception as e: P("  err %s" % e)
            P("")

# ---- 6. staging pipeline + telesto logs ----
ST = "/mnt/c/gta6-staging"
for fn in ["pipeline.log","pipeline2.log","pipeline3.log","pipeline4.log","pipeline5.log","pipeline6.log"]:
    fp = os.path.join(ST, fn)
    if os.path.exists(fp):
        P("=== 6. %s ===" % fn)
        try: P(rd(fp).decode("utf-8", "replace"))
        except Exception as e: P("  err %s" % e)
        P("")
for fn in ["telesto-recopy-files.txt"]:
    fp = os.path.join(ST, fn)
    if os.path.exists(fp):
        P("=== 6b. %s ===" % fn)
        try: P(rd(fp).decode("utf-8", "replace"))
        except Exception as e: P("  err %s" % e)
        P("")

out.close()
print("done")