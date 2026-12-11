# Decision log and design-sync (0.2.0): design

Date: 2026-12-11. Branch: `feat/0.2.0`.

## Intent

Keep a game's design docs true to the game once building starts.

In real use, the kit carried a project cleanly from Concept to Core loop. Then building began, and the kit dropped out. Mechanics were decided as direct build requests ("make lanterns burn longer", "add a random event") and went straight into code:

- None of them reached the main design document (GDD).
- None were checked against the pillars, and several pulled against one.
- The status table kept claiming stages were done that no longer described the game.

The failure happened between building and the doc, not inside any kit command. So the fix has to reach build sessions where no kit command is running.

## Goals

- Every design decision is recorded at the moment it's made, including decisions made in build sessions with no kit command running.
- Pillar conflicts show up when a change is made, when they're cheapest to act on.
- The GDD catches up in batches, with the designer approving each change, and stays a clean description of what the game *is*.
- `design-status` shows how far the GDD lags behind the decisions.

## Non-goals

- Logging implementation detail: refactors, bug fixes that restore intended behaviour, performance work, or art and UI polish that changes no rule.
- Reading other tools' plan or ledger files to infer decisions.
- Commands for the stages that still lack one (Research, Core loop, Scope, Handoff).

## Anti-goals (failure even if it works)

- **The build gets slower.** Logging during a build must never stop to ask a question.
- **The GDD fills with maybes.** Only Accepted decisions reach it, and only through `design-sync` or an explicit before/after the user approved.
- **Silent writes to the GDD.** The protected `main_doc` rule stays absolute.
- **Prompt fatigue.** `design-mechanic` must not end every analysis with a menu.

## Constraints

- Every command stays `disable-model-invocation: true` and `allowed-tools: Read`. That means build sessions can only be reached through the project's `CLAUDE.md`. The text added there must stand on its own, because plugin files aren't loaded in those sessions.
- The method's existing rules still apply: the working loop (at most 3 questions, each with a default), language rules, Writing files, and the labels.
- Projects set up with 0.1.0 must have a clear upgrade path.
- `tests/check.sh` and the smoke tests must keep passing and be extended.

## Approaches considered

For folding decisions into the GDD:

- **A. A new `design-sync` command, with `design-status` reporting the lag.** *Chosen.* Each command keeps one job, and status stays a short read-mostly report. The cost is one more command to learn.
- **B. `design-status` does the fold.** Rejected. It breaks status's promise of a report of 15 lines or fewer, and the command you run "just to check" would start rewriting the GDD.
- **C. Each command writes to the GDD directly.** Rejected. This fills the GDD one idea at a time with undecided material.

For where decisions are captured:

- **A. Only kit commands write the log.** Rejected. It misses build-time changes, and those caused the original drift.
- **B. Kit commands, plus build sessions through the `CLAUDE.md` section.** *Chosen.*

For build-time logging:

- **Ask before logging:** rejected because of the friction.
- **Write it and flag it in one line:** *chosen.*

For a failed pillar test at build time:

- **Note only:** rejected, because the problem is found too late.
- **Stop and ask:** rejected because of the friction.
- **Note it and warn once:** *chosen.*

## Decided by the designer

1. **The decision log is `<design_dir>decisions.md`.** It has one dated entry per decision. Kit commands write entries after a yes, and build sessions write them through `CLAUDE.md`.
2. **Build sessions write and flag.** When a request changes a design rule, Claude appends an entry with status **Pending** and says so in one short line. It doesn't stop and doesn't ask.
3. **Pillar check: note it and warn once.** Each build-time entry runs the decision tests from `pillars.md`. If a test fails, the entry records ✗ with a short reason, and the reply includes one warning sentence naming the pillar. The work goes on.
4. **`design-mechanic` gets a one-line offer only when the verdict is keep.** There's no prompt for change or drop, and no menu.
5. **The GDD is updated in batches** by a new `design-sync` command. `design-status` reports the lag and points to `design-sync`.
6. **Kit commands always go through the log.** `design-mechanic`, `design-playtest` and `design-spec` record accepted decisions as Accepted entries and no longer offer an immediate `main_doc` before/after. A direct edit happens only when the user explicitly asks for one, and it's logged as In GDD.

## The design

### Decision log format

`<design_dir>decisions.md`, created on first write from a template (`skills/design-sync/log-template.md`):

```markdown
# Decision log

Statuses: Pending | Accepted | Dropped | In GDD

| Date | Decision | Status | Source | Pillars |
|---|---|---|---|---|
| 2026-12-10 | Lanterns burn for 6 turns instead of 4 | Pending | build session | Every turn is a hard choice ✓ |
| 2026-12-10 | 20% chance each turn a random lantern goes out | Pending | build session | Losing is my fault ✗ random loss |
```

- **Statuses:**
  - **Pending:** recorded during a build, not yet reviewed.
  - **Accepted:** the designer said yes, but it isn't in the GDD yet.
  - **Dropped:** rejected. It stays in the log as history.
  - **In GDD:** folded into `main_doc`.
- **Source:** `build session`, `design-mechanic`, `design-playtest`, `design-spec`, or `design-sync` (for a changed entry).
- **Pillars:** one mark per pillar whose decision test applies, either ✓, or ✗ with a reason of 6 words or fewer. Use `n/a` if no test applies, or `not written` if pillars can't be found. Pillars are read from `<design_dir>pillars.md` first, then from a pillars section in `main_doc`, the same fallback `design-mechanic` already uses. Draft pillars with no decision tests get a plain-judgement mark against the pillar statement.
- **Pillar exceptions:** when `design-sync` accepts a ✗ entry as an exception, the Pillars cell gets ` · exception` appended. That's how a later fold, possibly in another session, tells it apart from a plain accept.
- New entries go at the bottom. Entries are never deleted.
- Status values stay in English, following the method's Language rules. The Decision text follows the user's language.

### What counts as a design rule change

A change to anything the player experiences as a rule:

- numbers and costs
- win or lose conditions
- resources, and their sources and sinks
- timers, or chances and odds
- new or removed mechanics, entities or actions
- how one rule interacts with another

Implementation detail doesn't count (see Non-goals). When in doubt, log it as Pending, since the designer can drop it at sync. This guidance goes in the method and in the `CLAUDE.md` section.

### Who writes entries

| Writer | When | Status written |
|---|---|---|
| Build session (`CLAUDE.md`) | a request changes a design rule | Pending |
| `design-mechanic` | the verdict is keep and the user accepts the one-line offer | Accepted |
| `design-playtest` | for each fix the user accepts | Accepted |
| `design-spec` | the spec settles a rule that isn't yet in `main_doc` | Accepted (Decision text cites the spec file) |
| `design-sync` | when reviewing Pending entries, and when folding | changes status |
| Any direct `main_doc` change the user explicitly asked for (kit command or build session) | after the change is written | In GDD |

Kit commands write entries only after the user's yes, following the working loop. Changes to `main_doc` now go through the log and `design-sync`. Kit commands no longer propose a `main_doc` before/after as a side effect, though a direct before/after is still allowed when the user explicitly asks for one.

### Changes per file

**`references/method.md`** gets a new section, **Decision log**, covering:
- the file, its format and statuses
- what counts as a design rule change
- who writes what
- that only `design-sync`, or an explicit user request, changes `main_doc` from the log

The Writing files section gets one line pointing to it.

**`skills/design-init/boundary-snippet.md`** is rewritten as the new "Design and code" section. It keeps the 3 existing rules and adds:
- the log path, with `<design_dir>` filled in
- the entry format, with a one-line example
- the "design rule change" list
- write-and-flag: append Pending and tell the user in one line, without asking
- the pillar check: read `pillars.md` if it exists, run each relevant decision test, mark ✓ or ✗, and on any ✗ add one warning sentence naming the pillar, without stopping
- never edit `main_doc` for these changes, and say once per session that `design-sync` folds them in

It should run to about 25 lines or fewer, because it's read in every session.

**`skills/design-init/SKILL.md`**
- New projects: write `kit_version: 0.2.0` and offer the new section as before.
- Existing projects whose config has `kit_version` below `0.2.0`: step 2 (re-run) first offers an upgrade, then handles any other settings change. The upgrade sets `kit_version`, then either replaces the existing `## Design and code` section in `CLAUDE.md` with the new one (shown as before/after), or, if there's none because the user turned it down in 0.1.0, offers to add it and explains that build-time logging depends on it. The rule against adding a second section stays.

**`skills/design-mechanic/SKILL.md`**
- Step 5 becomes: if the verdict is keep, end with one line offering to log the mechanic as Accepted. On yes, append the entry, run the pillar marks from section 6 of the analysis, and mention that `design-sync` folds it into the GDD.
- For change or drop verdicts, there's no offer.
- The existing offer to draft a spec stays.

**`skills/design-playtest/SKILL.md`**
- Step 6.3: for each accepted fix, append an Accepted entry with source `design-playtest`, instead of proposing a `main_doc` before/after.

**`skills/design-spec/SKILL.md`**
- Step 5.3: rules the spec settles that `main_doc` doesn't state yet become Accepted entries citing the spec, instead of a `main_doc` before/after.

**`skills/design-status/SKILL.md`**
- Read `<design_dir>decisions.md` if it exists.
- Add one report line: `Decision log: N Pending, M Accepted not in GDD`, plus `K pillar warnings` when there are any.
- Rank the line: **P1** if any Pending entry has a ✗, **P2** if anything is Pending or Accepted, and leave it out if both counts are 0.
- If the config's `kit_version` is below `0.2.0`, or `CLAUDE.md` has no `## Design and code` section that mentions `decisions.md`, report **P1**: "build sessions aren't logging decisions", with the fix `/game-design-kit:design-init`.
- Point the next step to `/game-design-kit:design-sync` when this line is the highest-priority gap.
- The report stays at 15 lines or fewer.

**`skills/design-sync/SKILL.md`** (new command, with `allowed-tools: Read` and `disable-model-invocation: true`, following the frontmatter pattern of the other skills):
1. Read the method, the config (stop if it's missing, like the others), `decisions.md`, `pillars.md` and `main_doc`. If there's no log, or nothing is Pending or Accepted, say so and stop.
2. **Review Pending entries** in groups of up to 3, oldest first. For each one, offer accept, change or drop, with a recommendation:
   - Show the pillar marks.
   - For a ✗ entry, the options also include "accept as a pillar exception" and "review the pillar". The second points to `/game-design-kit:design-pillars review`.
   - Changed entries get new Decision text and the source `design-sync`.
   - "Review the pillar" leaves that entry Pending, and the review goes on with the remaining entries. The pillar review happens afterwards in `design-pillars review`, and the entry is decided at the next sync.
   - Record the choices after a yes.
3. **Fold the Accepted entries.** Draft **one** before/after for `main_doc` covering every Accepted entry, put in the sections where each rule belongs. Where an entry contradicts the GDD, the before/after shows the replacement. Accepted pillar exceptions go under the GDD's Open questions, labelled Accepted. If `main_doc` doesn't exist, say so once and offer to create it, following the method's Writing files rules.
4. After approval, write `main_doc` and set those entries to `In GDD`. If the user rejects the fold, nothing changes.
5. Propose a change-log line in `.claude/game-design.md`, plus any status-table rows the new GDD content affects. Apply them after approval.
6. Apply `new_page_rule` and `build_check` following the method's Writing files rules.

**`skills/design-sync/log-template.md`** is new: the log header and an empty table.

**`.claude/game-design.md` template:** `kit_version: 0.2.0`. There's no new key, because the log path is always `<design_dir>decisions.md`.

**Docs and release**
- `README.md`: update the command table and the typical order.
- `docs/commands.md`: add a `design-sync` section, and add the log offer to `design-mechanic`, `design-playtest` and `design-spec`.
- `docs/workflow.md`: rewrite "When you start building" around the log and sync.
- `docs/configuration.md`: replace the boundary section with the new snippet, and add the upgrade note.
- `docs/concepts.md`: add the decision log.
- `CHANGELOG.md`: add a 0.2.0 entry.
- `plugin.json`: version 0.2.0.

**Tests**
- `tests/check.sh`:
  - `method.md` has 10 sections
  - `design-sync` passes `skill_ok` and `reads_method`
  - `log-template.md` exists with the 5 column headings
  - the boundary snippet mentions `decisions.md`, `Pending` and `pillars.md`, and is 30 lines or fewer
  - `design-status` mentions `design-sync`
  - the README lists `design-sync`
- `tests/smoke.md` and `smoke.sh` add three scenarios:
  - a build-session request in a project with the new `CLAUDE.md` section produces a Pending entry and, for a conflicting change, one warning sentence
  - `design-status` reports the lag
  - `design-sync` folds one Accepted entry through a before/after
- Update the `examples/lantern-keeper` config to 0.2.0, and add a small `decisions.md` with one entry of each status.

## Left to the builder

- The exact wording of the new method section, the `CLAUDE.md` snippet and the one-line offers. They must follow the existing plain style and the length limits above.
- How `design-sync` places each entry in the GDD sections.
- How smoke scenarios are staged.
- The order of tasks in the plan.

## Calls made without asking (check these)

- Pillars are read from `pillars.md` first, then from `main_doc`.
- Pillar exceptions are marked with ` · exception` in the Pillars cell. "Review the pillar" leaves the entry Pending.
- `design-status` flags 0.1.0 projects and a missing or old `CLAUDE.md` section as P1. The upgrade offers to add the section even if it was turned down before.
- A direct `main_doc` change the user asked for is still logged, as In GDD, so the log stays a complete history.

- The design doc lives in `dev/specs/`, so that `docs/` stays user documentation.
- There's no config key for the log path.
- Statuses are Pending, Accepted, Dropped and In GDD. A "changed" entry is just Accepted with new text.
- `design-status` ranks the lag as P1 when there are pillar warnings, and P2 otherwise.
