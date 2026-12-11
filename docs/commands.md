# Commands

All commands start with `/game-design-kit:` and run only when you type them. Every command except `design-init` needs `.claude/game-design.md`. Without that file, they stop and ask you to run init.

| Command | Argument | Writes | Stage |
|---|---|---|---|
| [`design-init`](#design-init) | optional game name | `.claude/game-design.md`, optionally the main doc and a `CLAUDE.md` section | setup |
| [`design-status`](#design-status) | optional stage name | status table; conversation-stage files on request | any |
| [`design-concept`](#design-concept) | optional one-line idea | `concept.md` | 1 |
| [`design-pillars`](#design-pillars) | optional `review` or a draft pillar | `pillars.md` | 2 |
| [`design-mechanic`](#design-mechanic) | a mechanic in one sentence | nothing, or one log row if the verdict is keep and you say yes | 4–5, and any time after |
| [`design-playtest`](#design-playtest) | notes, or a path to them | `playtests/<date>-<topic>.md`; accepted fixes to `decisions.md` | 6 |
| [`design-spec`](#design-spec) | feature name | `specs/<feature>.md`; accepted rules to `decisions.md` | 7 |
| [`design-sync`](#design-sync) | optional `review` | `decisions.md` statuses, then the main doc in one batch | any, once building starts |

File paths are relative to your `design_dir`. Every write is shown first and happens only after you say yes. The one exception is build sessions, which add Pending rows to the decision log and tell you in one line.

---

## design-init

Sets up the project, or changes its settings.

- **First run:** finds existing design docs, asks about the game, picks add-ons, drafts the status table from evidence, and writes the config. It also offers to create the main doc and to add a "Design and code" section to `CLAUDE.md`.
- **Later runs:** offers the 0.2.0 upgrade first if the project needs it (version and `CLAUDE.md` section). Then it shows the current settings and changes only the frontmatter. The status table and change log are kept, and one change-log line is added.

```
/game-design-kit:design-init
/game-design-kit:design-init switch strictness to strict
```

## design-status

Re-checks every stage's gate against what your files actually say. A stage counts only what's written down. The report runs to at most 15 lines:

1. the current stage (the first one that isn't Done)
2. gaps ranked P1–P3, each with the smallest fix
3. one next step, naming a command, or 2–3 guiding questions for a conversation stage

How deep it checks depends on strictness. Name a stage to check that stage in full: `/game-design-kit:design-status playtest`.

It also saves conversation stages. After you've worked through Research, Core loop, a Prototype result, Scope or Handoff in conversation, ask status to save it. It drafts the file and writes it after you approve.

If the table in your config is out of date, it shows the changed rows before/after.

It also reports the decision log: `Decision log: N Pending, M Accepted not in GDD`. This is ranked P1 when a Pending row breaks a pillar. It flags a project whose build sessions aren't logging (`kit_version` below 0.2.0, or no "Design and code" section in `CLAUDE.md`) as P1, with `design-init` as the fix.

## design-concept

Stage 1. Writes the concept: hook, player, not for, feeling, references and open questions. If a concept already exists, it improves that one instead of starting over.

```
/game-design-kit:design-concept keep a village's lanterns lit through one long night
```

## design-pillars

Stage 2. Sets the primary aesthetics, 3–5 pillars (each with a rejected feature and a decision test) and the anti-goals.

```
/game-design-kit:design-pillars
/game-design-kit:design-pillars review
```

`review` checks existing pillars against the rules: is there a rejected feature for each, and does each serve a primary aesthetic? Run it after any playtest that hurt a pillar.

## design-mechanic

Analyzes one mechanic idea in chat. It writes no files unless you ask. The reply covers:

1. **Rule (M):** the idea stated as a precise rule.
2. **Likely play (D):** 2–4 dynamics, including at least one degenerate strategy.
3. **Feeling (A):** whether it delivers your primary aesthetics.
4. **Core checks:** Flow, plus competence, autonomy and relatedness.
5. **Add-on checks:** one per enabled add-on. With `f2p` this is a full dark-pattern check.
6. **Pillar fit:** for each pillar, supports, neutral or works against.
7. **Clashes:** conflicts with rules already in the main doc.
8. **Cheapest test:** the prototype that would settle it.
9. **Verdict:** keep, change or drop, with the smallest change.

In `light` strictness you get only the rule, likely play, cheapest test and verdict.

If the verdict is keep, it ends with a one-line offer to log the mechanic as Accepted in `decisions.md`. It makes no offer for change or drop.

```
/game-design-kit:design-mechanic lanterns burn twice as fast inside the fog
```

Use it often. It's the cheapest way to keep new ideas honest, and it's most useful exactly when you're tempted to skip it: in the middle of a build.

## design-playtest

Stage 6. Turns raw notes into a report: the question tested, the setup, observed versus said, ranked issues traced through MDA, at most 3 single-change fixes, and a comparison with the intended feeling.

```
/game-design-kit:design-playtest notes/2026-12-10-session.md
```

You can also run it with no argument and paste the notes. It never changes the main doc or a spec directly. Each fix you accept is logged as Accepted in `decisions.md`, and `design-sync` folds it into the main doc.

## design-spec

Stage 7. Writes a feature spec with rules, a numbers table (baseline, tuning range, source), edge cases and open questions. Where two sources disagree, it records the conflict as **Unresolved** instead of choosing for you.

```
/game-design-kit:design-spec oil refills
```

Rules the spec settles or changes relative to the main doc are logged as Accepted in `decisions.md`, citing the spec.

It ends by reporting whether the spec can be marked **Ready for dev**. That needs precise rules, no `TBD`, edge cases covered, no Unresolved questions, and the feature either tested or the risk accepted. If any of these fail, it lists what's missing.

## design-sync

Brings the main doc up to date with the decision log, in one reviewed batch.

1. **Review:** goes through the Pending rows, up to 3 at a time, oldest first. For each one, you accept, change or drop it. For a row that breaks a pillar, you can also accept it as an exception (marked `· exception`), or leave it Pending while you run `design-pillars review`. Answer "ok" to take every recommendation in a group.
2. **Fold:** drafts one before/after for the main doc covering every Accepted row. After you approve, it writes the main doc and marks those rows In GDD. Exceptions are listed under the main doc's Open questions.

```
/game-design-kit:design-sync
/game-design-kit:design-sync review
```

With `review`, it stops after step 1. If there's no log, or nothing Pending or Accepted, it says there's nothing to sync and stops.
