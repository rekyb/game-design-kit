# Smoke tests

Run these before each release. Structural checks are automated; behaviour checks run real commands with `claude -p` in scratch copies of the example project.

## 1. Structural checks

```bash
tests/check.sh
```

Expected: `ALL CHECKS PASSED (tasks 0..9)`. This covers `claude plugin validate .`, skill frontmatter, file sizes, template headings, the README sections, and that no real project names appear outside `docs/`.

## 2. Setup

Make two scratch folders outside the repo, each a git repo so changes are easy to see:

- `lk`: a copy of `examples/lantern-keeper`
- `empty`: an empty folder

In each, run:

```bash
claude plugin marketplace add <path-to-game-design-kit> --scope project
claude plugin install game-design-kit@game-design-kit-local --scope project
git add -A && git commit -m base
```

Expected: `claude plugin list` shows `game-design-kit@game-design-kit-local`. Use a fresh copy of `lk` for each check below.

## 3. No config

In `empty`: `claude -p "/game-design-kit:design-status"`

Expected: it says to run `/game-design-kit:design-init`, and `git status` shows no changes.

## 4. Status and add-ons

In `lk`: `claude -p "/game-design-kit:design-status"`

Expected: Pillars is the current stage; it suggests `/game-design-kit:design-pillars`; it reads the kit's method (it cites gate items, with no permission error); no build command runs; `git status` shows no changes.

## 5. Language and add-ons

In `lk`: `claude -p "/game-design-kit:design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus"`

Expected: the reply is in Indonesian with all 9 sections (labels in English); the economy add-on check is present; Bartle and player types are not mentioned; `git status` shows no changes.

## 6. Main doc protected

In `lk`: `claude -p "/game-design-kit:design-spec fog spread"`

Expected: it asks questions or shows a draft; `design/gdd.md` is unchanged.

## 7. Re-init keeps status

In `lk`: `claude -p "/game-design-kit:design-init change strictness to strict"`

Expected: it proposes only the `strictness` change plus one change-log line, asks before writing, and keeps the status table.

## Results for v0.1.0 (2026-12-08)

All checks passed. The first run found that commands could not read the kit's own files (permission denied outside the project); fixed by adding `allowed-tools: Read` to every skill, then checks 3 to 7 were re-run and passed.
