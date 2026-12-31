import sys, glob, os, re, collections, math, struct

base = sys.argv[1]

def ent(b):
    if not b: return 0.0
    c = collections.Counter(b)
    return -sum((n/len(b))*math.log2(n/len(b)) for n in c.values())

print("=== 1. save tree (real paths) ===")
for p in sorted(glob.glob(base+"/*")):
    print("  ", p)
for p in sorted(glob.glob(base+"/*/saves/*/*")):
    print("  CTNR", p)

sarc = sorted(glob.glob(base+"/*/saves/*/*/SARC*/v*/0"))
print("=== 2. SARC payload list ===")
for p in sarc: print("  ", os.path.getsize(p), p)

print("=== 3. SARC payload deep dump (newest of each) ===")
seen = {}
for p in sarc:
    d = os.path.dirname(p)
    seen[os.path.basename(os.path.dirname(d))] = p
for name, p in sorted(seen.items()):
    b = open(p,'rb').read()
    print("--- %s  %s  size=%d" % (name, p, len(b)))
    print("    head 128:", b[:128].hex())
    print("    tail  64:", b[-64:].hex())
    # header field sweep: first 64 bytes as u32/u64
    for off in range(0, 64, 4):
        v32 = struct.unpack_from("<I", b, off)[0]
        print("      +0x%02x u32=%d (0x%x)" % (off, v32, v32))
    print("    ent=%0.3f" % ent(b[:len(b)//4 or 1]))
    # ASCII strings >=5
    strs = re.findall(rb"[\x20-\x7e]{5,}", b)
    print("    ascii>=5 count=%d  first20=%r" % (len(strs), strs[:20]))
    u16 = re.findall(rb"(?:[\x20-\x7e]\x00){5,}", b)
    print("    utf16>=5 count=%d  first20=%r" % (len(u16), [s.decode('utf-16-le',errors='replace') for s in u16[:20]]))
    # 16-byte block duplicate census (ECB detector)
    blocks = collections.Counter(b[i:i+16] for i in range(0, len(b)//16*16, 16))
    top = blocks.most_common(3)
    print("    16B blocks=%d uniq=%d  top dup=%r" % (len(b)//16, len(blocks), [(c, tb.hex()[:32]) for tb,c in top]))
    # run-length: longest zero run
    zr = max((len(m.group(0)) for m in re.finditer(rb"\x00{4,}", b)), default=0)
    print("    longest zero run=%d" % zr)

print("=== 4. v-diff SARC0000 v24 vs v25 ===")
vs = sorted(glob.glob(base+"/*/saves/*/SARC0000~*/v*/0"))
if len(vs) >= 2:
    a = open(vs[0],'rb').read(); b2 = open(vs[-1],'rb').read()
    n = min(len(a), len(b2))
    cp = 0
    while cp < n and a[cp] == b2[cp]: cp += 1
    print("    sizes %d %d  common prefix=%d" % (len(a), len(b2), cp))
    same = sum(1 for i in range(0, n, 8) if a[i:i+8] == b2[i:i+8])
    tot = len(range(0, n, 8))
    print("    sampled 8B same-offset match: %d/%d = %.3f" % (same, tot, same/tot if tot else 0))
    print("    a tail:", a[-48:].hex())
    print("    b tail:", b2[-48:].hex())
else:
    print("    only %d versions" % len(vs))

print("=== 5. Player / Settings payloads ===")
for pat in ("Player~*", "SettingsProfileSettings~*"):
    for p in sorted(glob.glob(base+"/*/saves/*/"+pat+"/v*/0"))[-1:]:
        b = open(p,'rb').read()
        print("    %s size=%d ent=%0.3f" % (p, len(b), ent(b)))
        print("      head96:", b[:96].hex())
        print("      ascii:", re.findall(rb"[\x20-\x7e]{4,}", b)[:40])
        print("      utf16:", [s.decode('utf-16-le',errors='replace') for s in re.findall(rb"(?:[\x20-\x7e]\x00){4,}", b)][:40])

print("=== 6. launcher.log network / auth / social ===")
logs = glob.glob(base+"/../../../*.log") + glob.glob(base+"/../../../**/launcher.log", recursive=True)
lp = None
for cand in sorted(set(logs)):
    if os.path.exists(cand) and "launcher" in cand: lp = cand
print("    log:", lp)
if lp and os.path.exists(lp):
    txt = open(lp, errors='replace').read()
    for kw in ["http","HTTP","rockstar","Rockstar","rgs","RGS","social","Social",
               "telemetry","Telemetry","winhttp","WinHttp","curl","Curl","CURL",
               "401","403","404","500","token","Token","auth","Auth","login","Login",
               "offline","Offline","OFFLINE","network","Network","socket","Socket",
               "dns","DNS","resolve","timeout","Timeout","TIMEOUT","retry","Retry",
               "xbox","Xbox","live","Live","LIVE","gamertag","Gamertag","xui","XUI",
               " entitlement","Entitlement","license","License","cloud","Cloud",
               "storage","Storage","quota","Quota","save","Save","SAVE",
               "unreal","Unreal","shader","Shader","crash","Crash","assert","Assert",
               "panic","Panic","abort","Abort","exception","Exception","fault","Fault"]:
        c = txt.count(kw)
        if c:
            # show first occurrence context
            i = txt.find(kw)
            line = txt[max(0, txt.rfind("\n",0,i))+1: txt.find("\n", i)]
            print("    %-14s x%-5d  %s" % (kw, c, line.strip()[:150]))

print("=== 7. ALL log files under data tree ===")
for p in sorted(glob.glob(base+"/**/*.log", recursive=True))[:40]:
    print("    %10d %s" % (os.path.getsize(p), p))

print("=== 8. data tree top-level + settings.ini ===")
for p in sorted(glob.glob(base+"/*")):
    print("    ", p)
ini = base+"/7952987A/settings.ini"
if os.path.exists(ini):
    print("    --- settings.ini ---")
    print(open(ini, errors='replace').read()[:4000])

print("=== 9. game dirs: pack / data / subdirs ===")
for d in ("/mnt/c/gta6-staging/Game/pack", "/mnt/c/gta6-staging/Game/data", "/mnt/c/gta6-staging/Launcher", "/mnt/c/gta6-staging/early_xmas"):
    if os.path.isdir(d):
        print("  DIR", d)
        for f in sorted(os.listdir(d))[:60]:
            fp = os.path.join(d,f)
            print("      %12d %s" % (os.path.getsize(fp) if os.path.isfile(fp) else -1, f))

print("=== 10. vodka repo: xgamesave / save docs ===")
for root in ("/mnt/c/Users/akclark/source/repos/git.vodka.build",):
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in ("target",".git","node_modules")]
        for f in filenames:
            fl = f.lower()
            if fl.endswith((".md",".txt")) or "save" in fl or "asav" in fl:
                fp = os.path.join(dirpath,f)
                print("    %s" % fp)
print("=== done ===")