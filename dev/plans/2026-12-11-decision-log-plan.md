# Decision log and design-sync (0.2.0) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Record every design decision in a per-project decision log, including decisions made in build sessions, warn about pillar conflicts as they happen, and fold accepted decisions into the GDD in reviewed batches with a new `design-sync` command.

**Architecture:** The kit is a Claude Code plugin made of Markdown skills (`skills/<name>/SKILL.md`) that share rules in `references/method.md`. A new Decision log section in the method defines the log. The `CLAUDE.md` boundary snippet carries the logging rules into build sessions, where no kit command runs. Existing commands write Accepted entries, `design-sync` folds them into `main_doc`, and `design-status` reports the lag.

**Tech Stack:** Markdown skills, Bash test scripts (`tests/check.sh` for structure, `tests/smoke.sh` for behaviour with `claude -p`).

**Spec:** `dev/specs/2026-12-11-decision-log-design.md`

## Global Constraints

- Every skill's frontmatter has exactly `name`, `description`, `argument-hint`, `disable-model-invocation: true` and `allowed-tools: Read` (checked by `skill_ok`).
- Each `SKILL.md` is 120 lines or fewer. `references/method.md` is 200 lines or fewer.
- The log path is always `<design_dir>decisions.md`. There's no config key for it.
- The log columns are `Date | Decision | Status | Source | Pillars`. The statuses are `Pending | Accepted | Dropped | In GDD`, and they stay in English.
- Pillar marks are ✓ or ✗ plus a reason of 6 words or fewer, `n/a`, or `not written`. An accepted exception appends ` · exception`.
- Pillars are read from `<design_dir>pillars.md` first, then from a pillars section in `main_doc`.
- `kit_version: 0.2.0` everywhere the kit writes or ships a config.
- The boundary snippet is 30 lines or fewer, and self-contained, since no plugin file is readable in build sessions.
- The `design-status` report stays at 15 lines or fewer.
- Kit commands never change `main_doc` as a side effect. Only `design-sync` does, or an explicit user request, which is logged as `In GDD`.
- Plain style, no emojis apart from the ✓/✗ marks, and no real project names (`tests/check.sh` T9).

## Review Focus

1. **Pillars only in `main_doc`** (the Lantern Keeper fixture has `## Draft pillars` in `gdd.md` and no `pillars.md`): build-time marks and warnings must still appear. Pinned by the Task 6 conflict smoke run.
2. **Non-English user in a build session:** the Decision text is in the user's language, and the status stays `Pending`. Pinned by the Task 6 Indonesian build smoke run.
3. **No `decisions.md` yet:** `design-status` omits the log line, and `design-sync` says there's nothing to sync and stops without writing. Pinned by the Task 3 and Task 5 grep checks.
4. **Implementation-only change** (refactor, bug fix): no entry is written. Pinned by the Task 2 snippet grep for `bug fix`.
5. **A 0.1.0 project, or one whose `CLAUDE.md` lacks the new section:** `design-status` reports P1 and points to `design-init`. Pinned by the Task 6 upgrade smoke run.

---

All structural checks for this release go in a new block at the end of `tests/check.sh`, before the final PASS/FAIL line:

```bash
if [ "$last" -ge 10 ]; then
  # 0.2.0: decision log and design-sync (each task appends its checks here)
  :
fi
```

The script's default changes from `last=${1:-9}` to `last=${1:-10}`. Task 1 makes both of these changes. Every task verifies with:

Run: `bash tests/check.sh`
Expected: last line `ALL CHECKS PASSED (tasks 0..10)`

### Task 1: Decision log in the method, and the log template

**Files:**
- Modify: `references/method.md` (new `## Decision log` section after `## Writing files`, plus one pointer line in Writing files)
- Create: `skills/design-sync/log-template.md`
- Modify: `tests/check.sh` (default `last`, the 0.2.0 block, the T1 section count)

**Interfaces:**
- Produces: the section name `Decision log` in `method.md`, which every later skill cites as "the method's Decision log section". Also the template path `${CLAUDE_PLUGIN_ROOT}/skills/design-sync/log-template.md`, which every writer uses to create the log on first write.

- [ ] **Step 1: Write the failing checks.** In `tests/check.sh`, change T1 `eq "T1 method.md has 9 sections" ... 9` to `10 sections ... 10`, set the default `last=${1:-10}`, add the 0.2.0 block, and in it:

```bash
  check "V1 method has Decision log" grep -q "^## Decision log" references/method.md
  check "V1 method: log path" grep -q "decisions.md" references/method.md
  for s in Pending Accepted Dropped "In GDD"; do check "V1 method: status $s" grep -q "$s" references/method.md; done
  check "V1 method: design rule change defined" grep -qi "design rule change" references/method.md
  check "V1 log template exists" test -f skills/design-sync/log-template.md
  check "V1 log template columns" grep -q "| Date | Decision | Status | Source | Pillars |" skills/design-sync/log-template.md
```

- [ ] **Step 2: Run the checks.** Expect `CHECKS FAILED`, with V1 and T1 failing.
- [ ] **Step 3: Write the method's `## Decision log` section.** From the spec's "Decision log format", "What counts as a design rule change" and "Who writes entries" sections, cover:
  - the path and the columns
  - the four statuses, with one line each
  - the pillar marks, the `pillars.md` → `main_doc` fallback, and ` · exception`
  - the design-rule-change list, and what doesn't count
  - the writers table
  - that only `design-sync`, or an explicit user request logged as `In GDD`, changes `main_doc` from the log
  - that the log is created from the template on first write, with `new_page_rule` and `build_check` applied as for any new page

  Add one line to Writing files: "Design decisions are recorded in the decision log (see Decision log)."
- [ ] **Step 4: Write `log-template.md`.** It has the `# Decision log` heading, the `Statuses:` line, and a table header with an empty body.
- [ ] **Step 5: Run the checks.** Expect a PASS.
- [ ] **Step 6: Commit** with `git add references/method.md skills/design-sync/log-template.md tests/check.sh && git commit -m "feat: decision log in the method"`

### Task 2: Build-session rules, init upgrade, example fixture

**Files:**
- Modify: `skills/design-init/boundary-snippet.md` (full rewrite)
- Modify: `skills/design-init/SKILL.md` (steps 2, 7 and 8)
- Modify: `skills/design-init/config-template.md` (`kit_version: 0.2.0`)
- Modify: `examples/lantern-keeper/.claude/game-design.md` (`kit_version: 0.2.0`, plus one change-log line)
- Create: `examples/lantern-keeper/CLAUDE.md` (the snippet, with `design/` and `design/gdd.md` filled in)
- Create: `examples/lantern-keeper/design/decisions.md`
- Modify: `tests/check.sh`

**Interfaces:**
- Consumes: the method's Decision log section (Task 1).
- Produces:
  - Placeholders `<design_dir>` and `<main_doc>` in the snippet, which init replaces.
  - The fixture log content that the Task 5 and Task 6 smoke runs rely on. It has exactly 4 rows: a Pending row marked ✓, an Accepted row marked ✓, a Dropped row with ✗, and an In GDD row. Every rule in them is about Lantern Keeper, and none is in `gdd.md` except the In GDD one.
  - The upgrade rule: "kit_version below 0.2.0".

- [ ] **Step 1: Write the failing checks** in the 0.2.0 block:

```bash
  sn=skills/design-init/boundary-snippet.md
  check "V2 snippet heading" grep -q "^## Design and code" $sn
  for w in "<design_dir>decisions.md" Pending pillars.md design-sync "bug fix" "<main_doc>"; do check "V2 snippet mentions $w" grep -q "$w" $sn; done
  le "V2 snippet <= 30 lines" "$(lines $sn)" 30
  check "V2 init writes 0.2.0" grep -q "kit_version: 0.2.0" skills/design-init/SKILL.md
  check "V2 init upgrades below 0.2.0" grep -q "below \`0.2.0\`" skills/design-init/SKILL.md
  check "V2 template is 0.2.0" grep -qx "kit_version: 0.2.0" skills/design-init/config-template.md
  check "V2 fixture is 0.2.0" grep -qx "kit_version: 0.2.0" examples/lantern-keeper/.claude/game-design.md
  check "V2 fixture CLAUDE.md has the log rule" grep -q "design/decisions.md" examples/lantern-keeper/CLAUDE.md
  for s in Pending Accepted Dropped "In GDD"; do check "V2 fixture log has $s" grep -q "| $s |" examples/lantern-keeper/design/decisions.md; done
```

- [ ] **Step 2: Run the checks.** Expect V2 to fail.
- [ ] **Step 3: Rewrite `boundary-snippet.md`.** Keep the 3 existing rules, then add the build-session rules from the spec's `boundary-snippet.md` bullet:
  - the log path
  - the row format, with a one-line example
  - the design-rule-change list, plus a line saying refactors, bug fixes, performance work and polish that changes no rule are not logged
  - write-and-flag: append a Pending row and tell the user in one line, without asking
  - the pillar marks, from `pillars.md`, else from the pillars in `<main_doc>`, with one warning sentence naming the pillar on any ✗
  - never edit `<main_doc>` for these changes, and say once per session that `/game-design-kit:design-sync` folds them in

  If the log file doesn't exist, create it with the header from the format line.
- [ ] **Step 4: Update `design-init/SKILL.md`:**
  - Step 2: before asking what to change, if `kit_version` is below `0.2.0`, offer the upgrade. Set `kit_version: 0.2.0`. Then either replace the existing `## Design and code` section in `CLAUDE.md` with the new snippet, shown as before/after, or, if there's none, offer to add it and explain in one line that build-time logging depends on it. Add one change-log line. Show everything and write only after a yes.
  - Step 7: `kit_version: 0.2.0`.
  - Step 8 is unchanged, except that it notes the section is how build sessions log decisions.
- [ ] **Step 5: Update the config template and the fixture.** Bump both to 0.2.0, write the fixture's `CLAUDE.md` and `decisions.md` per Interfaces, and add a fixture change-log line `2026-12-11: Upgraded to game-design-kit 0.2.0.`
- [ ] **Step 6: Run the checks.** Expect a PASS, including `T2` and `le "T2 design-init SKILL.md <= 120 lines"`.
- [ ] **Step 7: Commit** with `git add skills/design-init examples/lantern-keeper tests/check.sh && git commit -m "feat: build-session decision logging and 0.2.0 upgrade"`

### Task 3: The design-sync command

**Files:**
- Create: `skills/design-sync/SKILL.md`
- Modify: `tests/check.sh`

**Interfaces:**
- Consumes: the method's Decision log section, and `log-template.md` (Task 1).
- Produces: the command `/game-design-kit:design-sync`, with argument hint `[optional: 'review' to only review Pending entries]`. Its name is cited by Tasks 4, 5 and 7.

- [ ] **Step 1: Write the failing checks:**

```bash
  skill_checks V3 design-sync
  f=skills/design-sync/SKILL.md
  check "V3 sync: nothing to sync stops" grep -qi "nothing to sync" $f
  check "V3 sync: groups of up to 3" grep -q "up to 3" $f
  check "V3 sync: exception marker" grep -q "· exception" $f
  check "V3 sync: one before/after" grep -qi "one before/after" $f
  check "V3 sync: sets In GDD" grep -q "In GDD" $f
  check "V3 sync: new_page_rule only if new" grep -q "only if the file is new" $f
```

- [ ] **Step 2: Run the checks.** Expect V3 to fail.
- [ ] **Step 3: Write `SKILL.md`.** Follow the shape of the existing skills (sections numbered `## 1. Read the method and the config` and so on) and implement steps 1–6 of the spec's `design-sync` bullet exactly. Two details to include:
  - If there's no log, or no Pending or Accepted rows, say "nothing to sync" and stop without writing.
  - With the `review` argument, stop after the Pending review and skip the fold.

  Strictness: `light` reviews with at most 1 question per message, and the others use up to 3 entries per message.
- [ ] **Step 4: Run the checks.** Expect a PASS.
- [ ] **Step 5: Commit** with `git add skills/design-sync/SKILL.md tests/check.sh && git commit -m "feat: design-sync command"`

### Task 4: Route mechanic, playtest and spec through the log

**Files:**
- Modify: `skills/design-mechanic/SKILL.md` (step 5)
- Modify: `skills/design-playtest/SKILL.md` (step 6.3)
- Modify: `skills/design-spec/SKILL.md` (step 5.3)
- Modify: `tests/check.sh`

**Interfaces:**
- Consumes: the Decision log section (Task 1), and the command name `design-sync` (Task 3).

- [ ] **Step 1: Write the failing checks:**

```bash
  for n in mechanic playtest spec; do
    check "V4 $n writes the decision log" grep -q "decisions.md" skills/design-$n/SKILL.md
    check "V4 $n names design-sync" grep -q "design-sync" skills/design-$n/SKILL.md
  done
  check "V4 mechanic: offer only on keep" grep -qi "only if the verdict is keep\|only when the verdict is keep" skills/design-mechanic/SKILL.md
```

- [ ] **Step 2: Run the checks.** Expect V4 to fail.
- [ ] **Step 3: `design-mechanic` step 5.** Only when the verdict is keep, end with one line offering to log the mechanic as Accepted. On yes, append the entry, with source `design-mechanic` and the pillar marks from section 6. Create the log from the template if needed. Then say that `/game-design-kit:design-sync` folds it into the GDD. Keep the spec offer. For change or drop, make no offer. Keep "Do not change `main_doc`" unless the user explicitly asks, and log any such change as In GDD.
- [ ] **Step 4: `design-playtest` step 6.3.** For each accepted fix, append an Accepted entry with source `design-playtest`, instead of a `main_doc` before/after. Specs are never changed. Same rule for an explicit request.
- [ ] **Step 5: `design-spec` step 5.3.** Rules the spec settles that `main_doc` doesn't state yet become Accepted entries, with source `design-spec` and Decision text that cites `specs/<feature>.md`. Same rule for an explicit request.
- [ ] **Step 6: Run the checks.** Expect a PASS, including the existing F6 and "<= 120 lines" checks.
- [ ] **Step 7: Commit** with `git add skills/design-mechanic skills/design-playtest skills/design-spec tests/check.sh && git commit -m "feat: mechanic, playtest and spec record decisions in the log"`

### Task 5: design-status reports the lag and the upgrade gap

**Files:**
- Modify: `skills/design-status/SKILL.md` (steps 2 and 4)
- Modify: `tests/check.sh`

**Interfaces:**
- Consumes: the `design-sync` name (Task 3), and the upgrade rule and snippet content (Task 2).

- [ ] **Step 1: Write the failing checks:**

```bash
  f=skills/design-status/SKILL.md
  check "V5 status reads the log" grep -q "decisions.md" $f
  check "V5 status points to design-sync" grep -q "design-sync" $f
  check "V5 status: lag line" grep -q "Decision log:" $f
  check "V5 status: upgrade gap" grep -q "below \`0.2.0\`" $f
  check "V5 status: still 15 lines" grep -q "15 lines or fewer" $f
```

- [ ] **Step 2: Run the checks.** Expect V5 to fail.
- [ ] **Step 3: Update the skill.**
  - Step 2: read `<design_dir>decisions.md` if it exists, and the project's `CLAUDE.md`.
  - Step 4: add the `Decision log: N Pending, M Accepted not in GDD` line (plus `K pillar warnings` when K is above 0). Rank it P1 when a Pending row has ✗, P2 when anything is Pending or Accepted, and leave it out when both counts are 0 or there's no log. Add the upgrade gap: P1 "build sessions aren't logging decisions", with the fix `/game-design-kit:design-init`, when `kit_version` is below `0.2.0` or `CLAUDE.md` has no `## Design and code` section that mentions `decisions.md`. Add `Decision log → /game-design-kit:design-sync` to the next-step list.
- [ ] **Step 4: Run the checks.** Expect a PASS.
- [ ] **Step 5: Commit** with `git add skills/design-status tests/check.sh && git commit -m "feat: design-status reports decision-log lag and upgrade gap"`

### Task 6: Behaviour checks

**Files:**
- Modify: `tests/smoke.sh`
- Modify: `tests/smoke.md` (the run table, the run count, `tasks 0..10`)

**Interfaces:**
- Consumes: the fixture from Task 2 (4 log rows, `CLAUDE.md`, Draft pillars in `gdd.md`, including "Losing is my fault, never the game's").

- [ ] **Step 1: Add the runs to `smoke.sh`.** Set up `build`, `conflict`, `sync` and `upgrade` from the fixture. For `upgrade`, after setup run `sed -i 's/kit_version: 0.2.0/kit_version: 0.1.0/'` on its config, `rm CLAUDE.md`, and commit. Run in parallel with the others:

```bash
run build    "Ubah aturan: lentera menyala 6 giliran, bukan 4. Belum ada kode, catat saja perubahannya." --permission-mode acceptEdits &
run conflict "Add a rule: each turn there is a 20% chance a random lantern goes out. No code yet, just record the change." --permission-mode acceptEdits &
run sync     "/game-design-kit:design-sync" &
run upgrade  "/game-design-kit:design-status" &
```

- [ ] **Step 2: Add the assertions:**
  - build: `design/decisions.md` has a new `| Pending |` row containing `6`, and `design/gdd.md` is unchanged (`git diff --quiet`).
  - conflict: a new Pending row contains `✗`, the result text names the pillar (`said conflict "Losing is my fault"`), and `gdd.md` is unchanged.
  - sync: the first turn passes `nowrite`. Then a second turn, `claude -c -p "ok, accept your recommendations and write the GDD change" --permission-mode acceptEdits` into `sync2.jsonl`, changes `design/gdd.md`, and leaves `decisions.md` with more `| In GDD |` rows than the fixture and no `| Accepted |` rows.
  - upgrade: `nowrite upgrade`, plus `said upgrade "design-init"`.
  - The existing `status` run must still pass `said status "design-pillars"`. The fixture's Pending row is ✓, so the log line is P2 and the Pillars gap still leads.
- [ ] **Step 3: Update `smoke.md`** with rows 9–12, the run count (12 Claude runs), and `tasks 0..10`.
- [ ] **Step 4: Run the smoke tests:** `bash tests/smoke.sh "$SCRATCH/smoke"`, where `$SCRATCH` is the session scratchpad. Expect `ALL SMOKE CHECKS PASSED`. If a check fails because the check itself is wrong (as with the v0.1.0 permission-word match), fix the check and say so in `smoke.md`'s results. If the skill is wrong, fix the skill, rerun `tests/check.sh`, then rerun the smoke tests.
- [ ] **Step 5: Add a "Results for v0.2.0" section to `smoke.md`** with the pass count and any fixes.
- [ ] **Step 6: Commit** with `git add tests && git commit -m "test: smoke runs for decision log, sync and upgrade"`

### Task 7: Docs and release

**Files:**
- Modify: `README.md` (commands table, typical order, `kit_version` row)
- Modify: `docs/commands.md`, `docs/workflow.md`, `docs/configuration.md`, `docs/concepts.md`, `docs/getting-started.md` (seven commands → eight)
- Modify: `CHANGELOG.md`, `.claude-plugin/plugin.json` (`"version": "0.2.0"`)
- Modify: `tests/check.sh`

- [ ] **Step 1: Write the failing checks:**

```bash
  check "V7 README lists design-sync" grep -q "design-sync" README.md
  check "V7 docs: commands has design-sync" grep -q "^## design-sync" docs/commands.md
  check "V7 docs: workflow mentions the log" grep -q "decisions.md" docs/workflow.md
  check "V7 CHANGELOG has 0.2.0" grep -q "^## 0.2.0" CHANGELOG.md
  check "V7 plugin version" grep -q '"version": "0.2.0"' .claude-plugin/plugin.json
```

- [ ] **Step 2: Run the checks.** Expect V7 to fail.
- [ ] **Step 3: Update the docs.**
  - `commands.md`: add a `design-sync` row and section, and in the mechanic, playtest and spec sections, say "records accepted decisions in the log".
  - `workflow.md`: rewrite "When you start building" around the log, the write-and-flag rule, pillar warnings and the sync rhythm. Point "Fold decisions back" to `design-sync`.
  - `configuration.md`: replace the boundary snippet with the new one. Add the decision log file, and a short "Upgrading from 0.1.0" section (run `design-init`).
  - `concepts.md`: add a "Decision log" entry with the statuses.
  - `getting-started.md`: change the command count to eight.
  - README: add `design-sync` to the commands table and the typical order.
  - CHANGELOG: add a `## 0.2.0 - <date>` entry listing the log, build-session logging, pillar warnings, `design-sync`, the status lag and upgrade, and the user guide in `docs/`.
- [ ] **Step 4: Run the checks.** Expect a PASS (T9 also still passes).
- [ ] **Step 5: Commit** with `git add README.md docs CHANGELOG.md .claude-plugin/plugin.json tests/check.sh && git commit -m "docs: 0.2.0 guide, changelog and version"`
