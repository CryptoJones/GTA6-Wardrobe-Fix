# Research: `S_APPLY_OUTFIT` (0x02778520) call sites, forced branch, and last-worn outfit restores

Clean-room reverse engineering notes for build `1.0.2.1`, offered as research rather than a
feature request. No game binaries or game data are included here; only RVAs, native ids, log
line names and call counts.

## Setup

DiVIne 2.3 with `viper_appearance_menu.dll` under VODKA 0.9.2. Goal: understand why applying a
saved outfit with no top makes the game put the last-worn top back on Lucia. Findings come from
disassembly plus an env-gated runtime hook (VODKA `callhook::redirect_call` / `patch_bytes`) that
logged every `S_APPLY_OUTFIT` call with its return address and `r9`.

## Verified map

- The handler is at RVA `0x02778520` (`0x142778520..0x142778931`, ImageBase `0x140000000`).
  viper's `fallback_guard` names it as native `0x0277_8520 (S_APPLY_OUTFIT)`.
- Exactly six direct `call rel32` sites (RVA → enclosing `.pdata` function):

  | Call site | Function |
  | --- | --- |
  | `0x006E8535` | `0x1406E8410` (generic wrapper, ~1 call/sec) |
  | `0x019E4EC8` | `0x1419E4E60` (DiVIne's outfit wrapper) |
  | `0x02797E32` | `0x142797DD0` |
  | `0x039990B1` | `0x143998C60` (outfit manager) |
  | `0x039991E8` | `0x1439990E0` (forced wrapper, `r9d=1`) |
  | `0x039993C3` | `0x143999290` (forced wrapper, `r9d=1`) |

- Nested fork inside the handler: `0x027785F3 test ebp,ebp / setne r8b` (`r9d`),
  `0x02778601 cmp dl,1 / sete cl`, `0x0277860F or cl,r8b`,
  `0x02778612 jne +0x5e` (`75 5E`) → `0x02778672 cmp ebp,1` → `call 0x14006FBF0`.
  So the "forced/restore" block is selected by either `r9d != 0` or a byte argument of 1.

## Runtime behaviour

- In a debug run there were exactly **two `r9=1` calls per outfit switch** — one ~2–3 s before
  and one ~2–3 s after the application — all from `0x039993C3`. NOPing that single 5-byte call
  removed those forced applications while ordinary outfit switching continued; the run then had
  zero `r9=1` calls across 700+ `S_APPLY_OUTFIT` calls.
- NOPing the branch at `0x02778612` globally is **too broad**: `Beach 01` then logged
  `closet: an outfit of 5, 1 didn't go on`, i.e. the forced branch is also needed for normal
  application of some pieces.
- `0x006E8535` fires about once per second; NOPing it removes that stream without breaking
  switching. `0x019E4EC8` is the only site left when both `0x006E8535` and the four
  manager/forced sites are disabled.

## Cross-checks against DiVIne's source (MIT, now public)

- `outfits.txt` is `Name|who|item:kind,...`; `who` is the character id (1 = Jason, 2 = Lucia),
  enforced in `wearOutfit` with `That outfit is <name>'s`. Reconstructing the catalog confirms
  the item hashes are wardrobe items (e.g. `F627EE5C|2|31|Hairstyles|Shoulder Length Swept Back`),
  not clothing-slot codes. An outfit with only hair items leaves 0 wearable items.
- `keepTask` (gated by `keep_clothes`, `runner()`) re-applies `lost` items via `putOn` and
  removes `extra` items via `takeOff`; its own comment describes the game filling the character
  in again from its old copy. This is a second, DiVIne-side restore path, distinct from the
  game's forced-outfit call sites.
- `wearOutfit`'s "never leave a hole" block (`wholeBody`) rebuilds the previous look and logs
  `closet: an outfit left the body incomplete, going back`. That line never appeared in our logs,
  so it did not fire in these tests.
- `dress::off` calls `0x019E50C0` ("taking a piece off") and `offKinds` calls `0x027AB720`;
  `dress::keep` uses native `0x191BF9A5317725A0` among others.

## Observed symptoms

1. Cross-character outfit application shows an intermediate default look (dark jeans + white top),
   then removes those clothes, then restores the top.
2. A separate last-worn top restore can fire with no intermediate look, e.g.
   `Naked Jason -> J-Swim01 -> Naked Jason`.
3. `keep_clothes=0` removes all `closet: kept for the save` /
   `closet: the look wasn't taken for the save` lines but does not stop symptom 2 — the save-look
   log line is a marker, not the cause.

## Possible follow-ups for maintainers (no request implied)

- An option that skips `keepTask`'s re-application while leaving `dress::keep` intact, for users
  who want a look with no top to persist.
- A way to mark a saved outfit as explicitly "no top" rather than leaving the slot empty.

Happy to provide the call-site instrumentation module or the raw call logs if useful.
