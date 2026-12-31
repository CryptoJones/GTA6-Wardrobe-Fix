# Findings — resumed DiVIne/wardrobe trace (luna, local)

Tooling: Python 3.12 + `capstone` 5.0.9 + `pefile` 2024.8.26. Copied makemake scripts
run unmodified because `C:\tmp\divine\DiVIne.asi` mirrors `/tmp/divine/DiVIne.asi`;
run capstone scripts with `py -3 -I` so the local `dis.py` does not shadow stdlib `dis`.
`analysis/local/pdata_xref.py` is the new `.pdata`-driven xref sweeper.

## Corrections to the carried-forward summary

1. **The "ten unreferenced strings" were a false negative.** `xall.py`/`deep.py` do a single
   linear capstone sweep from the start of `.text`; one desync invalidates everything after it.
   Sweeping from each of the 4,798 `.pdata` function entries finds exact `lea` refs for all of them.
   Full results: `analysis/local/pdata-xref.txt`.
2. **`.pdata` entries are RVAs from ImageBase, not from `.text`.** `IB + begin` is correct
   (`fin.py`, `xall.py`); `fnd.py` and `xcall.py` add `0x1000` to function starts and site
   addresses respectively, so their function labels/addresses need care. Call *site* addresses
   from `xcall.py` are correct (it uses `IB + 0x1000 + (p - 0x400)` for file offset `p`).
3. **`"taking a piece off"` / `"taking kinds off"` are fault-log subsystem labels, not modes.**
   `0x18003D1C0` (`0x18003D1C0..0x18003D1F8`):
   ```
   18003D1C4  mov rax, [rip+0x1b8dfd]   -> 0x1801F5FC8 (runtime game-image base)
   18003D1CB  add rax, 0x19e50c0
   18003D1D4  call rax                  ; into game_scarlett_master.exe RVA 0x19E50C0
   18003D1D6  jmp  0x18003D1F3         ; normal return
   18003D1D8  mov byte ptr [rip+0x1b7229], 1   -> 0x1801F4408 (sticky "off" flag)
   18003D1DF  lea rdx, "taking a piece off"
   18003D1E6  lea rcx, "dress: %s faulted, switched off until restart"
   18003D1ED  call 0x18010E300         ; LOG
   ```
   `0x18003D200` is the identical thunk for `"taking kinds off"`, with the same
   `0x1801F5FC8 + 0x19e50c0` indirect call.

## The removal path

- `0x18003D630..0x18003D68E` calls `0x18003D1C0` (`"taking a piece off"`) at `0x18003D67E`,
  after `0x18003D240` (availability), `0x18003D180` (ped), `0x180079890` with `r8d=4`, and
  a zero-check on a stack dword. This is the `0x18003D630` the old summary wanted investigated.
- `0x18003CC20..0x18003CC82` calls `0x18003D200` (`"taking kinds off"`) at `0x18003CC72`,
  after the same availability check, iterating a vector of 4-byte kind ids (`sar rax,2`)
  and `0x18003D180`.
- Both thunks call **into the game executable**, not into DiVIne code: the global `0x1801F5FC8`
  holds the runtime image base (log: `game image at 7FFEC2030000`) and `+0x19E50C0` is an RVA.
- `game_scarlett_master.exe` (120,181,760 bytes, ImageBase `0x140000000`, `.text` RVA `0x1000`
  size `0x5F3F966`), at RVA `0x19E50C0` → file `0x19E44C0`, is a real function that takes
  `(ecx, edx, r8d)`, calls `0x140FE83B0` / `0x144E59150`, reads `byte [rax+0x2a]` into `r8b`,
  then tail-jumps to `0x1439989B0`.
- **Consequence:** DiVIne.asi contains no code that decides the top refill. The candidate
  `DiVIne.asi` patches are the wrong layer; the behaviour lives in the game exe's clothing
  component setter (or data it reads). This matches CJ's "It has to be something inside the binary".

## Component-kind classification in DiVIne

- `0x180029AB0..0x18002ABE6` is the closet/kind registry builder. It `lea`s the `.rdata`
  pointer table at `0x180161DA0` at `0x18002A04D` and `0x18002A170`, passing it to
  `0x18002BC30` (`0x18002A065`). It also builds `heads`, `basetops`, `basebottoms`,
  `bodyuppers`, `bodylowers`, `fullbody`, `eyes`, `teeth`, `hair`, `beard`, `mustache`,
  `chin`, `chops`, `stubble`, and logs `closet: %zu pieces`.
- `0x180161D80` itself is read once via `movdqa xmm0` at `0x18000E309` (func `0x18000E010`);
  the preceding `0x180161D40` blob is `"invalid string position\0"` plus five constant doubles
  (0.25, 0.7, 1.5, 2.0, 10.0), so the table header is not closet-specific state.
- `0x180164450` `"dress: %s faulted, switched off until restart"` has 9 refs, all in the
  `0x18003C9F0..0x18003D37F` family of fault-wrapper thunks (including `Closet::dress`
  at `0x18003CB70`).

## Next

- Trace `0x1439989B0` in `game_scarlett_master.exe` and the `0x140FE83B0` / `0x144E59150`
  helpers; identify the component-clear/reapply logic that restores the last top.
- Re-run the true repro CJ asked about: the live `DiVIne.log` has grown past the 52-line marker
  (new lines at 4306–4376 s, two `Lucia - Topless` applications) but still contains no
  `going back` / `incomplete` / `taking` entries — consistent with the refill happening in
  game code rather than a DiVIne revert path.

## Continued trace (game exe) — `analysis/local/game.py`

`game.py` wraps `pefile` + capstone for `C:\gta6-staging\Game\game_scarlett_master.exe`
(`dis`, `callers`, `bytes`, `strings`, `xrefs`). Dumps: `game-1439989B0.txt`,
`game-142798B60.txt`, `game-family.txt`, `game-cloth-registry.txt`, `game-callers.txt`.

- `0x1419E50C0` (game RVA `0x19E50C0`) resolves its two handles via pool lookups
  `0x140FE83B0` (`+7`) and `0x144E59150` (`+0x12`), reads `byte [obj+0x2a]` into `r8b`,
  then tail-jumps to `0x1439989B0` with `(rcx=entity, edx=component id, r9d=arg3)`.
  Both pool lookups mask `0x3e0000 == 0x60000` and index a `u16` handle table — they are
  generic entity-handle resolvers, not clothing logic.
- `0x1439989B0..0x143998A51`: allocates a `0x14`-byte record vector (`0x144D9C140`),
  calls `0x1427A9BC0(rcx=entity+0xc8, edx=id, r8=vector)` — a collector that finds the
  pool entry whose `[+0x50]` matches the id and appends a 20-byte record — then applies the
  event with `0x142798B60(rcx=entity+8 & -16, rdx=vector)` and writes
  `byte [entity+0x3cd] = bl`. If `r9b` is set it calls `0x1439985D0`, which clears bit 0
  of `byte [record+0x4b]` for the matching id (`0x1427BFE20` lookup).
- `0x1439985D0..0x143998B20` is a family of five near-identical wrappers
  (`0x143998620`, `0x143998740`, `0x143998880`, `0x1439989B0`, `0x143998A60`), each pairing a
  different collector (`0x1427A96D0`, `0x1427A9940`, `0x1427A9AA0`, `0x1427A9BC0`,
  `0x1427A9D10`) with the same `0x142798B60` event applier. `0x142798B60` has exactly five
  direct callers, all in this family; `0x1427A9BC0` has exactly one (`0x1439989F8`).
- `0x142798B60` (`0x142798B60..0x142799217`) builds a hashed slot table (16-byte records,
  `0x50`-byte buckets, `0x570`-byte groups) from the event records, then calls
  `0x143998170`, `0x141AD8D40`, `0x1427992C0`, `0x1427783C0`. This is the game's component
  change applier; no "last worn" string or obvious revert branch has been identified in it yet.
- Relevant `.rdata` labels: `PlClthOutfit` (`0x14677A747`), `PlClthTops` (`0x14677B911`),
  `PlClthAccs` (`0x14677C8F1`), `DYNAMIC_OUTFIT_%02d` (`0x146784EC2`),
  `baseSkinTone` (`0x1467827C8`). `0x142635F3B`/`0x142635F6D` register `PlClthOutfit`,
  `0x142636036`/`0x14263606D` register `PlClthTops` — a clothing metadata registry
  (`0x1404E39D0` / `0x1404E4B00` / `0x144FC2180` hash lookups).

## Config state (verified locally, not from the compaction summaries)

- **`preset_mode = "off"` is already applied in all three viper config locations:**
  `target\release\mods\viper_appearance_menu.toml`,
  `target\release\mods\viper_appearance_menu\settings.toml`, and
  `C:\gta6-staging\Game\viper.toml` (each 26 bytes). The earlier session's claim that
  "viper has no config file" was wrong about the last path. Its "F8 → Preset & persist mode →
  Off" fix has therefore already been applied, and CJ thanked for a fix at 22:08Z.
- No `viper_appearance_menu.log` exists in `mods/`, and no `fallback_guard:` runtime lines
  appear in any local log, so viper's `S_APPLY_OUTFIT` (`0x0277_8520`) observer cannot be
  confirmed active. VODKA's crates contain no `S_APPLY_OUTFIT`/`apply_outfit` implementation.
- `replace_last` is a vehicle setting (established earlier in the session); its slot
  `0x1801F5BC8` has only registration-stub refs even under the corrected `.pdata` sweep.
  `keep_clothes`' registered flag `0x1801F2F30` is read at `0x1800320CB` inside a timed
  state-machine branch in `0x180031A40` — the only DiVIne consumer found for that key.

## Where this leaves us

The likely remaining culprits are (1) the game's `S_APPLY_OUTFIT` fallback still firing because
viper's guard/hooks never install, or (2) game-side component-slot applier logic in
`0x142798B60` and its collectors. The decisive, low-risk experiment is **mod isolation**:
launch with `viper_appearance_menu.dll` removed (backup first), repro the top removal, then
repeat with only `DiVIne.asi` removed. That distinguishes the game fallback from mod-driven
restore without any binary patch, and either result tells us which binary to patch.

## Test 1 — viper isolated (run 2026-12-30 20:42 PST)

Setup: `viper_appearance_menu.dll` (sha256 `937C52B9…7640`) moved to
`analysis/quarantine/`; relaunch via `schtasks /end /tn VodkaHeadless` + `/run` using
`C:\Users\akclark\vodka-headless.bat` (`LARP_LOG_FILE=C:\Users\akclark\p50-run.log`).
Verified isolation: `vodka.exe` (PID 30904) has `DiVIne.asi` loaded and **no viper module**,
and `p50-run.log` shows exactly one `mod loaded` line, for `DiVIne.asi`.
`DiVIne.log` restarted at `[0.00] DiVIne 2.3`, ready at `[192.63]`, 38 lines at ready.
Baseline: `analysis/local/test1-baseline.txt`. Restore script: `analysis/local/restore_viper.ps1`.

**Correction to the repro definition:** CJ does not remove a top with DiVIne — DiVIne only
switches whole outfits (F3). "Taking the top off" means switching to an outfit whose component
list leaves Lucia's top slot empty (a Jason/male outfit such as `Naked Jason 2`, `J-Swim01`,
`J-Swim02`), as opposed to `Lucia - Topless`, which is *defined* with no top (2 pieces) and
therefore works. This also invalidates any isolation arm that removes `DiVIne.asi`.

Log from the isolated run (lines 39–57): `toast: Outfit 28`; `Lucia - Topless` (2 pieces);
`Naked Jason 2` (3); `J-Swim01` (6); `J-Swim02` (7); `Already wearing J-Swim01`;
`closet: kept for the save`. **Zero** `going back` / `incomplete` / `gave way` / `taking` lines,
and every `an outfit of N, 0 didn't go on` reports zero failed pieces. So DiVIne applies the
outfits cleanly and never logs a revert.

**CJ's observation:** with viper present, switching to a Jason outfit makes Lucia go topless
briefly and then the game gives her back the last top she was wearing (the original bug).
With viper removed, she does **not** go topless at all when wearing Jason's outfits — a top is
forced immediately. So viper's `fallback_guard` is load-bearing: it blocks the game's
`S_APPLY_OUTFIT` fallback well enough for the empty top slot to appear, but not well enough to
keep it. Removing the guard makes the fallback fire earlier/stronger; it does not remove the
refill. The refill is therefore **game-side**, and DiVIne is not logging it.

Conclusion: Test 1 is conclusive without further repro. Restored the DLL on disk after the
test (hash verified); the still-running game needs a relaunch to load viper again.
The fix direction is the game's fallback/component applier, not a DiVIne config knob.

## The actual fix — viper config was silently ignored

viper's `fallback_guard` observes the game's `S_APPLY_OUTFIT` handler at RVA `0x02778520`
(`0x142778520` in `game_scarlett_master.exe`, ImageBase `0x140000000`). That handler has six
direct callers: `0x1406E8535`, `0x1419E4EC8`, `0x142797E32`, `0x1439990B1`, `0x1439991E8`,
`0x1439993C3`; the last two pass `r9d=1` through the "forced" branch at `0x142778672`.

Inspecting `viper_appearance_menu.dll` (ImageBase `0x180000000`) showed its config parser is
line-based, splitting on `=` and comparing the key to `preset_mode` (11 bytes at
`0x1800524E4`), then passing the value to `0x1800CEFDD`. That value parser accepts bare tokens
`full`, `clothing_only`, `body_only`, `off`, `on`, `no`, `true`, `false`, etc. (string blob at
`0x1801EC989`, `off` at `0x180487718`). The DLL's own writer emits `preset_mode=` + bare value.

**The three existing configs used TOML quoting: `preset_mode = "off"`.** The quoted value is
not in the accepted token list, so the setting was a silent no-op and `preset_mode` stayed at
its default `full` — the mode where viper's `Restored outfit after forced fallback` puts the
last-worn outfit (and thus the last top) back. This explains the bug while the guard was
load-bearing, and it is consistent with CJ's two observations in the isolated run.

Fix applied (2026-12-30 21:02 PST): rewrote all three config files to
```
[mod]
preset_mode=off
```
with backups in `analysis/local/backups/`. The quarantined viper DLL was restored with
`restore_viper.ps1`, and the game relaunched via `VodkaHeadless`. Awaiting a repro test:
switch Lucia to a Jason outfit and confirm she stays topless.

If this does not hold, the next step is an env-gated VODKA `callhook` patch
(`crates/larp-loader/src/callhook.rs` provides `patch_bytes` / `redirect_call` / `hook_entry`)
that NOPs the specific fallback call site to `0x142778520`, identified by instrumenting its
six callers — no 120 MB exe edit required.

## Result — config fix reverted, data fix applied

With `preset_mode=off` actually parsed, CJ reported she was **never** topless in Jason's
outfits — the same as the viper-isolation run. So `off` disables viper's anchor/guard along
with its restores; the guard is required for topless to appear at all. Reverted all three
configs from `analysis/local/backups/` to the original `preset_mode = "off"` (ignored by
viper, i.e. effective `full`), which keeps the guard active.

In that state CJ reported: **`Beach 01` made her topless, then switching to a Jason naked
outfit put a shirt back on her.** `DiVIne.log` for the run shows clean applications of
`Naked Jason 2` (3 pieces), `J-Swim02` (7), `J-Swim01` (6), `Lucia - Topless` (2),
`Robe Jason` (5), `Beach 01` (5), and `Already wearing Naked Jason 2`; every
`an outfit of N, 0 didn't go on` reports zero failed pieces. No revert lines.

**Mechanism (strongly supported):** `Lucia - Topless` and `Lucia - Robe` both contain the
explicit Lucia bare-top component `F627EE5C:864B03AE`; all Jason outfits instead carry male
components (`CCE8414E:864B03AE` = "Induction Cut (Jason)" from `locked.txt`,
`A0FB660A:864B03AE`, ...). When an outfit gives Lucia no valid female top component, her top
slot is left *empty* and the game's `S_APPLY_OUTFIT` fallback refills it with the last-worn top.
An outfit that explicitly names the bare-top component has no empty slot, so no refill — which
is exactly why the shorts-only outfit always worked.

**Fix applied (data, reversible):** appended two Lucia variants to
`mods\DiVIne\outfits.txt` (backup `analysis/local/backups/outfits.txt.bak`):
```
Lucia - Naked Jason|1|F627EE5C:864B03AE,CCE8414E:864B03AE,CA00E972:83BC550A
Lucia - Naked Jason 2|1|F627EE5C:864B03AE,A0FB660A:864B03AE,CA00E972:83BC550A,8580B9D6:44D2709F
```
DiVIne reads `outfits.txt` at boot, so a restart is needed for the new entries to appear in F3.

**Global fix still available** if CJ wants any outfit to work without data edits: an env-gated
VODKA hook instrumenting the six `S_APPLY_OUTFIT` call sites, then NOPing only the fallback
one. No 120 MB exe modification needed; `cargo build --release` rebuilds `vodka.exe` via
`analysis/luna-an/build.bat` pattern.

## "Two guards" observation — instrumented run

CJ reported that going `Beach 01` -> `Naked Jason` put a shirt back on her **twice**. The
fresh `DiVIne.log` for that run shows:
```
[313.00] closet: an outfit of 5, 0 didn't go on
[313.35] toast: Beach 01
[318.30] closet: kept for the save
[327.00] closet: an outfit of 2, 0 didn't go on
[327.36] toast: Naked Jason
[332.91] closet: kept for the save
[346.50] closet: an outfit of 5, 0 didn't go on
[349.02] toast: Already wearing Beach 01
[356.89] closet: an outfit of 3, 0 didn't go on
[357.25] toast: Naked Jason 2
```
`Already wearing Beach 01` ~19 s after `Naked Jason` means the previous outfit was still (or
again) the worn state — consistent with a **whole-outfit restore** on top of the top-slot
fallback. Two candidate actors are already identified in the binaries: the game's
`S_APPLY_OUTFIT` handler `0x142778520` (with the `r9d=1` forced path at `0x142778672`) and
viper's `fallback_guard` (`blocked sudden fallback outfit swap` + `Restored outfit after
forced fallback`). viper logs nothing to `p50-run.log` and has no log file, so `DiVIne.log`
alone cannot distinguish them.

**Instrumentation built (2026-12-30 21:38 PST):** added
`crates/larp-hle/src/outfit_fallback.rs` (env-gated), `pub mod outfit_fallback;` in
`crates/larp-hle/src/lib.rs`, a call in `apps/larp/src/run.rs`, and
`set LARP_OUTFIT_DEBUG=1` in `C:\Users\akclark\vodka-headless.bat`. Backups of all edited
files are in `analysis/local/backups/`. `cargo build --release` succeeded (10m54s); the new
`vodka.exe` contains the hook strings.

- `LARP_OUTFIT_DEBUG=1` installs `callhook::redirect_call` on all six call sites, logging
  `ret` (call site + 5) and `r9` on every `S_APPLY_OUTFIT` call.
- `LARP_OUTFIT_BLOCK=<hex rva>` NOPs one chosen call site (5 bytes) with
  `callhook::patch_bytes` instead.
- Nothing changes when neither variable is set, so the build is safe to leave in place.

Next: repeat `Beach 01` -> `Naked Jason` in the instrumented run, then read the
`outfit_fallback: S_APPLY_OUTFIT call` lines in `p50-run.log` to see which sites fire and how
often. All six hooks were confirmed installed in the 05:38:59Z run.

## FIX CONFIRMED (2026-12-30 21:58 PST)

CJ tried the three Lucia outfits in the instrumented run; all put a generic **white top** on
her. `DiVIne.log` showed the two hand-written mixed outfits each had `1 piece didn't go on`
(mixed Jason/Lucia pieces rejected), while `Lucia - Topless` applied cleanly and still got the
white top — so the refill is not caused by an empty top slot. `outfits.txt` was restored from
backup to its original 15 rows.

The decisive runtime evidence: the debug run had **12 `r9=1` forced `S_APPLY_OUTFIT` calls**,
all from site RVA `0x39993C3` (game function `0x143999290..0x1439993F0`), with **two per
outfit attempt** — one ~2-3 s before and one ~2-3 s after each application. That is the "two
guards": the game's forced fallback and viper's restore both funnel through that wrapper.

Fix: `set LARP_OUTFIT_BLOCK=39993C3` in `C:\Users\akclark\vodka-headless.bat` makes the
env-gated VODKA module NOP that one 5-byte call in memory at startup. Verified install line
`outfit_fallback: NOPed call site rva=0x39993c3`; a stale duplicate VODKA instance was
terminated so only one game writes the logs.

**Post-fix log (confirmation):**
- `p50-run.log`: 706 `S_APPLY_OUTFIT` calls, **zero `r9=1` forced calls** (692 from `0x6E8535`,
  14 from `0x19E4EC8`, all `r9=0`). Normal outfit switching still works.
- `DiVIne.log`: `[341.88] outfit of 2, 0 didn't go on` -> `[342.31] Lucia - Topless`;
  `[368.99] outfit of 5` -> `[369.86] Already wearing Beach 01`; `[392.74] outfit of 2` ->
  `[393.11] Naked Jason`. All clean, no `going back` / `incomplete` lines.
- CJ confirms the white top no longer appears.

The visual result is CJ's observation; the logs prove the mechanism is disabled (zero forced
calls) while ordinary outfit applications continue. To tidy later: remove
`LARP_OUTFIT_DEBUG=1` (keeps five observation hooks and their log lines) and relaunch, keeping
only `LARP_OUTFIT_BLOCK=39993C3`. Reverting is one line in the bat plus a relaunch.

## Source-fix experiments (DiVIne MIT source, built locally)

DiVIne's source is public at `balukaa00/DiVIne` (cloned to `analysis/divine-src`); its
`dist/DiVIne.asi` is byte-identical to the installed mod, and `build.cmd` works with the local
VS 2022 BuildTools. The test matrix is `TEST-MATRIX.md`.

- Source confirms `outfits.txt` is `Name|who|item:kind,...` where `who` is the character id
  (`1` Jason, `2` Lucia), enforced by `wearOutfit`'s `That outfit is <name>'s`.
  `Book::free` auto-appends `" 2"` on a duplicate save, so `Naked Jason 2` is CJ's second save
  of the same topless look; its item list differs slightly (3 vs 2 pieces) but both have zero
  clothing items. Conflating them corrupted earlier test runs; `an outfit of N` disambiguates.
- `keepTask` (gated by `keep_clothes`) re-applies `lost` pieces with `putOn` and removes `extra`
  pieces with `takeOff`; its comment names the game "filling the character in again from its old
  copy". `wearOutfit` also removes `extras(now)` with `dress::takeOff`.
- Two local patches were built and tested: `no_refill` removes clothing pieces the game re-added
  that were not in the last requested outfit (`g_intended`) before `dress::keep`, logging
  `closet: took N pieces the game put back`; v2 also retries `dress::keep` on failure.
  v1 fired on every switch but `dress::keep` still failed (`the look wasn't taken for the save`);
  v2 made the shirt come back then be removed again when given enough time (~4–5 s), but did not
  fix the last-worn top restore.
- **Explicit reproduction on the v2 build:** `Beach 01` -> `Naked Jason` brought the shirt back
  and she was **NOT** topless at the end of the 6 s wait (CJ confirmed). So the source fix is not
  a complete fix; keep the original `.asi` + `LARP_OUTFIT_BLOCK` NOPs as the known-good state.
