---
name: design-init
description: "Set up a project for game-design-kit: where design docs live, which add-ons apply, strictness."
argument-hint: "[optional: game name]"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Set up game-design-kit for this project

Argument (may be empty): $ARGUMENTS

## 1. Read the method

Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`. Follow its Working loop, Language and Writing files sections throughout. Reply in the user's language.

## 2. If the project is already set up

If `.claude/game-design.md` exists in the project root:

1. If its `kit_version` is below `0.2.0`, offer the upgrade first:
   - set `kit_version: 0.2.0`;
   - in the project's root `CLAUDE.md`, replace an existing `## Design and code` section (up to the next `## ` heading or the end) with `${CLAUDE_SKILL_DIR}/boundary-snippet.md`, placeholders filled in, shown as before/after;
   - if there is no such section, offer to add it, and say in one line that build sessions log design decisions only through it;
   - add one change-log line, e.g. "Upgraded to game-design-kit 0.2.0".
   Show every change and write only after a yes. Then do the 0.3.0 step (item 2), then any other change the user asked for.
   If `kit_version` is already `0.2.0` or later but the project's `CLAUDE.md` has no `## Design and code` section mentioning `decisions.md`, offer to add or replace it the same way, whatever the `kit_version`. If the user declines the section here or in section 8, add the change-log line "Design and code section declined" so `design-status` stops flagging it.
2. If `kit_version` is below `0.3.0` (after any 0.2.0 step above), offer the 0.3.0 upgrade: ask the platforms, business-model and board questions from section 4 (answers map as in section 5), then set `kit_version: 0.3.0` with the answers, show the frontmatter before/after, and add the change-log line "Upgraded to game-design-kit 0.3.0". The `CLAUDE.md` section does not change. Defaults: platforms = devices named in the concept or `main_doc`, else both; board default yes, as for a new project; business model = what `addons` imply (`f2p` present → free). Only add add-ons; remove one only if the user explicitly asks. If the user skips it, leave `kit_version` as it was so `design-status` keeps reporting the gap. If `board` is on, create the board files and make the `.gitignore` and allow-rule offers as in section 7. A requested settings change may be folded into the same before/after. Never migrate existing documents.
3. Show the current settings from its frontmatter as a short list.
4. Ask what to change. If the argument already says what to change, use it.
5. Show the frontmatter before/after and write it only after approval.
6. Apart from the upgrades above, change **only the frontmatter**. Keep the `# Design status` table and the `# Change log` exactly as they are, and add one change-log line describing the settings change.
7. Stop here. Do not redo the steps below.

## 3. Look for existing design work

Search the project for Markdown files that look like design documents (names or headings mentioning GDD, game design, design, concept, pillars, mechanics). Propose:

- `design_dir`: the folder where they live (default `design/`). Make sure the value ends with `/`, adding it if the user leaves it out.
- `main_doc`: the main design document (default `<design_dir>gdd.md`, which is created only if the user agrees).

## 4. Ask about the game

Ask in rounds of at most 3 questions, each with a suggested default. Skip anything the argument or existing docs already answer.

1. Game name and genre, in one line.
2. Single-player, or multiplayer / social? (default: single-player)
3. Does it have an economy: resources earned, stored and spent? (default: no)
4. How do players pay: free-to-play or live service, paid up front, both, or not decided yet? (default: not decided)
5. Which platforms: mobile, desktop or both? (default: both)
6. Is long-term replay or deep mastery a main goal? (default: no)
7. Do story or art carry much of the experience? (default: no)
8. Use the live design board? It shows sketches and options in a browser page while we work. (default: yes)
9. A build check command to run after writing pages, if any. (default: none)
10. A rule to apply when a new page is added, for example adding it to a docs navigation file. (default: none)
11. Strictness: `light`, `standard` or `strict`, explained in one line each from the method. (default: `standard`)

## 5. Map answers to add-ons

- multiplayer or social → `multiplayer`
- economy → `economy`
- free-to-play or live service → `f2p`; paid up front → `premium`; both → both; not decided → neither
- platforms → `platforms` (not an add-on; both → `[desktop, mobile]`); board yes → `board: on`, no → `board: off`
- replay or mastery → `mastery`
- story or art → `story-art`

Say in one plain line what each chosen add-on brings.

## 6. Draft the status table

Check the existing design docs against each stage's gate in the method's Stages section. For each stage give a status (Not started / Partial / Mostly done / Done / Ahead of stages), the evidence (file and section), and the next step. Do not guess: with no evidence, the stage is Not started.

## 7. Write the config

Build `.claude/game-design.md` from `${CLAUDE_SKILL_DIR}/config-template.md`, with the answers, `kit_version: 0.3.0`, the status table, and a change-log line with today's date. Put the game name in double quotes. Show the whole file and write it only after approval. If `board` is on, create the board files after that (covered by the same answer), following the method's Board section and the page template `${CLAUDE_PLUGIN_ROOT}/skills/design-board/board.html`, and give the path `.design-board/`. Then make the one-time `.gitignore` offer: if `.gitignore` does not already list `.design-board/`, offer to add the line `.design-board/`, show it, and write it only after a separate yes (the config answer does not cover it). If declined, add the change-log line "Board .gitignore declined". Then make the one-time allow-rule offer: offer to add an allow rule for `.design-board/` to the project's `.claude/settings.local.json`: show the exact entry `{ "permissions": { "allow": ["Edit(.design-board/**)"] } }` (merged into any existing file) and write it only after a separate yes; if declined, add the change-log line "Board allow rule declined" and do not offer again (the skills' `Edit(.design-board/**)` permission holds only while a kit command runs, so board writes in later turns may prompt without it).

If `main_doc` does not exist yet, offer to create a skeleton for it: a title and empty `## Concept`, `## Pillars`, `## Core loop` and `## Open questions` sections. Show it first and write it only after a yes. If the user says no, leave `main_doc` as a path that later commands treat as empty.

## 8. Offer the design/code boundary

Offer to append `${CLAUDE_SKILL_DIR}/boundary-snippet.md` to the project's root `CLAUDE.md`, with `<main_doc>` and `<design_dir>` replaced by the real paths. Say in one line that this section is how build sessions record design decisions in the decision log. Show the exact text first. Write it only after a yes. If `CLAUDE.md` already has a `## Design and code` section, say so and do not add a second one. If the user declines, add the change-log line "Design and code section declined".

## 9. Suggest the next step

Name the first stage that is not Done and the command that helps with it, for example `/game-design-kit:design-concept`. Mention `/game-design-kit:design-status` for checking progress at any time.
