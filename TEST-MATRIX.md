# 🧪 Outfit Fix — Testing Matrix (v2 build)

**Build:** patched `DiVIne.asi` (source `no_refill`), NO VODKA NOPs, observation hooks only.
**Before row 1:** wait for `toast: DiVIne is ready. Press F3`.

## The three rules

1. Use the **exact names** below from **F3 → Saved Outfits**. No hotkeys, no in-game wardrobe.
2. After each switch, **wait 6 seconds** before deciding. The fix fires ~4–5 s late
   (`closet: took N pieces the game put back`) — judging early makes it look broken.
3. For each row, tell me three things: **Default?** (intermediate outfit appeared),
   **Shirt?** (a shirt/top came back), **Gone?** (it went away again / she ends topless).
   If unsure, just describe it in words — the grid is for consistency, not a test.
4. Each row now has a **Setup** column. Do the setup first, wait 6 s, then do the test step.
   If the setup itself misbehaves, tell me and we record that too.

### Current state (update as we go)

**After row 6: visually nude with Jason's hair.** The `Beach 01` applications errored / ended
nude, and the last logged toast is `Naked Jason`. **A toast name is not a state** — it is only the
item list DiVIne tried to apply. For this matrix the **visual state is the truth**; never assume
"we are on outfit X" from a toast or log line.

In the Setup column, `→ Some Outfit` means **"select that entry from F3 → Saved Outfits and wait
6 s"**, not "the current state is that outfit". If the setup errors or ends in a different look,
report it and continue the row from whatever visual state actually results.

### Reliable reset to a topless baseline

Apply `Naked Jason` **twice** (wait 6 s after each). CJ found this reliably reaches a clean nude
state, even when the game has put a white top back on. Use it whenever a row's start state is
wrong.

### What those three words mean

| Word | Meaning | What it looks like |
| --- | --- | --- |
| **Default?** | A whole outfit you did NOT pick flashes on her, usually right after the switch | Dark jeans/cargo pants **and** a white top appear together (the "intermediate default outfit") |
| **Shirt?** | A top appears on her, on its own, without a full outfit | White top, or the previous/swimsuit top, put back on her — the **last-worn top** restore (can fire several times; write `yes x3`) |
| **Gone?** | Final state after the 6 s: the unwanted clothes are off again and **stay** off | She ends topless; "puts the shirt back on her and then removes it again" |

Common combinations:

| Report | Reading |
| --- | --- |
| `no / no / no` | Perfect: clean switch, topless the whole time |
| `yes / yes / yes` | Default outfit flashed, top came back, then both were removed — ends topless |
| `yes / yes / no` | Default outfit appeared and the top stayed — broken |
| `no / yes / no` | Top came back with no default outfit and stayed — the last-worn restore |

`Gone?` is about the **final** state at 6 s, not the brief flashes in between.
Only the 6-second wait is a hard rule: **only `Default? = yes` when both top and pants appear
together**; a shirt alone is `Default? = no, Shirt? = yes`.

## Name cheat-sheet (so we never mix them up again)

| Exact name | Log line before the toast | What it is |
| --- | --- | --- |
| `Naked Jason` | `closet: an outfit of 2` | 2 pieces, Jason, topless |
| `Naked Jason 2` | `closet: an outfit of 3` | 3 pieces, Jason, topless (auto-named duplicate save) |
| `Lucia - Topless` | `closet: an outfit of 2` | 2 pieces, tagged Jason, topless |
| `Beach 01` | `closet: an outfit of 5` | 5 pieces, Jason, topless |
| `J-Swim01` | `closet: an outfit of 6` | 6 pieces, top but no pants |
| `J-Swim02` | `closet: an outfit of 7` | 7 pieces, has a top |

## The grid

| # | 🔧 Setup (do first, wait 6 s) | 1️⃣ Then do exactly this | 2️⃣ Wait | 3️⃣ Report: Default? / Shirt? / Gone? | Log marker I check |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | fresh boot → `Beach 01` | → `Naked Jason` | 6 s | ☐ ☐ ☐ | `took N pieces`, `kept for the save` |
| 2 | be topless (else reset: `Naked Jason` ×2) | → `Lucia - Topless` | 6 s | ☐ ☐ ☐ | `took N pieces` |
| 3 | → `Naked Jason` (from anywhere) | → `Naked Jason 2` | 6 s | ☐ ☐ ☐ | `an outfit of 3` |
| 4 | → `Naked Jason 2` (from anywhere) | → `Lucia - Topless` | 6 s | ☐ ☐ ☐ | `took N pieces` |
| 5 | → `Lucia - Topless` (from anywhere) | → `Beach 01` | 6 s | ☐ ☐ ☐ | `kept for the save` |
| 6 | → `J-Swim02` (from anywhere) | → `Naked Jason` | 6 s | ☐ ☐ ☐ | `r9=1` forced calls |
| 7 | → `Beach 01` (from anywhere) | → `Naked Jason` → `J-Swim02` → `Lucia - Topless` | 6 s after **each** | ☐ ☐ ☐ (each) | all of the above |
| 8 | → `J-Swim01` (from anywhere) | → `Naked Jason` (top, no pants) | 6 s | ☐ ☐ ☐ | `took N pieces` |
| 9 | → `Naked Jason` (as Jason) | **leave the house** | 6 s | ☐ ☐ ☐ | `rest_save` path |
| 10 | → `Lucia - Topless` (as Lucia) | **leave the house** | 6 s | ☐ ☐ ☐ | `rest_save` path |

**How to report:** just send `1: no/yes/yes`, `2: yes/yes/yes`, etc. — I'll fill the rest from
`DiVIne.log` and `p50-run.log`.

**If anything looks catastrophic:** say `stop` and I restore the original
`DiVIne.asi` from `analysis/local/backups/DiVIne.asi.bak-original` and relaunch.

## Results (fill as we go)

| # | Result | Notes |
| :--- | :--- | :--- |
| 1 | **BROKEN — replicated** | `Beach 01` → `Naked Jason`: the shirt came back and she was **NOT** topless at the end of the 6 s wait. Last-worn top restore reproduced on the v2 source-fix build; CJ explicitly confirmed. `DiVIne.log` shows `Beach 01` (`an outfit of 5`), `took 3 pieces the game put back`, `kept for the save`, but no `Naked Jason` toast in this run, so that second selection did not register through F3 → Saved Outfits. |
| 2 | **SKIPPED (invalid start)** | Lucia was not topless after row 1, so the "while topless" precondition was not met. Correctly skipped rather than recorded as a fail. |
| 2b (core case, valid) | **`yes / yes / yes` — ends topless** | From the clean nude state (Naked Jason applied twice) → `Lucia - Topless`: grey pants + white top appeared, she went naked, the top came back, then she went naked again and **stayed** that way. `DiVIne.log`: `[709.21] an outfit of 2` → `[709.57] Lucia - Topless` → `[713.75] took 1 pieces the game put back` (patch fires 4.2 s later) → 3× `the look wasn't taken for the save`. No new `r9=1` forced calls in that window, so this restore came through a non-forced path. |
| 3 setup | **`yes / yes / yes` — ends topless** | `Lucia - Topless` → `Naked Jason` (row 3's setup): same four-step sequence — default grey pants + white top, naked, top back, naked again and stays that way. `DiVIne.log`: `[877.69] an outfit of 2` → `[878.04] Naked Jason` → `[882.15] took 1 pieces the game put back` → 3× `the look wasn't taken for the save`. |
| 3 | **`yes / yes / yes` — ends topless** | `Naked Jason` → `Naked Jason 2`: default outfit, naked, top back, naked again. **No `Already wearing ...` toast**, as expected: `wearOutfit` only says that when both `extras(was)` and `missing(was)` are empty, and `Naked Jason 2` has 3 pieces vs `Naked Jason`'s 2. `DiVIne.log`: `[929.88] an outfit of 3` → `[930.19] Naked Jason 2` → `[934.36] took 2 pieces the game put back` → 3× `the look wasn't taken for the save`. |
| 4 | **`yes / yes / yes` — ends topless, hair kept** | `Naked Jason 2` → `Lucia - Topless`: default outfit, naked, **hair changed**, top back, then removed — ends topless with the nice hair. The hair change is expected: `wearOutfit` applies missing hair/beard pieces separately via `putOn` (`// hair and beards, mostly`), and `Lucia - Topless` defines `F627EE5C` "Shoulder Length Swept Back". Our patch only removes `g_clothing` kinds, so hair survives. `DiVIne.log`: `[1036.11] an outfit of 2` → `[1036.44] Lucia - Topless` → `[1040.65] took 1 pieces the game put back` → 3× `the look wasn't taken for the save`. |
| 5 | **`yes / yes / yes` — ends topless (correct!)** | `Lucia - Topless` → `Beach 01`: Jason's shorts + white top appeared, top came back, then she went completely naked again. **Not an error/corner case**: `Beach 01` has 5 pieces but **zero clothing items** (hair, watch, hair colour, etc.), so visually nude IS that outfit. `DiVIne.log`: `[1173.56] an outfit of 5, 0 didn't go on` → `[1173.88] toast: Beach 01` → `[1178.28] took 2 pieces the game put back` → `[1179.96] kept for the save`. No `incomplete` / `going back` / `doesn't fit` lines, so `wearOutfit`'s `wholeBody` revert never fired. `dress::keep` **succeeded** here for the first time in this run; two `r9=1` forced calls bracketed the switch. |
| 5b (Beach 01 again) | **`yes / yes / yes` — ends naked, different visual order** | From the naked state, applying `Beach 01` **again** did NOT say `Already wearing Beach 01`; DiVIne ran a full re-application, so `extras(was)`/`missing(was)` were non-empty (the game had injected pieces again). CJ saw "Beach 01 → just naked" with **no visible white shirt step**, unlike row 5 — same signature, different order of operations. `DiVIne.log`: `[1583.79] an outfit of 5, 0 didn't go on` → `[1584.11] toast: Beach 01` → `[1588.35] took 2 pieces the game put back` → `[1590.03] kept for the save`. Two `r9=1` forced calls at 09:20:11 / 09:20:21 bracket it, matching row 5's counts. |
| 6 setup (→ `J-Swim02`) | **`yes / yes / no` — ends wearing ONLY a top** | Swimsuit top + default bottoms appeared, bottoms removed (top only), completely naked, then the top came back **again** and stayed. `DiVIne.log`: `[1674.29] an outfit of 7, 0 didn't go on` → `[1674.65] toast: J-Swim02` → `[1678.85] took 5 pieces the game put back` → `[1680.43] kept for the save`. No `incomplete`/`going back` lines. The late top (after our cleanup) is the remaining game-side last-worn restore firing **after** `keepTask` finishes — the thing the `0x39993C3` NOP killed. Combining the v2 source fix with that NOP is the logical next experiment. Hair changed but "J's beard" remained: `8580B9D6:44D2709F` appears in 9 of 15 outfits (incl. `Beach 01`, `Naked Jason 2`) and is not in DiVIne's catalog; `wearOutfit` applies such missing items through `putOn` (source: `// hair and beards, mostly`), so the beard is carried by the outfit definitions, not by our patch. |
| 6 | **`no / yes / yes` — ends naked** | `J-Swim02` → `Naked Jason`: only default **pants** appeared (orange top stayed) → naked → orange top came back → naked again. `DiVIne.log`: `[2160.82] an outfit of 2` → `[2161.20] Naked Jason` → `[2165.51] took 6 pieces the game put back` → 3× `the look wasn't taken for the save` (no `kept for the save`). ~480 s gap since the previous outfit event, so the game had time to inject several pieces. The late top from row 6's setup did **not** persist — another outfit application cleared it, which supports combining the source fix with the `0x39993C3` NOP to kill the late forced restore. |
| 8 setup (→ `J-Swim01`) | **`yes / yes / no` — ends with hair + only her top (partial notes)** | From the nude state → `J-Swim01`. CJ: "default outfit, changed her hair and put her bathing suit on, then completely naked with a **shaved head**, then her hair and only her top are on" — many steps, not all recorded. A top is **intended** by `J-Swim01` (documented as the "top but no pants" outfit), so this is not a broken end state. `DiVIne.log`: `[2567.38] an outfit of 6, 0 didn't go on` → `[2567.74] toast: J-Swim01` → `[2572.15] took 3 pieces the game put back` → `[2573.83] kept for the save`. **No new `r9=1` forced calls** after t=2162.3, so this flicker ran entirely through non-forced paths. The shaved-head step fits `wearOutfit` rebuilding the look then applying missing hair pieces via `putOn` (`// hair and beards, mostly`). |
| 8 | **`yes / yes / yes` — ends naked, DIFFERENT intermediate outfit** | `J-Swim01` → `Naked Jason`: Jason's hair + **blue jeans + black top** appeared (a different intermediate look from earlier grey/white tops and cargo pants), then naked, then just the black top, then naked again. `DiVIne.log`: `[2876.08] an outfit of 2` → `[2876.41] Naked Jason` → `[2880.74] took 3 pieces the game put back` → 3× `the look wasn't taken for the save`. **No new `r9=1` forced calls** after t=2162.3. The intermediate look varying by history (grey/white/black tops, cargo/blue jeans) supports it being the game's last-worn / saved outfit, not one hardcoded default. |
| 7 setup (→ `Beach 01`) | **`yes / yes / yes` — ends naked with J's beard + hair** | From the nude/shaved-head state → `Beach 01`: default outfit, then only her pants changed to Beach 01's pants, then Beach 01's full hair + top + bottom, then naked again with Jason's beard and hair. `DiVIne.log`: `[3065.64] an outfit of 5, 0 didn't go on` → `[3065.98] toast: Beach 01` → `[3070.48] took 2 pieces the game put back` → `[3072.28] kept for the save` — the same signature as rows 5/5b despite a much more elaborate visual sequence. **Row 7's chain has NOT started yet**; this is only the setup step. |
| 7 step 1 (`Naked Jason`) | **`yes / yes / yes` — ends naked with J's beard + hair** | Faster this time: default outfit → naked → white shirt with **no beard or hair** → back to naked with Jason's beard and hair. `DiVIne.log`: `[3209.80] an outfit of 2` → `[3210.18] Naked Jason` → `[3214.20] took 3 pieces the game put back` → 3× `the look wasn't taken for the save`. |
| 7 step 2 (`J-Swim02`) | **`yes / yes / no` — ends with just the orange top** | Fast: default outfit → default pants + orange top → naked → just the orange top again. `DiVIne.log`: `[3307.02] an outfit of 7` → `[3307.36] J-Swim02` → `[3311.43] took 3 pieces the game put back` → `[3313.14] kept for the save`. Same late-top-after-`keepTask` pattern as row 6 setup. |
| 7 step 3 (`Lucia - Topless`) | **`no / yes / yes` — ends naked; hair + necklace shifted** | Added **grey shorts** (never seen before) → naked → orange top only → back to naked. CJ could not track the hair/necklace changes. `DiVIne.log`: `[3400.72] an outfit of 2` → `[3401.11] Lucia - Topless` → `[3405.63] took 4 pieces the game put back` → 3× `the look wasn't taken for the save`. Hair/accessory shifts fit `putOn` applying missing hair/accessory pieces separately. **Row 7 complete.** |
| 10 (apartment exit, as **Lucia**) | **default outfit appeared on exit** | CJ used **noclip** to leave the apartment, but confirms the elevator/balcony hotspots were broken **before** our work — noclip is the pre-existing baseline, not a confound we introduced. Possible debugger-induced lag remains an uncertainty. `DiVIne.log` shows **no new `toast` or `an outfit of N` lines** after `[3407.03]` (only `fitness:` lines to `[3492.77]`), and **no new `r9=1` forced calls** after t=3300. So this outfit change came from a path outside the `S_APPLY_OUTFIT` call-site instrumentation — consistent with a game-side scene-transition / `rest_save` restore, i.e. the original "leaving the house puts the last outfit back" report. Whether the outfit stayed still needs confirming. **Row 9 (as Jason) remains untested.** |
| 9 (as **Jason**) | **CONFIRMED — a different outfit appeared as soon as he was out of the apartment** | Replication of CJ's original report, with confounds: door hotkeys not working, noclip used, and a suit applied/naked again beforehand to test the door. `DiVIne.log`: `[4433.62] Business 01` (suit) -> `[4466.40] Naked Jason` -> `[4485.35] Naked Jason` again, each with `took N pieces`; **no new toast or `an outfit of N` lines after `[4490.23]`**, only `fitness:` lines to `[4621.97]`. **No new `r9=1` forced calls** after t=4155.1. So, like row 10, the exit-time outfit change came from outside our `S_APPLY_OUTFIT` instrumentation: a game-side scene-transition / `rest_save` restore, not the forced path. **Matrix complete (rows 1-10).** |

**Row 8 final-state correction (CJ):** she is **NOT** wearing Jason's hair at the end — she has
the **shaved head from her own topless outfit**. So `Naked Jason`'s hairstyle item (`CCE8414E`
"Induction Cut") did not land; the previous hair state persisted. This decisively refutes the
earlier "it works because she has Jason's hair in Naked Jason" hypothesis: this chain ended
topless **without** Jason's hair. Hair pieces are applied separately via `putOn` and
`dress::keyFor` is model-dependent, so a cross-model hairstyle can fail to take.

**Row 5 detail (CJ):** she was in **just the shorts, no shirt** before the game put the white
shirt back on. So the "default outfit" is not one atomic flash — the game fills the empty
clothing **slots one at a time** (pants first, then top), which is why it looks like a default
outfit appearing and then a separate top restore. The `took 2 pieces the game put back` line
matches exactly those two injected items (shorts + white top), and the two `r9=1` forced calls
at 09:13:21 / 09:13:31 bracket the sequence.

**Emerging pattern:** from a clean topless baseline, switching between topless outfits on this
v2 build shows the same four-step flicker but **ends topless**. The one chain that ends with the
shirt still on is the early `loaded → Beach 01 → Naked Jason` chain (row 1). History matters.

### Observation before row 3

### Game wardrobe outfits (row 9/10 recovery)

While recovering the morph state, CJ changed Jason's outfit; the log recorded
`[4152.58] toast: Outfit 23` and `[4161.01] toast: Outfit 60` — game wardrobe outfit toasts
with no `an outfit of N` line, i.e. not DiVIne saved-outfit applications. Earlier CJ guessed
the intermediate look was "outfit 23 minus the hair and necklace"; the game exe's
`DYNAMIC_OUTFIT_%02d` string and DiVIne's `Outfit Slot N` catalog entries corroborate that the
game has its own numbered outfit slots. So the intermediate looks are plausibly these game
wardrobe outfits being applied/restored on transitions, not one hardcoded default.

Also logged in that window: `[4017.78] an outfit of 2` -> `[4020.12] Already wearing Naked Jason`
-> `[4023.77] took 3 pieces` -> 3x `wasn't taken for the save`, and
`[4036.55] toast: Switch to Jason or Lucia first` (the `morph.cpp:47` guard).

### Framerate / observation caveat

CJ: in debugging mode with very low framerate, even applying the real `Naked Jason` outfit
visibly shows the four-step sequence (default outfit -> naked -> shirt back -> naked again).
So the sequence is plausibly **always present but normally too fast to see**; slow framerate
just makes each step visible. That explains why the visual "order of operations" seemed to
differ between runs while the log counts (`took N pieces`, `r9=1` calls) stayed stable. The
`LARP_OUTFIT_DEBUG=1` observation hooks logging every `S_APPLY_OUTFIT` call may contribute to
the slowdown. Last logged outfit in this window: `[4212.27] Naked Jason 2` with
`[4216.91] took 4 pieces the game put back` and 3x `wasn't taken for the save`.

`Naked Jason` → `Naked Jason` (same outfit applied again) produced **no "Already wearing" toast**
and went from the white-shirt (non-topless) state to **completely nude**. So re-applying the same
outfit reaches a clean topless state that `loaded → Beach 01 → Naked Jason` did not. CJ's
conclusion: the hook chain for `loaded → Beach 01 → Naked Jason` differs from the
`Naked Jason → Naked Jason` chain. `DiVIne.log` currently shows one `Naked Jason` toast at
`[559.70]` (`an outfit of 2`), `took 3 pieces the game put back`, and 3× `the look wasn't taken
for the save` (v2 retries). Row 3 starts from this now-topless state.

Do **not** abort the run because of row 1 — continue down the matrix.

### Forced-call timing (`r9=1`, seconds relative to `DiVIne.log` t=0)

Early boot: `154.9, 169.8, 176.4, 193.1, 258.9, 266.8, 272.9`. Then:

| Forced calls | Bracketing toast | End state |
| --- | --- | --- |
| `556.1, 560.5` | `Naked Jason` (559.70) | nude |
| `1168.4, 1178.4` | `Beach 01` (1173.88) | nude |
| `1578.9, 1588.5` | `Beach 01` (1584.11) | nude |
| `1666.5, 1673.7, 1678.9` | `J-Swim02` (1674.65) | **top only** (3 calls) |
| `2157.4, 2162.3` | `Naked Jason` (2161.20) | nude |

Chains with two forced calls end topless; the one chain with three ended with a top. Successes
include outfits with Jason-model hair (`Naked Jason`, `CCE8414E`) and Lucia-model hair
(`Lucia - Topless`, `F627EE5C`), so the hair's model association does not separate wins from
losses — the forced path does. It still matters for *which* pieces land (`dress::makeKey` is
model-dependent), which explains cross-model "looks funny" effects like J's beard on Lucia.
