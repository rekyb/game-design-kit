---
name: design-sync
description: "Review the decision log's Pending entries and fold Accepted decisions into the main design document in one approved batch."
argument-hint: "[optional: 'review' to only review Pending entries]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Sync the decision log into the main doc

Argument (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`, especially its Decision log section.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Read `<design_dir>decisions.md`. If it does not exist, or has no Pending and no Accepted rows, say there is nothing to sync and stop. Write nothing.
4. Read the pillars (`<design_dir>pillars.md`, else the pillars in `main_doc`) and `main_doc`.
5. Reply in the user's language. Status values stay in English.

## 2. Review the Pending entries

Skip this step if there are no Pending rows.

1. Say how many rows are Pending and Accepted, and how many Pending rows carry a ✗.
2. Go through the Pending rows oldest first, in groups of up to 3 per message (`light` strictness: 1 per message). For each row show the decision, its source and its pillar marks, and offer:
   - **accept** → Accepted;
   - **change** → the user gives new text; the row becomes Accepted with the new Decision text and Source `design-sync`;
   - **drop** → Dropped.
   For a row with a ✗, also offer:
   - **accept as an exception** → Accepted, with ` · exception` appended to its Pillars cell;
   - **review the pillar** → the row stays Pending; suggest `/game-design-kit:design-pillars review` after this sync.
   Give a recommendation first, with one line on why. The user can answer "ok" to take all recommendations in the group.
3. Show the changed rows before/after and write them to `decisions.md` only after a yes. Continue with the next group.

If the argument is `review`, stop after this step.

## 3. Fold the Accepted entries

1. Collect every Accepted row, including ones just accepted.
2. Draft **one before/after** for `main_doc` covering all of them:
   - put each rule in the section where it belongs; where it replaces or contradicts a rule already there, show the replacement;
   - keep unknown values `TBD`; never invent numbers;
   - list rows marked ` · exception` under the main doc's Open questions as accepted exceptions to the named pillar, labelled Accepted.
3. If `main_doc` does not exist, say so once and offer to create it with the accepted rules, following the method's Writing files section.
4. Write `main_doc` only after the user approves the before/after. Then set those rows to `In GDD` in `decisions.md`.
5. If the user rejects the fold, change nothing. If they reject part of it, fold only the approved rows; the rest stay Accepted.

## 4. Writing rules

- Apply `new_page_rule` only if the file is new (for example `main_doc` created in step 3) and the rule is not empty. Run `build_check` only if it is not empty, and report its result. See the method's Writing files section.
- Never change rows that are Dropped or In GDD.

## 5. Update the status

Propose a change-log line in `.claude/game-design.md` (for example "Synced 4 decisions into the GDD"), and any status-table rows whose evidence the new `main_doc` content changes. Apply them after approval. If any row was left Pending for a pillar review, name `/game-design-kit:design-pillars review` as the next step.
