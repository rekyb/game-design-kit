---
name: design-spec
description: "Write a feature spec with rules, tunable numbers, edge cases and open questions, and check if it is ready for development."
argument-hint: "<feature name>"
disable-model-invocation: true
allowed-tools: Read, Edit(.design-board/**)
---

# Write a feature spec (stage 7)

Feature: $ARGUMENTS

## 1. Read the method and the config

1. Read `${CLAUDE_PLUGIN_ROOT}/references/method.md`.
2. Read `.claude/game-design.md` in the project root. If it does not exist, stop: tell the user to run `/game-design-kit:design-init` first, and write nothing.
3. For each add-on listed in `addons`, read `${CLAUDE_PLUGIN_ROOT}/references/addons/<addon>.md`. Read no add-on file that is not listed.
   For each platform listed in `platforms`, read `${CLAUDE_PLUGIN_ROOT}/references/platforms/<platform>.md`. Read no unlisted platform file.
4. Read `<design_dir>pillars.md` if it exists, and the sections of `main_doc` that mention this feature.
5. If the argument is empty, ask which feature to spec, with a suggestion drawn from `main_doc`, and wait.
6. Reply in the user's language.

## 2. Check the stage

If there are no pillars (no `pillars.md` and no pillars in `main_doc`), the spec is ahead of its stage. Say so.

- `light` or `standard`: say it once and continue.
- `strict`: stop and ask whether to skip ahead or run `/game-design-kit:design-pillars` first.

## 3. Gather what exists

- Pull every rule about this feature from `main_doc`, citing sections.
- If `<design_dir>specs/<feature>.md` already exists, start from it. A spec written before 0.3.0 has `## What the player sees` and no `## Analytics`: treat `What the player sees` as its Feedback section. When you rewrite such a spec, offer to add the new sections as part of the usual before/after. A spec already marked Ready for dev keeps its status.
- If two sources disagree, list the conflict under Open questions as **Unresolved**. Never resolve it silently by picking one.

## 4. Fill the gaps

Fill `${CLAUDE_SKILL_DIR}/template.md` section by section. Ask for what is missing, at most 3 questions per message, each with a suggested default.

- Every number goes in the Numbers table with a baseline, a tuning range and a source. An unknown value stays `TBD`; never invent one.
- Edge cases: ask about limits, zero values, two rules firing at once, and unexpected player actions.
- If `economy` is enabled, check the feature's resource flow with the economy reference's questions. If `f2p` is enabled and the feature touches money, time pressure or return visits, run the dark-pattern check; if `premium` is enabled and it touches price or content value, run the Fair-value check.
- Feedback: one line on how the rule shows itself, then a row per player action in Rules, using the channels from the listed platform files. Keep the haptic column only when `mobile` is listed: with only `desktop` listed, there is no haptic column. With `platforms` empty, keep all channels.
- Analytics: the events to log, one success metric, and the drop-off question it answers. If none fits, write "None: <reason>".

## 5. Show the draft and write

1. Show the full draft in chat.
2. After approval, write `<design_dir>specs/<feature>.md`, with `<feature>` in English kebab-case. If it exists, show before/after first.
3. Never edit `main_doc` as a side effect. For each rule the spec settles or changes relative to `main_doc` (new, or different from what `main_doc` says), propose an Accepted row for `<design_dir>decisions.md` (Source `design-spec`, Decision text citing `specs/<feature>.md`) and append it after a yes; create the file from the template if needed (method, Decision log section). Say that `/game-design-kit:design-sync` folds them into `main_doc`. Change `main_doc` directly only if the user explicitly asks: before/after, approval, and the row logged as In GDD.
4. Apply `new_page_rule` only if the file is new and the rule is not empty. Run `build_check` only if it is not empty. See the method's Writing files section.

## 6. Report the ready-for-dev gate

Report whether the spec can be marked **Ready for dev**:

- every rule is stated precisely;
- every number has a baseline and a tuning range, and no `TBD` remains;
- edge cases are covered;
- every player action in Rules has a Feedback row;
- Analytics is filled or says why not;
- no open question is Unresolved;
- the feature has been prototyped or playtested, or the user accepts the risk.

List what fails, ranked P1–P3. Set `## Status` to the highest status the spec actually meets, except that a spec already marked Ready for dev keeps it: list the new gate items it fails (Feedback rows, Analytics) as P3 gaps, or P2 where a core player action has no feedback at all (method, Priorities), instead. Then propose the Specs row update in `.claude/game-design.md` and a change-log line; apply after approval.
