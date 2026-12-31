import difflib, sys, pathlib

HLE = pathlib.Path("/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules")

def patch(fname, subs):
    p = HLE / fname
    src = p.read_text()
    orig = src
    for i, (old, new) in enumerate(subs, 1):
        n = src.count(old)
        if n != 1:
            print(f"!! {fname} sub#{i}: found {n} occurrences (expected 1) -- ABORT")
            sys.exit(1)
        src = src.replace(old, new)
    p.write_text(src)
    print(f"=== {fname}: {len(subs)} substitutions applied, "
          f"{len(orig)} -> {len(src)} bytes ===")
    for line in difflib.unified_diff(orig.splitlines(), src.splitlines(),
                                     fromfile=f"a/{fname}", tofile=f"b/{fname}",
                                     lineterm="", n=3):
        print(line)
    print()

# The connectivity hint is what the title reads to decide whether it is worth
# attempting anything at all. Leaving it at the cable-less answer would keep
# the UI frozen even with the certificate gate lifted, so it reports a real
# network when online(). The level is read from the environment on every call
# so a wrong guess can be corrected without rebuilding.
HINT_FN = '''
/// The connectivity hint reported while online: best level, no cost, the
/// wired interface, no data-limit flags. `LARP_NET_LEVEL` overrides the level
/// so a value the title reads differently can be tried without a rebuild.
fn online_hint() -> ConnectivityHint {
    let level = std::env::var("LARP_NET_LEVEL")
        .ok()
        .and_then(|s| s.trim().parse::<u32>().ok())
        .unwrap_or(0);
    ConnectivityHint {
        level,
        cost: 0,
        interface_type: 1,
        initialized: true,
        approaching_data_limit: false,
        over_data_limit: false,
        roaming: false,
    }
}
'''

OLD_HINT_FN = '''extern "system" fn connectivity_hint(_: This, out: *mut ConnectivityHint) -> HRESULT {
    put(out, OFFLINE)
}'''

NEW_HINT_FN = HINT_FN + '''
extern "system" fn connectivity_hint(_: This, out: *mut ConnectivityHint) -> HRESULT {
    let hint = if online() { online_hint() } else { OFFLINE };
    tracing::info!(?hint, "networking: connectivity hint reported to the title");
    put(out, hint)
}'''

patch("xnetworking.rs", [(OLD_HINT_FN, NEW_HINT_FN)])
print("PATCH2 OK")