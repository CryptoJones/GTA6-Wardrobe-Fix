# GTA6 Wardrobe Fix — research archive

Clean-room reverse engineering notes for the "last-worn top" / outfit-refill behaviour in
GTA VI build `1.0.2.1` running under VODKA 0.9.2 with DiVIne 2.3 and
`viper_appearance_menu.dll`. No game binaries or copyrighted game files are committed here.

## Where to start

| File | What it is |
| --- | --- |
| `HANDOFF.md` | Session handoff: what was chased, what was fixed, how to revert |
| `TEST-MATRIX.md` | The 10-row testing matrix, legend, results and observations |
| `analysis/local/FINDINGS.md` | Full technical findings: RVAs, native ids, call sites, source cross-checks |
| `contrib/` | Draft community contributions (DiVIne research issue, awesome-list PR) |
| `session/` | Readable transcript views extracted from the Claude session |
| `analysis/local/` | Tooling, disassembly dumps, log snapshots and text backups |

## What was fixed

The game's forced/restore `S_APPLY_OUTFIT` applications were disabled with an env-gated
VODKA hook: `LARP_OUTFIT_BLOCK` in `C:\Users\akclark\vodka-headless.bat`, implemented by
`crates\larp-hle\src\outfit_fallback.rs` in the local VODKA checkout. Verified by runtime call
instrumentation: zero `r9=1` forced calls while ordinary outfit switching continued.

A separate scene-transition / `rest_save` restore on leaving a building was reproduced for
both Jason and Lucia but is NOT fixed — it does not pass through the instrumented call sites.
See `TEST-MATRIX.md` rows 9 and 10.

## Key facts

- `S_APPLY_OUTFIT` handler: game RVA `0x02778520`, six direct call sites; the forced path is
  `0x039993C3` (`r9d=1`), selected by a nested branch at `0x02778612`.
- `outfits.txt` format: `Name|who|item:kind,...`, where `who` = 1 (Jason) / 2 (Lucia),
  enforced by DiVIne's `wearOutfit`. `Book::free` auto-appends `" 2"` on duplicate saves.
- DiVIne's `keepTask` re-applies `lost` pieces and removes `extra` pieces; `wearOutfit` has a
  "never leave a hole" revert. Viper's `fallback_guard` observes the same native.
- Sources: `balukaa00/DiVIne` (MIT), `viper-community/viper` (GPL-3.0-or-later),
  `Ahmet-Dedeler/awesome-gta6-reverse-engineering`, and the local VODKA 0.9.2 checkout.

## Reverting the runtime fix

Remove `set LARP_OUTFIT_BLOCK=...` and `set LARP_OUTFIT_DEBUG=1` from
`C:\Users\akclark\vodka-headless.bat`, restore `DiVIne.asi` from a backup if the patched
source build is installed, then relaunch `VodkaHeadless`.

## Not committed

Cloned external repositories, `DiVIne.asi` binaries, build objects, and the 81 MB raw
JSONL transcript (its derived views in `session/` are included). Clones remain locally under
`analysis/` and `contrib/`.

## Community contributions (published)

- `balukaa00/DiVIne` issue #2: `S_APPLY_OUTFIT` call sites, forced branch and last-worn
  outfit restores (body from `contrib/divine-issue.md`).
- `Ahmet-Dedeler/awesome-gta6-reverse-engineering` PR #82: adds DiVIne to "Loaders &
  trainers" (branch `CryptoJones:add-divine`, body in `contrib/awesome-list-pr-body.md`).
  A second PR adds this research archive to "Format Documentation & Research".
