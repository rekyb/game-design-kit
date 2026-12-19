# Changelog

All notable changes to this project are listed here. Versions follow semantic versioning.

## 0.3.0 - 2026-12-19

- Platforms: new config key `platforms` (`mobile`, `desktop`) with a reference for each: first-session targets, sessions, and input and feedback channels. Targets are Hypothesis defaults and never fail a gate alone.
- New add-on `premium`: a fair-value check for paid games (first hour and refunds, content and price honesty). Can be on together with `f2p`.
- New command `design-loop`: writes the core loop at three levels and plans the first session, and checks the Core loop gate. The Core loop gate now includes the first session.
- Feature specs gain Feedback (replacing "What the player sees") and Analytics sections.
- `design-playtest` accepts analytics data, marked `(data)` and capped at P2 until a watched session confirms the cause.
- `f2p` adds timing questions (when money first appears) and a notification-pressure check.
- Priorities: P3 is now "minor"; missing feedback on a core action is at least P2.
- New command `design-board` and a live design board: `.design-board/board.html` shows the current step, sketches, open options, stage status and recent decisions, redrawn while you work. Every skill is always allowed to edit `.design-board/` without a prompt while a command runs (in later turns, init and `design-board on` offer once to add an allow rule to `.claude/settings.local.json`); whether the board is on decides whether skills use it.
- `design-init` asks about platforms, business model and the board, and upgrades 0.2.0 projects. Existing documents are not migrated; old specs keep working.

## 0.2.0 - 2026-12-11

- Decision log: `<design_dir>decisions.md` records every design decision with a status (Pending, Accepted, Dropped, In GDD) and pillar marks.
- Build sessions log design-rule changes as Pending through the project's `CLAUDE.md` section, and warn in one sentence when a change breaks a pillar.
- New command `design-sync`: reviews Pending entries and folds Accepted ones into the main doc in one approved before/after.
- `design-mechanic`, `design-playtest` and `design-spec` record accepted decisions in the log instead of proposing main-doc edits.
- `design-status` reports how far the main doc lags behind the log, and flags projects that need the 0.2.0 upgrade.
- `design-init` upgrades 0.1.0 projects.
- User guide in `docs/`.

## 0.1.0 - 2026-12-08

First release.

- Seven user-invoked commands: `design-init`, `design-status`, `design-concept`, `design-pillars`, `design-mechanic`, `design-spec`, `design-playtest`.
- Shared method: working loop, MDA, the 9 stages with gates, habits, decision and evidence labels, strictness levels, language rules, file-writing rules.
- Framework references: core (SDT, Flow, RITE) and add-ons (story-art, multiplayer, economy, f2p with a dark-pattern check, mastery).
- Per-project config `.claude/game-design.md` with a stage-status table and change log.
- Example project `examples/lantern-keeper/` and smoke tests.
