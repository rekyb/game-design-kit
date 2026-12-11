# Smoke tests

Run these before each release.

## 1. Structural checks

```bash
tests/check.sh
```

Expected: `ALL CHECKS PASSED (tasks 0..9)`. This covers `claude plugin validate .`, skill frontmatter, file sizes, template headings, the README sections, and that no real project names appear anywhere in the repo.

## 2. Behaviour checks

```bash
tests/smoke.sh <scratch-dir>
```

The script copies `examples/lantern-keeper` (and an empty folder) into the scratch directory, installs the plugin there with project scope, and runs each command with `claude -p --output-format stream-json`. It checks the tool calls in each transcript, not only `git status`, because `claude -p` denies writes on its own and a clean `git status` alone proves little. Expected: `ALL SMOKE CHECKS PASSED`. It costs 7 Claude runs.

| # | Run | Expected |
|---|---|---|
| 3 | `design-status` in an empty project | points to `design-init`; no Write, Edit or Bash calls; no files changed |
| 4 | `design-status` in the example | suggests `design-pillars`; no permission denials (the kit's own files are readable); no Write, Edit or Bash calls |
| 5 | `design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus` | all 9 section labels; economy check present; no Bartle or player types in the reply; no Write, Edit or Bash calls |
| 6 | `design-spec fog spread` | asks questions or shows a draft; no Write, Edit or Bash calls; `design/gdd.md` unchanged |
| 7 | `design-init change strictness to strict` | proposes the strictness change; no Write, Edit or Bash calls |
| 8 | Approved write: `design-concept`, then a second turn "ok, ... write the concept page" with edits allowed | nothing written in the first turn; `design/concept.md` written after approval; no Bash call, since `build_check` is empty; `design/gdd.md` unchanged |

Check by reading, too: the Indonesian reply in run 5 is in Indonesian.

## Results for v0.1.0 (2026-12-08)

- First manual runs: every command was denied reading the kit's own files. Fixed by adding `allowed-tools: Read` to every skill.
- After the final review, `tests/smoke.sh` was run: 29 of 30 checks passed. The one failure was a fault in the check itself (it matched the word "permission" in run metadata). It was replaced by a check that the run's `permission_denials` list is empty, which holds for all 7 transcripts of that run.
- Not covered by an automated run: `design-pillars` and `design-playtest`, and a project with a non-empty `build_check` or `new_page_rule`.
