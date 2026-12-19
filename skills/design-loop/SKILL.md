---
name: design-loop
description: "Write the core loop at three levels (moment, session, meta) and plan the first session, and check the Core loop gate."
argument-hint: "[optional: first session, meta, or a loop idea]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Design the core loop (stage 4)

Focus (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Read `${CLAUDE_PLUGIN_ROOT}/references/core/flow.md` and `${CLAUDE_PLUGIN_ROOT}/references/core/sdt.md`.
4. For each platform listed in `platforms`, read `${CLAUDE_PLUGIN_ROOT}/references/platforms/<platform>.md` (method, Platforms and business model section). Read no platform file that is not listed.
5. For each add-on listed in `addons`, read `${CLAUDE_PLUGIN_ROOT}/references/addons/<addon>.md`. Read no add-on file that is not listed, and do not bring up its frameworks.
6. Read `<design_dir>concept.md` and `<design_dir>pillars.md` if they exist, the core loop section of `main_doc`, and `<design_dir>core-loop.md` if it exists.
7. Reply in the user's language. Keep template headings in English.

## 2. Check the stage

If there are no pillars (no `pillars.md` and no pillars in `main_doc`), the loop is ahead of its stage. Say so.

- `light` or `standard`: say it once and continue.
- `strict`: stop and ask whether to skip ahead or run `/game-design-kit:design-pillars` first.

## 3. Start from what exists

- If `<design_dir>core-loop.md` exists, or `main_doc` already describes the loop, start from it and improve it instead of starting over. Cite the `main_doc` section you draw from.
- If the focus is `first session`, work on the First session section first; if it is `meta`, the Meta loop first; if it is a loop idea, start the Moment loop from it.
- If two sources disagree, list the conflict under Open questions as **Unresolved**. Never resolve it silently by picking one.

## 4. Fill the template

Fill `${CLAUDE_SKILL_DIR}/template.md` section by section. Follow the method's Working loop: at most 3 questions per message, each with a suggested default. Keep unknown facts as `TBD`; never invent them.

- **Moment, Session and Meta loop:** for each, the repeated action, its feedback, its reward or change of state, and the pillar it serves (`not written` if there are no pillars). Each loop must end in a reward or change of state. For the Meta loop, also ask why the player comes back. Use flow to check that challenge keeps up with skill across the levels, and SDT for what each loop gives competence, autonomy and relatedness.
- **First session:**
  - When play starts: take the target from each listed platform file's First session section, labelled Hypothesis. If `platforms` is empty, ask, with `TBD` as the default.
  - The teaching-order table: one new mechanic per row, taught in play where possible.
  - What is held back (extra currencies, menus, shop, ads) and when it appears.
  - The first win, and the likely quit point with the event that would show it.
- **Pillar check:** each loop against each pillar, ✓ or ✗ with a reason. With no pillars, write `not written`.
- **Open questions:** each with a decision label.

A platform target is a suggested default, never a fact and never a gate failure by itself.

## 5. Add-on prompts

Only for add-ons listed in `addons`:

- `economy`: the sources and drains of each loop, using the economy reference's questions.
- `f2p`: when money first appears and what comes before it (the f2p reference's timing questions), then the full dark-pattern check on the Meta loop and on everything held back in the first session.
- `premium`: what the player gets in the first hour, then the full Fair-value check (premium reference) on the first hour, the Meta loop and everything held back in the first session.
- `mastery`: what the Moment loop still teaches after hours of play.

Any question about money or return visits goes through the check of each enabled business-model add-on (method, Platforms and business model section).

## 6. Check the Core loop gate

Check the 3 Core loop gate items from the method's Stages section. List any that fail, ranked P1–P3, before showing the draft.

## 7. Show the draft and write

1. Show the full draft in chat.
2. After approval, write `<design_dir>core-loop.md`. If the file exists, show before/after first.
3. Never edit `main_doc` as a side effect. For each rule the loop settles or changes relative to `main_doc`, propose an Accepted row for `<design_dir>decisions.md` (Source `design-loop`, Decision text citing `core-loop.md`, pillar marks from the Pillar check) and append it after a yes; create the file from the template if needed (method, Decision log section). Say that `/game-design-kit:design-sync` folds them into `main_doc`. Change `main_doc` directly only if the user explicitly asks: before/after, approval, and the row logged as In GDD.
4. Apply `new_page_rule` only if the file is new and the rule is not empty. Run `build_check` only if it is not empty. See the method's Writing files section.
5. With `board: on`, follow the method's Board section; the three loop rings or a first-session timeline are good sketches.

## 8. Update the status

Propose the Core loop row update in `.claude/game-design.md` and a change-log line with today's date. Apply them after approval. Then suggest the next step: `/game-design-kit:design-mechanic` to look closer at a single mechanic, or the one question a stage-5 prototype should answer.

## 9. Strictness

- `light`: ask at most 1 question, fill the rest with defaults marked Hypothesis (including why the player comes back, which becomes a default, not an extra question), and skip the gate list in section 6.
- `standard`: ask the key questions and check the gate.
- `strict`: full gate check; the stage check in section 2 blocks until the user confirms.
