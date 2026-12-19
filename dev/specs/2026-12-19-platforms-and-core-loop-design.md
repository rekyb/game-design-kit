# Platforms, first session and design-loop (0.3.0): design

Date: 2026-12-19. Branch: `feat/0.3.0`. Companion design: `2026-12-19-design-board-design.md` (same release).

## Intent

Make the kit give platform-aware advice for mobile and desktop games, paid or free, and give the first session a proper home.

The trigger was a talk on mobile retention (a caption transcript of a public video; not part of the kit). It argued that players decide in the first minutes, that a tutorial should be built into play rather than placed before it, that game feel (feedback on every action) keeps players more than content does, that analytics show where players quit, and that monetization should arrive only after the player is hooked. Checked against the kit:

- The kit has no home for the first session. Stage 4 (Core loop) is where it belongs, and stage 4 has no command.
- Game feel is filed under "P3: polish", the lowest priority.
- Playtesting is RITE only. There's no way to use analytics data as evidence.
- The `f2p` add-on asks whether a money feature is ethical, but not when it should appear.
- The kit knows nothing about platform. Mobile and desktop differ in the first session, session length, input and feedback channels.
- Paid games have no guidance. `f2p` covers free games only.

The designer uses the kit on their own games, mobile and desktop, paid and free.

## Goals

- A designer can set the platforms (`mobile`, `desktop`, or both) and the business model (free, paid, or both), and the kit's questions and defaults change with them.
- Stage 4 gets a command, `design-loop`, that writes the core loop at three levels and a First session plan.
- Specs describe feedback for every player action, and name what to measure.
- Playtest reports can use analytics data as evidence, labelled as such.
- Free games get monetization-timing questions. Paid games get a new `premium` add-on.

## Non-goals

- Console, VR or handheld as named platforms. Browser games count as `desktop`, or as `mobile` when played on phones.
- Marketing, store pages, ads for user acquisition, choosing an analytics tool.
- Commands for Research, Scope and Handoff.
- Logging feedback or polish work in the decision log. Feedback is not a rule.

## Anti-goals (failure even if it works)

- **The kit becomes a mobile kit.** With `platforms` empty, every command behaves as in 0.2.0, except for the new spec sections, the reworded P3 and `design-loop` existing.
- **Retention advice turns manipulative.** Every new money or return-visit question goes through the dark-pattern check (`f2p`) or the new fair-value check (`premium`). Nothing from the talk's "trick the player" framing enters the kit.
- **Platform defaults read as facts.** Target times ("playing within N seconds") are suggested defaults labelled Hypothesis, never gate failures on their own.
- **Real project names in the repo.** The example stays Lantern Keeper.

## Constraints

- Every skill stays `disable-model-invocation: true`, `allowed-tools: Read`, at most 120 lines.
- Reference files stay at most 80 lines. `method.md` stays at most 200 lines.
- The method's rules still apply: working loop, labels, language, Writing files, decision log, add-on rule ("never mention an add-on's frameworks unless it is enabled"). Platform files follow the same rule: never bring up a platform's advice unless it is in `platforms`.
- 0.2.0 projects need a clear upgrade path through `design-init`.
- `tests/check.sh` and `tests/smoke.sh` keep passing and are extended.

## Approaches considered

- **A. Fold everything into what exists.** No new command. First session becomes guiding questions in `design-status`. Rejected: the biggest gap still has no command to walk through it.
- **B. A, plus a new `design-loop` command for stage 4.** *Chosen by the designer.* Stage 4 goes from guiding questions to a supported stage, and most of the talk's advice lands there.
- **C. Platforms as add-ons (`mobile`, `desktop`).** Rejected: add-ons are optional frameworks, a platform is a fact about the project. It blurs add-on meaning and is easy to forget to switch on.

## Decided by the designer

1. Approach B: a `design-loop` command for stage 4 with a First session section.
2. The kit supports mobile and desktop, each paid or free.
3. Platform is a config setting, not an add-on.
4. The business model is separate from the platform: free uses `f2p`, paid uses a new `premium` add-on, a hybrid uses both.

## The design

### Config

`.claude/game-design.md` frontmatter gains one key and a new version:

```yaml
kit_version: 0.3.0
platforms: []              # any of: mobile, desktop. Empty = no platform advice
addons: []                 # any of: story-art, multiplayer, economy, f2p, premium, mastery
```

(The `board` key comes from the companion design.)

### Platform references

New folder `references/platforms/` with `mobile.md` and `desktop.md`. Each has 4 sections and stays at most 80 lines:

- **First session:** what players expect in the first minutes, and the suggested default target.
  - Mobile: playing within seconds of launch, no main menu or separate tutorial level before first play, one mechanic at a time, a first win early, a minimal interface that grows.
  - Desktop: a title menu is normal, first real play within a minute or two; for paid games the first hour decides refunds and reviews.
- **Sessions:** typical session shape. Mobile: short, interruptible, often one-handed, so the meta loop carries return visits. Desktop: longer sessions, more setup tolerated.
- **Input and feedback:** the channels a Feedback table should cover. Mobile: touch, thumb reach, haptics, audio often muted. Desktop: mouse, keyboard, controller, audio usually on.
- **Watch out:** the platform's common traps (mobile: menus and currencies shown before play, ads before the hook; desktop: long unskippable intros, tutorials that teach everything up front).

Commands read a platform file only when it is in `platforms`, and never mention the other platform's advice.

### `premium` add-on

New `references/addons/premium.md`, the paid-game counterpart of `f2p`, with the same 5 sections as `f2p.md` (In one line, Use it when, Questions to ask, Watch out, Fair-value check), at most 80 lines.

- Topics: the first hour shows the hook (stores often allow refunds after short play; the builder states one current example with its source and "at time of writing"); demos (what slice, where it ends); what drives reviews and when players leave them; price against content and the anchor it sets; updates and paid add-ons.
- **Fair-value check**, answered yes or no; any yes is P1 unless the user accepts it with a written reason, as in `f2p`:
  1. Is play padded so players pass the refund window before they can judge the game?
  2. Is content cut from the base game only to sell it back later?
  3. Does the store page or trailer show things the game doesn't have?
  4. In a paid game, is progress also sold, so that paying players hit a paywall?
  5. Are rewards tied to leaving a review or rating?

### `f2p` changes

Section count and the 80-line limit stay.

- **Questions to ask** gains monetization timing: when do the first ad and the shop appear compared with the first-session win? Are ads opt-in rewards the player chooses, or interruptions? What does a player who never pays still get?
- **Dark-pattern check** gains item 6, **Notification pressure:** do return prompts (push notifications, emails) come more often than the player chose, or can they not be turned off easily?

### `references/method.md`

- **Stages, stage 4:** the deliverable becomes "a loop description at three levels and a first-session plan". The gate stays 3 items:
  1. all three loop levels are described, each ending in a reward or change of state;
  2. each loop serves at least one pillar;
  3. the first session is planned: when play starts, the order mechanics are taught one at a time, and the first win.
- **Priorities:** P3 becomes "minor; fix when convenient." Add one line: "Missing or unclear feedback on a core player action is at least P2."
- **New section, Platforms and business model** (about 8 lines): what `platforms` does; read `references/platforms/<platform>.md` for each listed platform and never bring up an unlisted one; platform targets are defaults labelled Hypothesis; `f2p` and `premium` are the business-model add-ons and can both be on.
- **Labels:** one line under evidence labels: analytics data counts as Observed, marked `(data)`; it shows where players stop, not why, so pair it with a watched session before ranking a fix P1.
- **Decision log, Source list** gains `design-loop`. The "who writes rows" table gains `design-loop`: the loop settles or changes a rule relative to `main_doc` → Accepted.

### New command `design-loop` (stage 4)

`skills/design-loop/SKILL.md` and `template.md`. Argument: optional focus (`first session`, `meta`, or a loop idea).

1. Read the method, the config (stop without it, as the others do), `core/flow.md`, `core/sdt.md`, each listed platform file, each listed add-on file, `concept.md`, `pillars.md`, `main_doc` (its core loop section) and an existing `<design_dir>core-loop.md`.
2. Stage check: without pillars the loop is ahead of its stage; flag or block by strictness, as `design-spec` does.
3. Fill the template in rounds of at most 3 questions with defaults. Template sections (6):
   - **Moment loop** (seconds): the repeated action, its feedback, its reward or change of state, the pillar it serves.
   - **Session loop** (one level, run or match): same fields.
   - **Meta loop** (between sessions): same fields, plus why the player comes back.
   - **First session:** when play starts (target from the platform file, as Hypothesis; with `platforms` empty, ask, with `TBD` as the default); a teaching-order table `| When | What the player meets | How it is taught | Win |`, one new mechanic per row; what is held back and when it appears (extra currencies, menus, shop, ads); the first win; the likely quit point and the event that would show it.
   - **Pillar check:** each loop against each pillar, ✓ or ✗ with a reason.
   - **Open questions:** with decision labels.
4. Add-on prompts: `economy` → sources and drains of each loop; `f2p` → monetization timing questions and the dark-pattern check on the meta loop and anything held back; `premium` → the first hour and the fair-value check; `mastery` → what the moment loop still teaches after hours.
5. Check the stage-4 gate; list failures ranked P1–P3 before the draft.
6. Show the draft; after approval write `<design_dir>core-loop.md` (before/after if it exists); apply `new_page_rule` / `build_check` per Writing files; propose Accepted decision-log rows for rules the loop settles or changes; propose the Core loop status row and a change-log line.
7. Suggest the next step: `/game-design-kit:design-mechanic` for a single mechanic, or a prototype question for stage 5.

In `light` strictness: one question at most, defaults marked Hypothesis, no gate list.

### Changes to other commands

- **`design-init`:**
  - Question list: replace question 4 with "How do players pay: free-to-play or live service, paid up front, both, or not decided yet? (default: not decided)", mapping free → `f2p`, paid → `premium`, both → both. Add "Which platforms: mobile, desktop or both? (default: both)". (The board question comes from the companion design.)
  - Writes `kit_version: 0.3.0`.
  - Upgrade: a project below `0.3.0` (after any 0.2.0 upgrade step) is offered: ask the platforms, business-model and board questions, then set `kit_version: 0.3.0` with the answers, show the frontmatter before/after, add the change-log line "Upgraded to game-design-kit 0.3.0". The `CLAUDE.md` section does not change in 0.3.0.
    - Platforms default: the devices named in the concept or `main_doc` if any, else "both".
    - Business model default: what the existing `addons` imply (`f2p` present → free). The upgrade only adds add-ons; it removes one only if the user explicitly asks.
    - If the user skips the upgrade, `kit_version` stays as it was, so `design-status` keeps reporting the gap.
  - Existing documents are never migrated automatically (see Existing documents).
- **`design-status`:** Core loop maps to `/game-design-kit:design-loop`; it leaves the "conversation" list and its save-to-`core-loop.md` offer (the file name stays mentioned as the loop's deliverable). New gap: `kit_version` below `0.3.0` → P3 "platform advice not set up", fix `/game-design-kit:design-init`. The 0.2.0 P1 rule stays. The report stays at 15 lines or fewer.
- **`design-concept`:** Hook guidance adds the 5-second test: could someone see the hook in 5 seconds of play? If not, flag it P3 with a shorter-hook suggestion. Player guidance already asks when and where they play; when `platforms` is empty and the answer names a device, the reply adds one line suggesting `/game-design-kit:design-init` to set `platforms`. Only `design-init` edits the config frontmatter. The template keeps 6 sections.
- **`design-mechanic`:** Core checks gain **Platform fit** when `platforms` is set: one line per listed platform on input, session length and feedback channels. No new section label.
- **`design-spec`:** reads listed platform files. Template: `## What the player sees` becomes `## Feedback`: one line on how the rule shows itself, then `| Player action | Visual | Audio | Touch / haptic | Feeling |`, with channels from the platform files (no haptic column when only `desktop` is listed). New `## Analytics`: events to log, one success metric, and the drop-off question it answers, or "None: <reason>". Template goes from 7 to 8 sections. Ready-for-dev gate gains: every player action in Rules has a Feedback row; Analytics is filled or says why not.
- **`design-playtest`:** accepts analytics data (funnels, drop-off, session length) with or alongside notes. It goes under Observed marked `(data)`. An issue backed only by data is at most P2 until a watched session confirms why. Template headings unchanged (7).
- **`design-pillars`, `design-sync`:** no change.

### Existing documents after an upgrade

- Specs written under 0.2.0 keep `## What the player sees` and lack `## Analytics`. `design-spec` treats `What the player sees` as the Feedback section. A spec already marked Ready for dev keeps its status. When `design-spec` is run on an old spec, it offers to add the new sections as part of its normal before/after.
- A stage marked Done before the upgrade that fails only a new 0.3.0 gate item (for example, Core loop without a first-session plan) is reported by `design-status` as a P2 gap pointing to `design-loop first session`, not as a stage downgrade. The stage's status changes only if the user approves it, as today.

### Example, docs and release

- `examples/lantern-keeper/.claude/game-design.md`: `kit_version: 0.3.0`, `platforms: [desktop, mobile]` (its concept already says "on PC or phone"), `addons: [economy]` unchanged.
- `README.md`: command table and typical order gain `design-loop`; Config reference gains `platforms`; Frameworks gains `premium` and a line on platforms; stage 4 leaves the "no command yet" line.
- `docs/commands.md`: new `## design-loop`; notes on the spec and playtest changes. `docs/configuration.md`: `platforms`, `premium`, "Upgrading from 0.2.0". `docs/workflow.md`: stage 4 rewritten around `design-loop`. `docs/concepts.md`: First session, Feedback, analytics evidence.
- `CHANGELOG.md` 0.3.0 entry; `plugin.json` version `0.3.0`.

### Tests

- `tests/check.sh`, a new task block (11):
  - `design-loop` passes `skill_checks`; its template has 6 sections and mentions `First session`.
  - `references/platforms/mobile.md` and `desktop.md` exist, have 4 sections, at most 80 lines.
  - `premium.md` has 5 sections, at most 80 lines, and a `Fair-value check`; `f2p.md` mentions `Notification pressure`.
  - Spec template has 8 sections including `## Feedback` and `## Analytics` (update T7 from 7).
  - Method mentions `platforms/`, `(data)`, and the new P2 feedback line; method section count updated (with the board section from the companion design).
  - Config template and fixture are `0.3.0` and have `platforms:`; init mentions `below \`0.3.0\``; status maps Core loop to `design-loop`.
  - Update F4: `core-loop.md` is still named in `design-status`.
  - README, docs and CHANGELOG mention `design-loop` and 0.3.0; plugin version 0.3.0.
- `tests/smoke.sh` / `smoke.md`, new runs:
  - `design-loop` in the example: asks or drafts; mentions First session; no Write, Edit or Bash; `design/gdd.md` unchanged.
  - Approved `design-loop` write: second turn approves; `design/core-loop.md` written; gdd unchanged.
  - `design-spec fog spread`: the draft has Feedback and Analytics (extends run 6).
  - `design-status` in a copy set to `kit_version: 0.2.0` with the `CLAUDE.md` section present: names the 0.3.0 upgrade gap and `design-init`.
  - Run 4 still suggests `design-pillars`.

## Left to the builder

- Exact wording of the platform files, `premium.md`, the new method lines and the `design-loop` skill, in the kit's plain style and within the length limits.
- The current refund-window example and its source for `premium.md`.
- How the smoke runs are staged and the order of tasks in the plan.

## Calls made without asking (check these)

- Browser games count as `desktop` (or `mobile` when played on phones); no separate platform.
- `platforms` defaults to "both" when asked at init, and to empty (no platform advice) for upgraded projects until answered.
- `What the player sees` is merged into the new `Feedback` section instead of kept beside it.
- The stage-4 gate stays at 3 items; the first-session item replaces nothing, the first two items are merged.
- Analytics-only issues are capped at P2 until a watched session confirms why.
- The 0.3.0 upgrade gap is P3, not P1: nothing breaks without it.
- Platform target times are Hypothesis defaults, never gate failures by themselves.
- Only `design-init` sets `platforms`; `design-concept` suggests it in one line.
- The 0.3.0 upgrade only adds add-ons, defaults platforms from the concept, and bumps `kit_version` only when accepted.
- Old specs and stages are not migrated: old specs keep working, new-gate gaps on Done stages are P2.
- `premium`'s fair-value check runs wherever `f2p`'s dark-pattern check runs (`design-mechanic`, `design-spec`, `design-loop`).
- The smoke "set back to an old version" setups use a pattern that matches any version, since the example moves to 0.3.0.
