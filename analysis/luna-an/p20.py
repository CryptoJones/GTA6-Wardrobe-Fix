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

ONLINE_FN = '''
/// Whether the host's network carries the title's traffic. On by default;
/// `LARP_NET=0` restores the cable-less console this module was written as.
fn online() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        let setting = std::env::var("LARP_NET").ok();
        let on = setting.as_deref().map(|s| s != "0").unwrap_or(true);
        tracing::info!(
            net = on,
            setting = setting.as_deref().unwrap_or("unset"),
            "net: the title may reach the host network"
        );
        on
    })
}
'''

net_subs = [
    # 1. define online() right after loopback_name()
    ('''/// `localhost` or a loopback literal (bracketed IPv6 too).
fn loopback_name(name: &str) -> bool {
    let bare = name.trim_start_matches('[').trim_end_matches(']');
    bare.eq_ignore_ascii_case("localhost") || bare.parse().is_ok_and(loopback)
}
''',
     '''/// `localhost` or a loopback literal (bracketed IPv6 too).
fn loopback_name(name: &str) -> bool {
    let bare = name.trim_start_matches('[').trim_end_matches(']');
    bare.eq_ignore_ascii_case("localhost") || bare.parse().is_ok_and(loopback)
}
''' + ONLINE_FN),

    # 2. reachable(): a non-loopback sockaddr is reachable when the host is live
    ('        Some(a) if loopback(a.ip()) => true,\n',
     '        Some(a) if loopback(a.ip()) || online() => true,\n'),

    # 3. reachable_name(): connecting to a named host is allowed when live
    ('        Some(name) if !loopback_name(&name) => {\n',
     '        Some(name) if !loopback_name(&name) && online() => {\n'),

    # 4. resolvable(): a name needs DNS only when the cable is out
    ('''            if !(name.is_empty()
                || name.eq_ignore_ascii_case("localhost")
                || name.parse::<IpAddr>().is_ok()) =>
''',
     '''            if !online()
                && !(name.is_empty()
                    || name.eq_ignore_ascii_case("localhost")
                    || name.parse::<IpAddr>().is_ok()) =>
'''),

    # 5. reverse_resolvable()
    ('        Some(ip) if loopback(ip) => true,\n',
     '        Some(ip) if loopback(ip) || online() => true,\n'),

    # 6. WinHttpConnect(): the one door to a server
    ('''    if let Some(name) = wide(server)
        && !loopback_name(&name)
    {
''',
     '''    if let Some(name) = wide(server)
        && !loopback_name(&name)
        && online()
    {
'''),
]

xn_old = '''/// No security information can exist offline, so no certificate passes.
extern "system" fn verify_certificate(
    _: This,
    _request: *mut c_void,
    _info: *const c_void,
) -> HRESULT {
    UNREACHABLE
}
'''

xn_new = '''/// Whether the host's network is live: on by default, `LARP_NET=0` restores
/// the cable-less console. With a live host the title's own TLS can validate
/// the certificate, so it passes; offline there is no security information
/// and no certificate passes.
fn online() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        let setting = std::env::var("LARP_NET").ok();
        let on = setting.as_deref().map(|s| s != "0").unwrap_or(true);
        tracing::info!(
            net = on,
            setting = setting.as_deref().unwrap_or("unset"),
            "networking: the title may reach the host network"
        );
        on
    })
}

extern "system" fn verify_certificate(
    _: This,
    _request: *mut c_void,
    _info: *const c_void,
) -> HRESULT {
    if online() {
        0 // S_OK: the host validates the certificate itself.
    } else {
        UNREACHABLE
    }
}
'''

patch("net.rs", net_subs)
patch("xnetworking.rs", [(xn_old, xn_new)])
print("PATCH OK")