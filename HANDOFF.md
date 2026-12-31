# Handoff — GTA6 wardrobe fix

Copied from Claude Code session `17d01ca0-3c54-45a7-8034-8f0f97ba0339` on `makemake`
(macOS, paired Orca environment, `172.16.28.199`), running from `/Users/akclark`.
Session title: "GTA6 save frozen bumpme accounts"; slug `tidy-herding-kite`.
17,870 JSONL records, 1,327 user / 2,244 assistant records, last activity 2026-12-31T02:43Z.

## What is here

- `session/17d01ca0-3c54-45a7-8034-8f0f97ba0339.jsonl` — verbatim 85 MB transcript.
- `session/conversation.md` — readable user/assistant turns (compaction summaries included).
- `session/user-prompts.md` — the 32 real user prompts, chronologically.
- `session/last-compaction-summary.md` — the final compaction summary; the authoritative state at the break.
- `session/tool-results/`, `session/subagents/model-calls/`, `session/file-history/` — 285 session artifacts.
- `session/extract_transcript.py` — regenerates the Markdown views from the JSONL.
- `analysis/luna-an/` and `analysis/divine/` — the 402 helper scripts, probe logs and screenshots from
  makemake's `/tmp`, including the pristine `DiVIne.asi` (sha256 `eab28d2c…53a5`, 4,439,552 bytes).
- `analysis/local/` — resumed analysis on luna: `pdata_xref.py`, `FINDINGS.md`, disassembly dumps.

Local RE setup: `capstone` 5.0.9 and `pefile` 2024.8.26 installed; `C:\tmp\divine\DiVIne.asi`
mirrors makemake's `/tmp/divine/DiVIne.asi` so the copied scripts run unchanged. Run capstone
scripts with `py -3 -I` (avoids `dis.py` shadowing stdlib `dis`). No REA/Ghidra needed so far.

## The bug being chased

In GTA 6 under VODKA on `luna`, taking Lucia's top off makes the game put the last top back on.
Changing to an outfit that is just shorts leaves topless intact. Target: find the code that
refills the top, build a minimal reversible binary patch for `DiVIne.asi`, and repro-test it.
The game/mods live on remote Windows host `ssh luna` (default shell `cmd.exe`, WSL available).

## State at the break

- **No patch applied.** Both `/tmp/divine/DiVIne.asi` on makemake and `mods/DiVIne.asi` on luna are pristine.
- **Resolved on luna:** the "ten unreferenced strings" were a linear-sweep desync; the
  `.pdata`-driven sweep finds `lea` refs to every one. The two `"taking … off"` strings are
  fault-log subsystem labels on thunks that call directly into `game_scarlett_master.exe`
  (runtime base `0x1801F5FC8` + RVA `0x19E50C0`). The top-refill decision is therefore in the
  **game exe**, not in `DiVIne.asi` — see `analysis/local/FINDINGS.md`.
- **Already applied earlier in the session:** `preset_mode = "off"` in all three viper configs
  (`mods\viper_appearance_menu.toml`, `mods\viper_appearance_menu\settings.toml`,
  `C:\gta6-staging\Game\viper.toml`). No `fallback_guard:` runtime lines exist in any log, so
  viper's `S_APPLY_OUTFIT` observer is unconfirmed. `game.py` traces the game-side applier
  `0x1439989B0` → `0x1427A9BC0` → `0x142798B60`.
- **Fix applied on luna:** those configs used TOML quoting that viper's line-based parser
  ignores, so `preset_mode` stayed at the default `full` (viper restores the last-worn outfit).
  All three now contain `preset_mode=off` (bare value), with backups in `analysis/local/backups/`.
  The game is relaunched with both mods loaded; awaiting a repro test. See
  `analysis/local/FINDINGS.md` for the `S_APPLY_OUTFIT` handler (`0x142778520`, RVA `0x02778520`)
  and its six callers, plus the env-gated VODKA-hook fallback if the config fix does not hold.
- **CJ's question "Am I able to test or are you still working?" is still unanswered.** Answer: yes —
  equip an outfit with a top on Lucia, take the top off exactly as described, quit, then read the
  new lines past the current 52-line marker in `DiVIne.log`. No captured log contains that moment.
- Keybind regression (controller prompts) was already fixed and verified: `LARP_PROMPTS=keys`,
  `Prompts = keys`, `controller=0` in `DiVIne.ini`.
- Both ranked revert candidates are weakened by log evidence: neither `going back` nor `incomplete`
  appears in either `DiVIne.log`. `keep_clothes=0` was already tried and reverted. `replace_last`
  has no slot reader, and its "default" is a shared string blob, not a bool.
- Strongest lead: the `.rdata` component-kind table at `0x180161D80` (24-byte `{char*, u32, u32}`-ish
  records with mask pairs such as `0x0101`, `0x0303`, `0x0202`, `0x8080`), plus the newly found
  removal-mode strings `"taking a piece off"` (`0x1801644D8`) and `"taking kinds off"` (`0x1801644F0`),
  with `closet::wearPage` as the fallback lead.
- Methodological correction: rip-relative xref sweeps miss strings reached via `.rdata` pointer
  tables; `ptra.py` was written to find those. Ten strings still have no known reference path
  (32-bit RVA table or nearby `lea` offsets are the open hypotheses).

## Next steps

1. Answer CJ's test question and capture a true repro log of the top removal.
2. Repro with the corrected config: F3 → switch Lucia to a Jason outfit → confirm she stays
   topless; quit and read `DiVIne.log` past the new-run marker.
3. If it still refills, instrument the six callers of `0x142778520` with an env-gated VODKA
   `callhook`, then NOP only the fallback call site — no 120 MB exe edit needed.
4. Only patch a backed-up binary once the exact fallback site is identified.

## Fix confirmed

Blocked the game's forced-outfit call site (RVA `0x39993C3`, in `0x143999290`) with
`set LARP_OUTFIT_BLOCK=39993C3` in `C:\Users\akclark\vodka-headless.bat`, using the env-gated
VODKA module `crates/larp-hle/src/outfit_fallback.rs` (no 120 MB exe edit). CJ confirms the
white top is gone. Logs: zero `r9=1` forced `S_APPLY_OUTFIT` calls (previously two per outfit
switch), while normal outfit applications continue. Full evidence in
`analysis/local/FINDINGS.md`. Optional tidy: drop `LARP_OUTFIT_DEBUG=1` and relaunch.
5. Back up before any patch; have CJ repro-test against a captured `DiVIne.log`.

Candidate patches (full detail in `session/last-compaction-summary.md`): NOP `E8 1C 81 01 00` at
file `0x23E4F` (VA `0x180024A4F`) or force the branch at file `0x23D88` (`0F 85 F1 00 00 00` →
`EB F1 90 90 90 90`) — both currently weakened because that code never fired in the logs.

Standing constraints from `~/.claude/CLAUDE.md`: OMI is the only memory system (vault
`/Users/akclark/Documents/Obsidian Vault`, folder `OMI`); "direct instructions — do the thing";
`BACKLOG.md` ↔ GitHub Issues sync; log a resolved outcome as an OMI note.
