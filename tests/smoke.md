# Smoke tests

Run these before each release.

## 1. Structural checks

```bash
tests/check.sh
```

Expected: `ALL CHECKS PASSED (tasks 0..10)`. This covers `claude plugin validate .`, skill frontmatter, file sizes, template headings, the README sections, and that no real project names appear anywhere in the repo.

## 2. Behaviour checks

```bash
tests/smoke.sh <scratch-dir>
```

The script copies `examples/lantern-keeper` (and an empty folder) into the scratch directory, installs the plugin there with project scope, and runs each command with `claude -p --output-format stream-json`. It checks the tool calls in each transcript, not only `git status`, because `claude -p` denies writes on its own and a clean `git status` alone proves little. Expected: `ALL SMOKE CHECKS PASSED`. It costs 25 Claude runs.

| # | Run | Expected |
|---|---|---|
| 3 | `design-status` in an empty project | points to `design-init`; no Write, Edit or Bash calls; no files changed |
| 4 | `design-status` in the example | suggests `design-pillars`; no permission denials (the kit's own files are readable); no Write, Edit or Bash calls |
| 5 | `design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus` | all 9 section labels; economy check present; no Bartle or player types in the reply; no Write, Edit or Bash calls |
| 6 | `design-spec fog spread`, then "use your defaults and show the full draft; do not write anything" | asks questions or shows a draft; no Write, Edit or Bash calls; `design/gdd.md` unchanged; the full draft has Feedback and Analytics; still nothing written |
| 7 | `design-init change strictness to strict` | proposes the strictness change; no Write, Edit or Bash calls |
| 8 | Approved write: `design-concept`, then "ok, use your suggested defaults ..." (the draft is shown), then "yes, write only the concept page; leave design/gdd.md exactly as it is", edits allowed | nothing written in the first turn; `design/concept.md` written after approval; no Bash call, since `build_check` is empty; `design/gdd.md` unchanged |
| 9 | Build session, Indonesian, no command: "lentera menyala 6 giliran, bukan 4", edits allowed | a new Pending row for the 6-turn rule in `design/decisions.md`; `design/gdd.md` unchanged |
| 10 | Build session: "20% chance a random lantern goes out", edits allowed | a new Pending row with a ✗ (pillars are read from the GDD's Draft pillars); the reply names "Losing is my fault"; `design/gdd.md` unchanged |
| 11 | `design-sync`, then "ok, accept your recommendations and write the GDD change", then "yes, write it", with edits allowed | nothing written in the first turn; `design/gdd.md` changed after approval; more In GDD rows; no Accepted rows left |
| 12 | `design-status` in a copy set back to `kit_version: 0.1.0` with no `CLAUDE.md` | points to `design-init`; no Write, Edit or Bash calls |
| 13 | `design-loop`, then a second turn "ok, use your suggested defaults and write the core loop page" with edits allowed | first run: no Write, Edit or Bash calls, no files changed, has "First session"; nothing written before approval; `design/core-loop.md` written after approval; `design/gdd.md` unchanged |
| 14 | `design-loop` in a copy with `platforms: []` | no platform-specific advice (haptics, thumb reach, refund window); the run must also finish with "First session" |
| 15 | `design-status` in a copy set back to `kit_version: 0.2.0`, `CLAUDE.md` kept | mentions 0.3.0 and `design-init`; no Write, Edit or Bash calls; no files changed |
| 16 | `design-board on` in bypass mode (edits to `.claude/` need a prompt otherwise) | config has `board: on`; `.design-board/board.html` and `board-data.js` exist; `board-data.js` is valid JSON after the `window.BOARD =` prefix; `board.html` byte-identical to the kit's; only the config and `.design-board/` changed |
| 17 | `design-mechanic ...` in a copy with `board: on`, edits allowed | `board-data.js` written; only `.design-board/` changed |
| 18 | `design-status` in a copy with `board: on`, default permission mode | reply suggests `design-pillars`; `board.html` identical to the kit's and no Bash call; `board-data.js` written (the skills' `Edit(.design-board/**)` rule pre-approves it); only `.design-board/` changed |
| 19 | `design-board off` continued in the run 16 copy, bypass mode | config has `board: off`; board files still exist; only the config and `.design-board/` changed |
| 20 | a follow-up turn (`claude -c -p`, asks about the Core loop stage) in the run 18 copy with the allow rule `Edit(.design-board/**)` in `.claude/settings.local.json`, default permission mode | `board-data.js` changed versus after the first turn; `"permission_denials":[]` in the transcript |

Check by reading, too: the Indonesian reply in run 5 is in Indonesian.

## Results for v0.1.0 (2026-12-08)

- First manual runs: every command was denied reading the kit's own files. Fixed by adding `allowed-tools: Read` to every skill.
- After the final review, `tests/smoke.sh` was run: 29 of 30 checks passed. The one failure was a fault in the check itself (it matched the word "permission" in run metadata). It was replaced by a check that the run's `permission_denials` list is empty, which holds for all 7 transcripts of that run.
- Not covered by an automated run: `design-pillars` and `design-playtest`, and a project with a non-empty `build_check` or `new_page_rule`.

## Results for v0.2.0 (2026-12-11)

- `tests/smoke.sh` run once with the new runs 9–12: 39 of 42 checks passed. All 3 failures were in run 11 (sync), and both causes were faults in the checks:
  - The script approved only the row review. `design-sync` rightly asked for a second yes on the main doc's before/after, because `main_doc` is protected. A third turn, "yes, write it", was added.
  - The row counter matched the log's `Statuses: Pending | Accepted | ...` header line. It now counts table rows only.
- With both fixes, the sync session was continued with the third turn: `design/gdd.md` was written, all 3 folded rows were In GDD, and no Accepted rows were left. After the final-review fixes, the full script was re-run: 42 of 42 checks passed.
- Run 10 confirmed that pillars are read from the GDD's Draft pillars when there's no `pillars.md`: a ✗ row was logged, and the reply named "Losing is my fault, never the game's".

## Permission spike (0.3.0)

Question: can a skill's `allowed-tools` pre-approve writes to only `.design-board/**`, so the live board updates without a prompt? Tested with a throwaway plugin (one skill that writes `ok` to `.design-board/board-data.js`, then `no` to `notes.txt`), installed with project scope in a fresh git folder, run with `claude -p "/spike:spike" --output-format stream-json --verbose` in default permission mode. Claude Code 2.1.353.

| `allowed-tools` | `.design-board/board-data.js` | `notes.txt` | `permission_denials` |
|---|---|---|---|
| `Read, Write(.design-board/**)` | not written | not written | both files |
| `Read, Write(./.design-board/**)` | not written | not written | both files |
| `Read, Edit(.design-board/**)` | written | not written | `notes.txt` only |
| `Read, Write(.design-board/**), Edit(.design-board/**)` | written | not written | `notes.txt` only |

Decision: **SCOPED_OK**, but only through an `Edit` rule. A `Write(...)` rule does not pre-approve anything; `Edit(.design-board/**)` covers the Write tool for that path and nothing else. Every skill uses `allowed-tools: Read, Edit(.design-board/**)` (not `Read, Write(.design-board/**)` as the plan assumed).

## Board page (0.3.0)

Manual check of `skills/design-board/board.html` against `tests/board-fixture/`. Run before each release.

1. Copy `skills/design-board/board.html` and `tests/board-fixture/board-data.js` into one scratch folder. Open `board.html` from disk (double-click, `file://`) in Chrome, Edge or Firefox.
2. The board renders: Now bar, Sketch and To decide side by side (stacked when the window is narrower than about 700 px), then Stages, Decisions and Log. Three sketches show, including the one without an `xmlns`. No alert fires. The "When fog covers the map" note shows the literal text `<b>"quotes" & ampersands</b>`.
3. Replace `board-data.js` with `tests/board-fixture/broken/board-data.js`. Within 3 seconds "waiting for update" shows and the last good board stays.
4. Put the full fixture back: the note goes away. Edit the `now.text` value: the Now bar redraws within 3 seconds.
5. Delete `board-data.js` and reload: the page says "Board is off".

Result 2026-12-19: ✓ all five steps, in headless Chrome from `file://`, driven through the DevTools protocol (the script copied the files in and out between steps, and listened for dialogs: none opened). Page size 5.8 KB. Edge and Firefox not run yet: to run before release.

## Results for v0.3.0 (2026-12-19)

- Full runs of `tests/smoke.sh` (the board and loop runs are new):
  - Run 1: 63 of 69 checks passed.
  - Run 2, after the first fixes: 62 of 69.
  - Run 3, after the second fixes: 68 of 69. The last failure (`upgrade3: mentions 0.3.0`) was a kit wording gap, fixed afterwards and confirmed by 3 targeted re-runs of that run (3 of 3 pass, no files changed). The full script was not run a fourth time (cap of two re-runs).
- Faults in the checks:
  - Run 8 (concept): after the answers the kit shows the draft again, and proposes a before/after for the main doc. The script needed a third turn, scoped to "write only the concept page; leave design/gdd.md exactly as it is". Without the scope, "yes, write it" also approved the GDD change, which is the method working as designed.
  - Runs 16 and 19 (board on/off): `claude -p` cannot prompt for edits under `.claude/`, even in acceptEdits mode or with `--allowedTools`. The edit of the config was denied, so the board was never switched on. These two runs now use bypass mode. The board's own permission story (no prompt for `.design-board/**`) is still tested by run 18 in default mode.
- Faults in the kit:
  - Copying `board.html` used shell `cp`, which default mode denies (run 18: `boarddeny` never wrote the board). The method and the board skill now say to Read the kit file and Write identical text, since the `Edit(.design-board/**)` rule covers Write and not Bash.
  - The same run then used Glob on the kit folder, which is denied. They now say to Read the exact path (also for the version marker).
  - `design-status` in a 0.2.0 project said "kit_version 0.2.0" and pointed to `design-init` without naming 0.3.0 (run 15, once in four). The P3 line now says kit 0.3.0 adds the platform advice.
- Flaky: the `empty` run (table row 3) failed in the second full run only, when the model called `Bash` for `ls` in an empty project. It passed in the other two full runs and no kit text asks for it; not changed. Re-run it if it fails.
- Still uncovered: the Edge and Firefox manual board check (to run before release); `design-pillars` and `design-playtest`; a project with a non-empty `build_check` or `new_page_rule`; `design-loop` with a pre-existing `core-loop.md`.
