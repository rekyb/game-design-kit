---
name: design-pillars
description: "Define the game's 3-5 design pillars, primary aesthetics and anti-goals, or review existing pillars."
argument-hint: "[optional: 'review' or a draft pillar]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Design the pillars (stage 2)

Argument (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. For each add-on listed in `addons`, read `${CLAUDE_PLUGIN_ROOT}/references/addons/<addon>.md`. Read no add-on file that is not listed, and do not bring up its frameworks.
4. Reply in the user's language.

## 2. Check the stage

Read `<design_dir>concept.md` if it exists, and `main_doc`.

- If there is no concept (no concept file and no concept in `main_doc`), the work is ahead of its stage. Say so.
  - `light` or `standard`: say it once and continue.
  - `strict`: stop and ask whether to skip ahead or run `/game-design-kit:design-concept` first.
- If the argument is `review`, or pillars already exist in `<design_dir>pillars.md` or `main_doc`, review them against step 5's rules instead of starting over.
- If the argument is a draft pillar, start from it.

## 3. Choose the primary aesthetics

From the concept's feeling, recommend 2–3 of MDA's kinds of fun (method, MDA section) as primary. Let the user choose.

## 4. Write 3–5 pillars

Follow the Working loop: at most 3 questions per message, with defaults. Offer candidate pillars with a recommendation. Each pillar is a short statement of the experience the game promises.

## 5. Test each pillar

For every pillar, require **a feature it would reject**: a plausible feature that a team might want and that this pillar rules out.

- If no such feature can be named, label the pillar **too vague** and offer a sharper version.
- Check each pillar against the primary aesthetics. A pillar that serves none of them is flagged P2.
- Write one decision test per pillar: a yes/no question to ask of any new feature.

## 6. Write the anti-goals

Ask what the game deliberately is not. Offer 2–3 candidates drawn from the concept's "Not for" section.

## 7. Show the draft and write

1. Fill `${CLAUDE_SKILL_DIR}/template.md` and show the full draft in chat.
2. After approval, write `<design_dir>pillars.md`. If it exists, show before/after first.
3. Any change to `main_doc` (for example, replacing draft pillars there) is shown as before/after and made only after approval.
4. Apply `new_page_rule` only if the file is new and the rule is not empty. Run `build_check` only if it is not empty. See the method's Writing files section.

## 8. Update the status

Check the Pillars gate from the method. Propose the Pillars row update in `.claude/game-design.md` and a change-log line with today's date; apply after approval. Suggest the next step: Research and Core loop happen in conversation, and `/game-design-kit:design-mechanic` tests single mechanic ideas against the new pillars.
