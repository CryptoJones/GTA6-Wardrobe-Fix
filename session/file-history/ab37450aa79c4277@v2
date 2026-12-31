import sys, glob, os, re, struct

base = sys.argv[1]
out = []
def P(*a):
    s = " ".join(str(x) for x in a)
    out.append(s)

P("=== save tree ===")
for p in sorted(glob.glob(base+"/*/saves/*/*")):
    P("  CTNR", p)
sarc = sorted(glob.glob(base+"/*/saves/*/*/SARC*/v*/0"))
for p in sarc: P("  SARC", os.path.getsize(p), p)

P("=== launcher.log network/auth ===")
lp = None
for cand in sorted(glob.glob(base+"/**/launcher*.log", recursive=True)):
    lp = cand
P("  log:", lp)
if lp:
    txt = open(lp, errors='replace').read()
    kws = ["http","rockstar","Rockstar","social","telemetry","winhttp","WinHttp",
           "curl","401","403","404","token","Auth","login","offline","Offline",
           "network","socket","dns","Timeout","timeout","retry","xui","XUI",
           "entitlement","license","cloud","quota","save","Save","shader","crash",
           "assert","panic","abort","exception","fault","WARN","fail"]
    for kw in kws:
        c = txt.count(kw)
        if c:
            i = txt.find(kw)
            line = txt[max(0, txt.rfind("\n",0,i))+1: txt.find("\n", i)]
            P("    %-12s x%-6d %s" % (kw, c, line.strip()[:160]))
    P("  --- last 40 lines ---")
    for L in txt.strip().split("\n")[-40:]:
        P("    |", L.strip()[:200])

P("=== data tree ===")
for p in sorted(glob.glob(base+"/*")): P("  ", p)
for p in sorted(glob.glob(base+"/*/settings.ini")):
    P("  --- %s ---" % p)
    P(open(p, errors='replace').read()[:3000])

open("/mnt/c/Users/akclark/probe4.out","w").write("\n".join(out)+"\n")
print("WROTE", len(out), "lines")