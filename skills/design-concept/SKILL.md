---
name: design-concept
description: "Write the game's concept statement: hook, player, who it is not for, and the intended feeling."
argument-hint: "[optional: one-line idea]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Design the concept (stage 1)

Argument (may be empty): $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. If `story-art` is in `addons`, also read `${CLAUDE_PLUGIN_ROOT}/references/addons/story-art.md`. Read no other add-on file.
4. Reply in the user's language.

## 2. Start from what exists

- If the argument has an idea, start from it.
- If `<design_dir>concept.md` exists, or `main_doc` already has a concept, read it and work on improving it instead of starting over.
- Otherwise, ask for the idea in one line.

## 3. Fill the template

Use `${CLAUDE_SKILL_DIR}/template.md`. For each section the material does not answer yet, ask. Follow the method's Working loop: at most 3 questions per message, each with a suggested default. In `light` strictness, ask at most 1 question and fill the rest with defaults marked Hypothesis.

Section guidance:

- **Hook:** one or two sentences. If it takes more, offer 2–3 shorter versions with a recommendation. Run the 5-second test: could someone see the hook in 5 seconds of play? If not, flag it P3 with a shorter-hook suggestion.
- **Player / Not for:** concrete people and play habits, not demographics alone. Ask when and where they play. If `platforms` is empty and the answer names a device, add one line suggesting `/game-design-kit:design-init` to set `platforms`; never edit the config yourself.
- **Feeling:** say it with MDA's kinds of fun (method, MDA section). Recommend 1–3; if the user names more, ask which lead.
- **References:** optional; ask once, accept "none".
- **Open questions:** anything undecided, with a decision label.

Keep unknown facts as `TBD`. Do not invent details the user has not given.

## 4. Check the Concept gate

Check the 3 Concept gate items from the method's Stages section. List any that fail, ranked P1–P3, before showing the draft.

## 5. Show the draft and write

1. Show the full draft in chat.
2. After approval, write `<design_dir>concept.md`. If the file exists, show before/after first.
3. If the concept should also appear in `main_doc`, propose that change as before/after; `main_doc` is changed only after approval.
4. Apply `new_page_rule` only if the file is new and the rule is not empty. Run `build_check` only if it is not empty. See the method's Writing files section.

## 6. Update the status

Propose the Concept row update in `.claude/game-design.md` and a change-log line with today's date. Apply them after approval. Then suggest `/game-design-kit:design-pillars` as the next step.
