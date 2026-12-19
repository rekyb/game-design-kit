---
name: design-status
description: "Check which design stage the game is at, what is missing, and what to do next."
argument-hint: "[optional: stage name]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Design status

Argument (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Reply in the user's language.

## 2. Read the design work

Read `main_doc` and the other files in `design_dir`. Note which file and section supports each stage.

Also read `<design_dir>decisions.md` if it exists (see the method's Decision log section), and the project's root `CLAUDE.md` if it exists.

## 3. Re-check the gates

For each stage in the method's Stages section, check its 3 gate items against what the files actually say. Only what is written counts as evidence.

How deep to go depends on `strictness`:

- `light`: check the current stage only (the first one that is not Done).
- `standard`: check every stage up to and including the current one, and flag work found in later stages as Ahead of stages.
- `strict`: check every stage, item by item.

If the argument names a stage, check that stage in full, whatever the strictness.

## 4. Report

Keep the report to 15 lines or fewer:

1. **Current stage:** the first stage that is not Done, with its question from the method.
2. **Gaps:** missing gate items, ranked P1–P3, each with the smallest fix. Three more gaps join this list:
   - **Upgrade gap:** if the config's `kit_version` is below `0.2.0`, or `CLAUDE.md` has no `## Design and code` section that mentions `decisions.md` and the config's change log has no "Design and code section declined" line, add a P1: "build sessions aren't logging decisions", fix: `/game-design-kit:design-init`.
   - **0.3.0 upgrade gap:** if the config's `kit_version` is below `0.3.0`, add a P3: "platform advice not set up (kit 0.3.0 adds it; this project is on <its kit_version>)", fix: `/game-design-kit:design-init`. The 0.2.0 P1 rule above stays.
   - **Decision log lag:** if the log has Pending or Accepted rows, add one line `Decision log: N Pending, M Accepted not in GDD`, plus `, K pillar warnings` when K Pending rows carry a ✗. Rank it P1 if K is above 0, else P2. Leave it out if there is no log or both counts are 0.

   A stage marked Done before the upgrade that fails only a new 0.3.0 gate item (for example, Core loop without a first-session plan) is reported as a P2 gap pointing to `/game-design-kit:design-loop first session`, not as a stage downgrade. Its status changes only if the user approves it (section 5).
3. **Next step:** one action for the highest-ranked gap (on a tie, the stage gap comes first), naming the command that helps:
   - Upgrade gap → `/game-design-kit:design-init`
   - Decision log lag → `/game-design-kit:design-sync`
   - Concept → `/game-design-kit:design-concept`
   - Pillars → `/game-design-kit:design-pillars`
   - Prototype ideas, single mechanics → `/game-design-kit:design-mechanic`
   - Playtest → `/game-design-kit:design-playtest`
   - Specs → `/game-design-kit:design-spec`
   - Core loop → `/game-design-kit:design-loop`
   - Research, Prototype results, Scope or Handoff → "conversation": there is no command for these stages yet. Give 2–3 guiding questions for that stage, drawn from its question and gate.

When a conversation stage has been worked through, offer to save its deliverable so the gate can be checked later: Research → `<design_dir>research.md`, Prototype → `<design_dir>prototypes/YYYY-MM-DD-<topic>.md`, Scope → `<design_dir>scope.md`, Handoff → `<design_dir>handoff.md`. Show the draft and write it only after approval, following the method's Writing files section. This is the one case where this command writes a page. The Core loop deliverable, `<design_dir>core-loop.md`, is written by `design-loop`, not here.

Otherwise this command only reads and reports: do not run `build_check` and do not edit any page.

When `board: on` in the config, add one line to the report: the board is at the full path of `.design-board/board.html`. It counts toward the 15 lines. Do not add a gap for the board.

## 5. Update the status table

If a stage's status differs from the table in `.claude/game-design.md`, show the changed rows before/after and one change-log line with today's date. Apply them only after approval. Change nothing else in the file.
