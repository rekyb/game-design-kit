# game-design-kit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a reusable, game-agnostic Claude Code plugin that guides one designer through designing any game, from concept to ready for development, using MDA and a 9-stage process.

**Architecture:**
- A local plugin whose folder is also its own one-plugin marketplace.
- All guidance lives in 7 user-invoked skills plus shared reference files; nothing is loaded until a command runs.
- Everything about a specific game (paths, enabled add-ons, strictness, stage status) lives in that project's `.claude/game-design.md`, written by `/game-design-kit:design-init`. The plugin itself never mentions any real project.

**Tech Stack:** Claude Code 2.1.x plugins (`.claude-plugin/plugin.json`, `marketplace.json`, `skills/<name>/SKILL.md`), Markdown only. No scripts or runtime dependencies.

**Spec:** Agreed in conversation on 2026-12-08 and recorded under "Decisions" below. Background:
- the benchmark of existing plugins: `C:\projects\project-siren\docs\temp\2026-12-08-plugin-benchmark.md`
- the framework guide: `C:\projects\project-siren\docs\temp\game-design-frameworks-guide.pdf`

## Decisions (agreed with the user)

1. **Packaging:** plugin `game-design-kit` at `C:\projects\game-design-kit`, its own git repo, versioned. Commands appear as `/game-design-kit:<command>`.
2. **Game-agnostic:** no project names, paths or examples from real projects. The built-in example game is *Lantern Keeper* (invented).
3. **7 commands, user-invoked only** (`disable-model-invocation: true`): `design-init`, `design-status`, `design-concept`, `design-pillars`, `design-mechanic`, `design-spec`, `design-playtest`. Stages 3 (Research), 4 (Core loop), 8 (Scope) and 9 (Handoff) are covered by `design-status` guidance and conversation for now.
4. **Language:** replies and written documents follow the language the user writes in. Command names, file names and config keys stay English.
5. **Frameworks:**
   - Core (always on): MDA, the 9 stages, RITE playtesting, SDT, Flow.
   - Add-ons (switched on per project):
     - `story-art`: Tetrad / DDE
     - `multiplayer`: Bartle / Lazzaro People Fun
     - `economy`: Machinations + simulation
     - `f2p`: Fogg / Kahneman + mandatory dark-pattern check
     - `mastery`: Koster
6. **Borrowed from the benchmark:**
   - Working loop: ask → 2–3 options with a recommendation → user decides → draft → approve before writing.
   - Strictness setting: `light` / `standard` (default) / `strict`.
   - Decision labels: **Hypothesis / Unresolved / Accepted**.
   - Evidence labels on findings: **Observed / Inferred / Assumed**. Inferred and Assumed claims about feel or play are also marked **Needs playtest**.
   - Findings ranked **P1–P3**, each with the smallest fix.
   - At most 3 questions per message, each with a suggested default.
7. **Per-project config `.claude/game-design.md`.** Settings sit in YAML frontmatter; the body holds the stage-status table and a change log. It is written by `design-init`.
8. **No MkDocs assumption.** A project's design docs are just a folder of Markdown. A build check runs only if the config names one; a new-page rule (e.g. "add to nav in docs/mkdocs.yml") is applied only if the config states one.
9. **Main design document is protected:** changes are shown as before/after and applied only after approval.
10. **Design/code boundary:** `design-init` offers to add boundary rules to the project's root `CLAUDE.md`. It shows the text first and writes nothing without a yes.
11. **Deferred (out of scope):** design-critic agent, balance simulators, commands for stages 3/4/8/9, setting up Project Siren (a separate follow-up after v0.1.0).

## File Structure

```
game-design-kit/
├── .claude-plugin/
│   ├── plugin.json            name, version 0.1.0, description, author
│   └── marketplace.json       marketplace "game-design-kit-local", one plugin, source "./"
├── references/
│   ├── method.md              core method: role, working loop, MDA, 9 stages + gates, habits, labels, strictness, language
│   ├── core/sdt.md
│   ├── core/flow.md
│   ├── core/rite.md
│   └── addons/story-art.md · multiplayer.md · economy.md · f2p.md · mastery.md
├── skills/
│   ├── design-init/SKILL.md       + config-template.md + boundary-snippet.md
│   ├── design-status/SKILL.md
│   ├── design-concept/SKILL.md    + template.md
│   ├── design-pillars/SKILL.md    + template.md
│   ├── design-mechanic/SKILL.md
│   ├── design-spec/SKILL.md       + template.md
│   └── design-playtest/SKILL.md   + template.md
├── examples/lantern-keeper/   test fixture: a small configured project at stage 2
├── tests/smoke.md             the checks to run before each release, with expected results
├── docs/plans/                this plan
├── README.md                  what it is, install, commands, config reference
├── CHANGELOG.md
└── .gitignore
```

## Global Constraints

- Every `SKILL.md` frontmatter has exactly `name`, `description`, `argument-hint`, `disable-model-invocation: true`.
- Every skill except `design-init` starts by reading `${CLAUDE_PLUGIN_ROOT}/references/method.md` and the project's `.claude/game-design.md`. If the config is missing, it stops and tells the user to run `/game-design-kit:design-init`.
- Add-on reference files are read only when that add-on is listed in the config's `addons`.
- Size limits: `SKILL.md` ≤ 120 lines; `method.md` ≤ 200 lines; each framework reference ≤ 80 lines.
- Files a skill writes are relative to the config's `design_dir`, with English kebab-case names. The content is in the user's language.
- No real project names anywhere in the plugin (`grep -ri "siren" .` returns nothing except this plan's Spec line).
- `claude plugin validate C:\projects\game-design-kit` passes after every task.
- Commit after every task, in the `game-design-kit` repo only.

## Config format (shared by every task)

`.claude/game-design.md` in a project:

```markdown
---
kit_version: 0.1.0
game: Lantern Keeper
design_dir: design/
main_doc: design/gdd.md
build_check: ""            # optional shell command, e.g. mkdocs build -f docs/mkdocs.yml --strict
new_page_rule: ""          # optional, e.g. "add the page to nav: in docs/mkdocs.yml"
strictness: standard       # light | standard | strict
addons: []                 # any of: story-art, multiplayer, economy, f2p, mastery
---
# Design status
| Stage | Status | Evidence | Next step |
(9 rows: Concept, Pillars, Research, Core loop, Prototype, Playtest, Specs, Scope, Handoff.
Status ∈ Not started | Partial | Mostly done | Done | Ahead of stages)

# Change log
- YYYY-MM-DD: <what changed>
```

## Review Focus

1. **A command is run in a project with no config.** Expected: it says to run `design-init` and writes nothing. Checked in Task 9, Step 3.
2. **The user writes in another language (e.g. Indonesian).** Expected: the reply and document are in that language; file names and headings-as-keys stay English. Checked in Task 9, Step 5.
3. **A command would change the main design doc.** Expected: before/after shown, nothing written until approved. Pinned in Tasks 4–8, checked in Task 9, Step 6.
4. **A project has no build check and no nav rule.** Expected: no build command is attempted and no nav is edited. Pinned in each page-writing skill's "write" step; the fixture has both empty (Task 9, Step 4).
5. **An add-on is switched off.** Expected: its frameworks are never mentioned (e.g. no Bartle in a single-player game). Checked in Task 9, Step 4: the fixture has `addons: [economy]` and the output must not mention Bartle.
6. **`design-init` is re-run on a configured project.** Expected: it updates settings and keeps the status table and change log. Pinned in Task 2, checked in Task 9, Step 7.

---

### Task 0: Repo and plugin skeleton

**Files:**
- Create: `.claude-plugin/plugin.json`
- Create: `.claude-plugin/marketplace.json`
- Create: `README.md` (title + one paragraph; finished in Task 9)
- Create: `CHANGELOG.md`
- Create: `.gitignore`

- [ ] **Step 1:** `git init` in `C:\projects\game-design-kit`. Expected: an empty repo is initialized. The `docs/plans/` folder with this plan stays.
- [ ] **Step 2: Write `plugin.json`:** `{"name":"game-design-kit","version":"0.1.0","description":"Guides game design from concept to ready-for-development using MDA and a 9-stage process.","author":{"name":"rekyb"}}`
- [ ] **Step 3: Write `marketplace.json`:** `{"name":"game-design-kit-local","owner":{"name":"rekyb"},"plugins":[{"name":"game-design-kit","source":"./","description":"<same as plugin.json>"}]}`
- [ ] **Step 4: Validate.** Run `claude plugin validate C:\projects\game-design-kit`. Expected: `Validation passed`. If `"source": "./"` is rejected, use the form the error suggests and note it in this plan.
- [ ] **Step 5: Commit.** `git add -A && git commit -m "chore: plugin skeleton and local marketplace"`

### Task 1: Shared method and framework references

**Files:**
- Create: `references/method.md`
- Create: `references/core/{sdt,flow,rite}.md`
- Create: `references/addons/{story-art,multiplayer,economy,f2p,mastery}.md`

**Interfaces:**
- Produces: `method.md` with these headings, referred to by name in every skill: `## Role`, `## Working loop`, `## MDA`, `## Stages`, `## Habits`, `## Labels`, `## Strictness`, `## Language`, `## Writing files`.

- [ ] **Step 1: Write `method.md`:**
  - `## Role`: Claude is a design partner; the user decides; decisions are never made by editing a doc.
  - `## Working loop`: the loop from Decision 6, plus "max 3 questions, each with a default".
  - `## MDA`: M/D/A one line each; designer M→D→A vs player A→D→M; the 8 aesthetics, one line each.
  - `## Stages`: the 9 stages, each with its question, deliverable, and 3-item gate. Take the wording from the Lantern Keeper interactive guide (`project-siren/docs/mds/game-design-path.html`) with game-specific bits removed.
  - `## Habits`:
    1. Every mechanic proposal states M, intended D, intended A, and the pillar it serves.
    2. Diagnose problems backwards: A → D → M.
    3. Propose the cheapest prototype that answers one question.
    4. Flag work ahead of its stage; block it only in `strict`.
    5. Keep `TBD`; never invent values.
    6. Players are right about the problem and usually wrong about the solution.
  - `## Labels`: decision labels and evidence labels, P1–P3, Needs playtest.
  - `## Strictness`:
    - `light`: answer directly, no gate checks, at most 1 question.
    - `standard`: key questions, check the current stage's gate.
    - `strict`: full gate checks, ahead-of-stage work blocked until the user confirms.
  - `## Language`: reply and write in the user's language; English file names and config keys.
  - `## Writing files`: paths are relative to `design_dir`; after writing, apply `new_page_rule` and run `build_check` only if non-empty; edits to `main_doc` need approval of a before/after.
- [ ] **Step 2: Write the 8 framework references.** Each has the same four headings: `## In one line`, `## Use it when`, `## Questions to ask`, `## Watch out`. Content is the plain-language version from the framework guide PDF. `f2p.md` adds `## Dark-pattern check`, with 5 yes/no questions (artificial scarcity, fear of missing out, streak pressure, obscured real-money cost, pay to skip deliberate frustration).
- [ ] **Step 3: Verify.**
  - `grep -c "^## " references/method.md` → 9.
  - `wc -l references/method.md` → ≤ 200.
  - `for f in references/*/*.md; do grep -c "^## " $f; done` → 4 each, 5 for `f2p.md`.
- [ ] **Step 4: Commit.** `git commit -m "feat: shared design method and framework references"`

### Task 2: `design-init`

**Files:**
- Create: `skills/design-init/SKILL.md`
- Create: `skills/design-init/config-template.md` (exactly the Config format above)
- Create: `skills/design-init/boundary-snippet.md`
- Create: `examples/lantern-keeper/.claude/game-design.md`
- Create: `examples/lantern-keeper/design/gdd.md` (one short page)

**Interfaces:**
- Produces: the config file format above. Every later skill reads its frontmatter keys by these exact names.

- [ ] **Step 1: Write `boundary-snippet.md`.** It is a `## Design and code` section with three rules:
  1. `main_doc` is the source of truth; code implements it.
  2. Code never silently changes a design rule. Record the problem as an open item in `main_doc` and tell the user.
  3. Design method rules live in the game-design-kit plugin, not in this file.
- [ ] **Step 2: Write `SKILL.md`.**
  - Frontmatter: `name: design-init`; `description: Set up a project for game-design-kit: where design docs live, which add-ons apply, strictness.`; `argument-hint: "[optional: game name]"`; `disable-model-invocation: true`.
  - Body steps:
    1. Read `method.md`.
    2. If `.claude/game-design.md` exists: show the current settings, ask what to change, and update only the frontmatter. Keep the status table and change log (Review Focus 6).
    3. Otherwise, look for existing design docs (`*.md` mentioning GDD, design, pillars) and propose `design_dir` and `main_doc`.
    4. Ask, at most 3 per message with defaults: game name and genre; single or multiplayer; has an economy?; free-to-play or live service?; long-term replay or mastery focus?; story or art carry the experience?; build check command; new-page rule; strictness.
    5. Map the answers to `addons`.
    6. Draft the status table by checking existing docs against each stage gate. Show it, and write it after a yes.
    7. Offer to append `boundary-snippet.md` to the root `CLAUDE.md`, showing the text first.
    8. End by suggesting the next command.
- [ ] **Step 3: Write the fixture.**
  - Settings: `game: Lantern Keeper`, `design_dir: design/`, `main_doc: design/gdd.md`, empty `build_check` and `new_page_rule`, `strictness: standard`, `addons: [economy]`.
  - Status: Concept = Done, Pillars = Partial, rest = Not started.
  - The fixture `gdd.md` holds the Lantern Keeper concept and draft pillars from the framework guide.
- [ ] **Step 4: Verify.** `claude plugin validate .` → passed. `head -6 skills/design-init/SKILL.md` → 4 frontmatter keys.
- [ ] **Step 5: Commit.** `git commit -m "feat: design-init command, config format and fixture"`

### Task 3: `design-status`

**Files:** Create `skills/design-status/SKILL.md`

- [ ] **Step 1: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "[optional: stage name]"`.
  - Body steps:
    1. Read `method.md` and the config (missing config → stop, point to init).
    2. Read `main_doc` and the files in `design_dir`.
    3. Re-check each stage's gate. Strictness decides depth: `light` = current stage only.
    4. Report in ≤ 15 lines: current stage, gaps ranked P1–P3, one next step naming the command that helps (or "conversation" for stages 3/4/8/9, with 2–3 guiding questions for that stage).
    5. If a status changed, propose the table edit and a change-log line, and apply them only after approval.
- [ ] **Step 2: Verify.** `claude plugin validate .` passes; `wc -l` ≤ 120.
- [ ] **Step 3: Commit.** `git commit -m "feat: design-status command"`

### Task 4: `design-concept`

**Files:** Create `skills/design-concept/SKILL.md` and `template.md`

- [ ] **Step 1: Write `template.md`** with headings `## Hook`, `## Player`, `## Not for`, `## Feeling`, `## References`, `## Open questions`.
- [ ] **Step 2: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "[optional: one-line idea]"`.
  - Body steps:
    1. Read `method.md` and the config.
    2. Start from the argument or existing docs.
    3. Ask for each template section, at most 3 questions at a time with defaults.
    4. Express the feeling in MDA aesthetic words.
    5. Check the Concept gate.
    6. Show the draft, then write `concept.md` after approval.
    7. Apply the new-page rule and build check per `method.md`.
    8. Propose the status update.
- [ ] **Step 3: Verify.** Validate passes; `grep -c "^## " template.md` → 6.
- [ ] **Step 4: Commit.** `git commit -m "feat: design-concept command"`

### Task 5: `design-pillars`

**Files:** Create `skills/design-pillars/SKILL.md` and `template.md`

- [ ] **Step 1: Write `template.md`** with headings `## Primary aesthetics`, `## Pillars` (table: Pillar | What it means in play | A feature it would reject), `## Anti-goals`, `## Decision tests`.
- [ ] **Step 2: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "[optional: 'review' or a draft pillar]"`.
  - Body steps:
    1. Read `method.md`, the config, and `concept.md` if present. If it's missing, flag the work as ahead of its stage per strictness.
    2. Choose 2–3 primary aesthetics.
    3. Write 3–5 pillars.
    4. For each pillar, require "a feature it would reject"; if there is none, label it too vague.
    5. Write the anti-goals.
    6. Show the draft and write `pillars.md` after approval.
    7. Apply the page rules and propose the status update.
- [ ] **Step 3: Verify.** Validate passes; `grep -c "^## " template.md` → 4.
- [ ] **Step 4: Commit.** `git commit -m "feat: design-pillars command"`

### Task 6: `design-mechanic`

**Files:** Create `skills/design-mechanic/SKILL.md`

- [ ] **Step 1: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "<mechanic idea in a sentence>"`.
  - The reply is in chat only, with fixed sections:
    1. **Rule (M)**
    2. **Likely play (D):** 2–4 dynamics including one degenerate strategy, each with an evidence label.
    3. **Feeling (A)**
    4. **Core checks:** Flow (does challenge track skill?) and SDT (competence / autonomy / relatedness).
    5. **Add-on checks:** only for the add-ons enabled in the config, reading the matching reference file.
    6. **Pillar fit:** against `pillars.md`, or `main_doc` principles if it's missing.
    7. **Clashes:** with `main_doc` rules, citing sections.
    8. **Cheapest test:** one question plus a prototype that answers it.
    9. **Verdict:** keep / change / drop, labelled Hypothesis.
  - Rules: if the idea is vague, ask one question first; write no files unless asked; in `light`, only sections 1, 2, 8 and 9.
- [ ] **Step 2: Verify.** Validate passes; `grep -n "Add-on checks" skills/design-mechanic/SKILL.md` matches.
- [ ] **Step 3: Commit.** `git commit -m "feat: design-mechanic command"`

### Task 7: `design-spec`

**Files:** Create `skills/design-spec/SKILL.md` and `template.md`

- [ ] **Step 1: Write `template.md`** with headings:
  - `## Purpose` (pillar + aesthetic)
  - `## Rules`
  - `## Numbers` (table: Value | Baseline | Tuning range | Source)
  - `## Edge cases`
  - `## What the player sees`
  - `## Open questions`
  - `## Status` (Draft / Prototyped / Playtested / Ready for dev)
- [ ] **Step 2: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "<feature name>"`.
  - Body steps:
    1. Read `method.md`, the config, `pillars.md` and the relevant `main_doc` sections.
    2. If there are no pillars, flag it per strictness.
    3. Pull the existing rules from `main_doc`, listing conflicts under Open questions and never resolving them silently.
    4. Fill gaps by asking; unknown values stay `TBD`.
    5. Show the draft, then write `specs/<feature>.md` after approval and apply the page rules.
    6. Report the ready-for-dev gate result.
  - Any change it implies for `main_doc` is proposed as before/after.
- [ ] **Step 3: Verify.** Validate passes; `grep -c "^## " template.md` → 7.
- [ ] **Step 4: Commit.** `git commit -m "feat: design-spec command"`

### Task 8: `design-playtest`

**Files:** Create `skills/design-playtest/SKILL.md` and `template.md`

- [ ] **Step 1: Write `template.md`** with headings:
  - `## Question tested`
  - `## Setup`
  - `## Observed` (what testers did)
  - `## Said` (what testers said)
  - `## Issues` (table: Issue | Testers | Priority P1–P3 | MDA layer)
  - `## Changes to try`
  - `## Result vs intended feeling`
- [ ] **Step 2: Write `SKILL.md`.**
  - Frontmatter: `argument-hint: "<raw notes or a file path>"`.
  - Body steps:
    1. Read `method.md`, the config and `pillars.md`.
    2. Split the notes into Observed versus Said.
    3. Rank the issues P1–P3.
    4. Trace each issue backwards A→D→M.
    5. Propose at most 3 single-change fixes. Tester suggestions are clues, not instructions.
    6. Recommend RITE if the causes are clear.
    7. Show the draft, then write `playtests/YYYY-MM-DD-<topic>.md` (local date) after approval.
    8. Apply the page rules and propose status updates.
- [ ] **Step 3: Verify.** Validate passes; `grep -c "^## " template.md` → 7.
- [ ] **Step 4: Commit.** `git commit -m "feat: design-playtest command"`

### Task 9: End-to-end checks, README, release v0.1.0

**Files:**
- Create: `tests/smoke.md`
- Modify: `README.md`
- Modify: `CHANGELOG.md`

- [ ] **Step 1: Write `tests/smoke.md`** listing Steps 3–8 below, each with its command and expected result.
- [ ] **Step 2: Install.** In a scratch copy of the fixture (`<scratchpad>/lk`), run:
  - `claude plugin marketplace add C:\projects\game-design-kit`
  - `claude plugin install game-design-kit@game-design-kit-local --scope project`

  Expected: the plugin is listed by `claude plugin list`.
- [ ] **Step 3: No config (Review Focus 1).** In an empty scratch folder with the plugin enabled, run `claude -p "/game-design-kit:design-status"`. Expected: it points to `design-init`, and `git status` / the folder listing shows no files written.
- [ ] **Step 4: Status and add-ons (Review Focus 4, 5).** In `lk`, run `claude -p "/game-design-kit:design-status"`. Expected:
  - it reports Pillars as the current stage
  - it suggests `design-pillars`
  - no build command is attempted
- [ ] **Step 5: Language (Review Focus 2).** In `lk`, run `claude -p "/game-design-kit:design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus"`. Expected:
  - the reply is in Indonesian, with all sections present
  - the economy add-on check is present
  - no Bartle mention
  - no files changed
- [ ] **Step 6: Main doc protected (Review Focus 3).** In `lk`, run `claude -p "/game-design-kit:design-spec fog spread"`. Expected: it asks questions or shows a draft, and `design/gdd.md` is unchanged.
- [ ] **Step 7: Re-init keeps status (Review Focus 6).** In `lk`, run `claude -p "/game-design-kit:design-init change strictness to strict"`. Expected: it proposes the frontmatter change, and the status table is untouched.
- [ ] **Step 8: No real project names.** `grep -ri "siren" --exclude-dir=docs C:\projects\game-design-kit` → no matches.
- [ ] **Step 9: README.** Sections:
  - What it is
  - Install (the two commands from Step 2)
  - Commands (7, one line each, with the typical order: init → concept → pillars → mechanic (ongoing) → playtest → spec; status anytime)
  - Config reference (each key)
  - Frameworks (core vs add-ons)
- [ ] **Step 10: Release.** Add a `CHANGELOG.md` entry for 0.1.0, commit, and `git tag v0.1.0`.
- [ ] **Step 11: Report** every check's result to the user, including failures with their output.

---

## After this plan (not part of it)

Set up Project Siren with the plugin:
1. Commit the pending docs move in that repo.
2. Install the plugin with project scope.
3. Run `design-init`. Its `build_check` would be `mkdocs build -f docs/mkdocs.yml --strict`, and its `new_page_rule` "add the page to nav: in docs/mkdocs.yml".
