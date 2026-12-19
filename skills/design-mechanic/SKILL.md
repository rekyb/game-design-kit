---
name: design-mechanic
description: "Analyze one mechanic idea through MDA, the core checks, enabled add-ons and the pillars, and give a verdict."
argument-hint: "<mechanic idea in a sentence>"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Analyze a mechanic

Mechanic idea: $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. Read `${CLAUDE_PLUGIN_ROOT}/references/core/flow.md` and `${CLAUDE_PLUGIN_ROOT}/references/core/sdt.md`. For each platform listed in `platforms`, read `${CLAUDE_PLUGIN_ROOT}/references/platforms/<platform>.md`. Read no unlisted platform file.
4. For each add-on listed in `addons`, read `${CLAUDE_PLUGIN_ROOT}/references/addons/<addon>.md`. Read no add-on file that is not listed, and do not bring up its frameworks (for example, no player types in a game without the `multiplayer` add-on).
5. Read `<design_dir>pillars.md` if it exists, and `main_doc`.
6. Reply in the user's language. Keep the section labels below in English; write their content in the user's language.

## 2. Make sure the idea is clear

If the argument is empty or too vague to state as a rule, ask **one** question with a suggested default, and wait. Do not analyze a guess.

## 3. Reply in chat with these sections

Write the reply in chat only. Write no files unless the user asks.

1. **Rule (M):** the mechanic stated as a precise rule, with numbers if given. Unknown numbers stay `TBD`.
2. **Likely play (D):** 2–4 dynamics players will likely show. Include at least one degenerate strategy (an exploit or dominant strategy that would flatten play). Give each an evidence label (Observed / Inferred / Assumed), and mark Inferred and Assumed ones **Needs playtest**.
3. **Feeling (A):** the feelings these dynamics produce, in MDA's kinds of fun, and whether they match the primary aesthetics.
4. **Core checks:**
   - Flow: does challenge track skill, or does this push players toward anxiety or boredom?
   - SDT: what it does for competence, autonomy and relatedness.
   - Platform fit (only when `platforms` is set): one line per listed platform on input, session length and feedback channels; session-length or timing targets are Hypothesis.
5. **Add-on checks:** one short check per add-on listed in `addons`, using the questions from its reference file. For `f2p`, run the full dark-pattern check; for `premium`, run the Fair-value check. If `addons` is empty, write "No add-ons enabled."
6. **Pillar fit:** for each pillar, supports / neutral / works against, with one line why. If there is no `pillars.md`, use the principles in `main_doc` and say that pillars are not written yet.
7. **Clashes:** conflicts with rules already in `main_doc`, citing the section. Write "None found" if there are none.
8. **Cheapest test:** the one question a prototype should answer, and the cheapest prototype that answers it (paper, cards, spreadsheet, grey box).
9. **Verdict:** keep / change / drop, labelled **Hypothesis**, with the smallest change if the verdict is "change".

## 4. Strictness

- `light`: give only sections 1, 2, 8 and 9.
- `standard` and `strict`: give all sections.
- `strict`: if pillars are not written yet, say that this analysis is ahead of its stage, and ask whether to continue before section 6.

## 5. After the reply

Do not change `main_doc`.

- Only when the verdict is keep, end with one line offering to log the mechanic as Accepted in `<design_dir>decisions.md`. On a yes, append the row (Source `design-mechanic`, pillar marks from section 6), creating the file from the template if needed (method, Decision log section). Then say in one line that `/game-design-kit:design-sync` folds it into `main_doc`.
- For a change or drop verdict, make no offer.
- You may also offer to draft a spec with `/game-design-kit:design-spec`.
- Change `main_doc` directly only if the user explicitly asks: show a before/after, write it after approval, and log the row as In GDD.
