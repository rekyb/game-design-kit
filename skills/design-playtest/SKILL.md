---
name: design-playtest
description: "Turn raw playtest notes into a report: observed versus said, ranked issues traced through MDA, and single-change fixes."
argument-hint: "<raw notes or a file path>"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Write up a playtest (stage 6)

Notes or file path: $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Read `${CLAUDE_PLUGIN_ROOT}/references/core/rite.md`. For each add-on listed in `addons`, read `${CLAUDE_PLUGIN_ROOT}/references/addons/<addon>.md`. Read no add-on file that is not listed.
4. Read `<design_dir>pillars.md` if it exists, `<design_dir>concept.md` if it exists, and `main_doc`.
5. If the argument is a file path, read that file. If the argument is empty, ask the user to paste their notes, and wait.
6. Reply in the user's language.

## 2. Sort the notes

- Find the question the playtest set out to answer. If the notes do not say, ask, with a suggested default.
- Split the notes into **Observed** (what testers did) and **Said** (what testers said). If a note is unclear, put it under Said.
- Analytics data (funnels, drop-off, session length) may come with the notes or alone. Put it under Observed, marked `(data)`.
- Count how many testers hit each problem.

## 3. Rank and trace the issues

- Rank each issue P1–P3 using the method's Labels section. An issue backed only by `(data)` is at most P2 until a watched session confirms why.
- Trace each issue backwards, A → D → M: which feeling, caused by which behaviour, caused by which rule. Give each trace an evidence label; a trace not seen directly is Inferred.

## 4. Propose fixes

- Propose at most 3 changes. Each is a **single change** to one rule, aimed at one issue, labelled Hypothesis.
- Tester suggestions are clues to the problem, not instructions. Players are right about the problem and usually wrong about the solution.
- If an issue's cause is clear and the fix is cheap, recommend fixing it before the next tester (RITE). If the cause is unclear, recommend testing more before changing anything.

## 5. Compare with the intended feeling

Compare what testers showed with the intended feeling in the concept and the primary aesthetics in the pillars. Say plainly where they match and where they do not.

## 6. Show the draft and write

1. Fill `${CLAUDE_SKILL_DIR}/template.md` and show the full draft in chat.
2. After approval, write `<design_dir>playtests/YYYY-MM-DD-<topic>.md`, using today's local date and an English kebab-case topic.
3. Do not change `main_doc` or any spec. For each fix the user accepts, append an Accepted row to `<design_dir>decisions.md` (Source `design-playtest`), after showing the rows and getting a yes; create the file from the template if needed (method, Decision log section). Say that `/game-design-kit:design-sync` folds them into `main_doc`. Change `main_doc` directly only if the user explicitly asks: before/after, approval, and the row logged as In GDD.
4. Apply `new_page_rule` only if the file is new and the rule is not empty. Run `build_check` only if it is not empty. See the method's Writing files section.

## 7. Update the status

Check the Playtest gate from the method. Propose the Playtest row update in `.claude/game-design.md` and a change-log line, and any other stage the results send the user back to (for example, Pillars). Apply them after approval.
