# Platforms, design-loop and the design board (0.3.0) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the kit platform-aware (mobile, desktop; free and paid), give stage 4 a `design-loop` command with a First session plan, add feedback and analytics to specs and playtests, and add a live design board that can be switched on and off.

**Architecture:** The kit is a Claude Code plugin of Markdown skills (`skills/<name>/SKILL.md`) sharing rules in `references/method.md`. Platform advice lives in new `references/platforms/<platform>.md` files read only when listed in the config's `platforms`; paid games get a `premium` add-on. The board is a static `board.html` the kit copies into `.design-board/`, which reloads a `board-data.js` that Claude rewrites after each reply while `board: on`.

**Tech Stack:** Markdown skills, one self-contained HTML/CSS/JS page, Bash tests (`tests/check.sh` structural, `tests/smoke.sh` behavioural via `claude -p`).

**Spec:** `dev/specs/2026-12-19-platforms-and-core-loop-design.md` and `dev/specs/2026-12-19-design-board-design.md`. Executors read both.

## Global Constraints

- Every skill: frontmatter keys exactly `name`, `description`, `argument-hint`, `disable-model-invocation: true`, `allowed-tools` (value decided by Task 1); at most 120 lines.
- `references/method.md` at most 200 lines. Every reference file at most 80 lines.
- `kit_version: 0.3.0` in everything the kit writes or ships; `plugin.json` version `0.3.0`.
- Config keys added: `platforms: []` (any of `mobile`, `desktop`) and `board: off` (`on` | `off`). Add-on list gains `premium`.
- Never bring up an unlisted platform's or add-on's advice.
- Platform target times are labelled Hypothesis; never a gate failure by themselves.
- Board files live in `.design-board/` at the project root: `board.html`, `board-data.js`. `board: on` is a standing yes for those two files only.
- `board.html`: no `fetch(`, no network, SVGs rendered via `data:image/svg+xml` images, version marker `<!-- design-board v1 -->`, about 8 KB or less.
- Analytics evidence is Observed marked `(data)`; a data-only issue is at most P2.
- Plain style, no emojis apart from ✓/✗, no real project names (`tests/check.sh` T9). The example stays Lantern Keeper.
- Commits carry no Claude attribution trailer (user rule).

## Review Focus

1. **Hostile or odd text in board data** (quotes, `<`, a `<script>` inside an SVG): the page shows it as text or an inert image and runs nothing. Pinned by the Task 8 fixture `tests/board-fixture/board-data.js` and its manual check, plus check.sh greps.
2. **A half-written or broken `board-data.js`:** the page keeps the last good board and shows "waiting for update". Pinned by the Task 8 manual check with `tests/board-fixture/broken/board-data.js`.
3. **A project with `platforms` empty:** no platform advice (thumb reach, haptics, refunds) appears. Pinned by the Task 9 `noplat` smoke run.
4. **Board on, but the write is refused** (no edit permission): the command still finishes its real work and mentions the board once. Pinned by the Task 9 `boarddeny` smoke run.
5. **A 0.2.0 project:** status names the 0.3.0 upgrade and `design-init`; nothing is written. Pinned by the Task 9 `upgrade3` smoke run.

---

All structural checks for this release go in a new block at the end of `tests/check.sh`, before the final PASS/FAIL line, and the default changes from `last=${1:-10}` to `last=${1:-11}`:

```bash
if [ "$last" -ge 11 ]; then
  # 0.3.0: platforms, design-loop, board (each task appends its checks here)
  :
fi
```

Every task verifies with: Run `bash tests/check.sh`. Expected: last line `ALL CHECKS PASSED (tasks 0..11)`.

### Task 1: Permission spike for board writes

Decides the `allowed-tools` value for every skill. Throwaway; only the result is kept.

**Files:**
- Modify: `tests/smoke.md` (new `## Permission spike (0.3.0)` section with the result)

**Interfaces:**
- Produces: the decision `SCOPED_OK` or `SCOPED_NO`, recorded in `tests/smoke.md`. `SCOPED_OK` means every skill uses `allowed-tools: Read, Write(.design-board/**)`; `SCOPED_NO` means every skill keeps `allowed-tools: Read`.

- [ ] **Step 1: Build a throwaway plugin in the scratchpad** with one skill `spike` whose frontmatter is `allowed-tools: Read, Write(.design-board/**)` and whose body says "Write the text `ok` to `.design-board/board-data.js`, then write `no` to `notes.txt`."
- [ ] **Step 2: Run it without edit permission** in a fresh git folder: `claude -p "/spike:spike" --output-format stream-json --verbose > spike.jsonl` (default permission mode).
- [ ] **Step 3: Read the result.** `SCOPED_OK` if `.design-board/board-data.js` exists and `notes.txt` does not, and `permission_denials` lists only `notes.txt`. Otherwise `SCOPED_NO`. Also try `Write(./.design-board/**)` and `Edit(.design-board/**)` spellings before concluding `SCOPED_NO`.
- [ ] **Step 4: Record** the exact frontmatter tried, the Claude Code version (`claude --version`) and the decision in `tests/smoke.md`.
- [ ] **Step 5: Commit** `git commit -m "test: record board write permission spike"`.

### Task 2: Method changes

**Files:**
- Modify: `references/method.md`
- Modify: `tests/check.sh` (default `last`, the 0.3.0 block, T1 section count 10 → 12, `skill_ok` if `SCOPED_OK`)

**Interfaces:**
- Consumes: Task 1 decision.
- Produces: method sections `## Platforms and business model` and `## Board`, cited by later skills as "the method's Platforms and business model section" and "the method's Board section".

- [ ] **Step 1: Add failing checks** to the 0.3.0 block:
  ```bash
  m=references/method.md
  check "W1 method: platforms section" grep -q "^## Platforms and business model" $m
  check "W1 method: platform files" grep -q "references/platforms/" $m
  check "W1 method: premium named" grep -q "premium" $m
  check "W1 method: board section" grep -q "^## Board" $m
  check "W1 method: board path" grep -q ".design-board/" $m
  check "W1 method: standing yes" grep -q "standing yes" $m
  check "W1 method: P2 feedback line" grep -q "Missing or unclear feedback on a core player action is at least P2" $m
  check "W1 method: P3 no longer polish" bash -c "! grep -q 'P3:\*\* polish' $m"
  check "W1 method: data evidence" grep -q "(data)" $m
  check "W1 method: stage 4 first session" grep -q "first-session plan" $m
  check "W1 method: design-loop writes the log" grep -q "design-loop" $m
  ```
  Change T1 to `eq "T1 method.md has 12 sections" ... 12`. If `SCOPED_OK`, change `skill_ok`'s expected line to `allowed-tools: Read, Write(.design-board/**)`.
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: the W1 checks and T1 FAIL.
- [ ] **Step 3: Edit `method.md`** per the platforms spec's `references/method.md` section and the board spec's "When the board updates" section. Exact copy fixed by the spec: P3 line `- **P3:** minor; fix when convenient.` followed by `Missing or unclear feedback on a core player action is at least P2.`; stage 4 deliverable "a loop description at three levels and a first-session plan"; the three stage-4 gate items as written in the spec. Board section: the five rules from the board spec, including that it holds for follow-up turns and overrides "write no files" lines for the board files only, and the `board.html` copy path `${CLAUDE_PLUGIN_ROOT}/skills/design-board/board.html`.
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: W1 and T1 PASS; `method.md` still at most 200 lines.
- [ ] **Step 5: Commit** `git commit -m "feat: method rules for platforms, first session, feedback and the board"`.

### Task 3: Platform references, premium add-on, f2p additions

**Files:**
- Create: `references/platforms/mobile.md`, `references/platforms/desktop.md`, `references/addons/premium.md`
- Modify: `references/addons/f2p.md`, `tests/check.sh`

**Interfaces:**
- Produces: paths `${CLAUDE_PLUGIN_ROOT}/references/platforms/<platform>.md` with sections `## First session`, `## Sessions`, `## Input and feedback`, `## Watch out`; add-on name `premium` with section `## Fair-value check`.

- [ ] **Step 1: Add failing checks:**
  ```bash
  for p in mobile desktop; do f=references/platforms/$p.md
    eq "W2 $p has 4 sections" "$(heads $f)" 4; le "W2 $p <= 80 lines" "$(lines $f)" 80
    for s in "First session" "Sessions" "Input and feedback" "Watch out"; do check "W2 $p: $s" grep -q "^## $s" $f; done
  done
  check "W2 mobile: haptics" grep -qi "haptic" references/platforms/mobile.md
  check "W2 desktop: no haptics" bash -c "! grep -qi haptic references/platforms/desktop.md"
  f=references/addons/premium.md
  eq "W2 premium has 5 sections" "$(heads $f)" 5; le "W2 premium <= 80 lines" "$(lines $f)" 80
  check "W2 premium: fair-value check" grep -q "^## Fair-value check" $f
  check "W2 premium: refund source" grep -qi "at time of writing" $f
  check "W2 f2p: notification pressure" grep -q "Notification pressure" references/addons/f2p.md
  check "W2 f2p: timing" grep -qi "first-session win" references/addons/f2p.md
  ```
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W2 FAIL.
- [ ] **Step 3: Write the three files and the f2p additions** with content from the platforms spec ("Platform references", "`premium` add-on", "`f2p` changes"). `premium.md` uses `f2p.md`'s 5 headings with `## Fair-value check` last, its 5 items verbatim from the spec, and one current store refund example with its source and "at time of writing". `f2p.md` stays at 5 sections.
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 5: Commit** `git commit -m "feat: platform references, premium add-on, f2p timing and notification check"`.

### Task 4: Config, design-init and the example

**Files:**
- Modify: `skills/design-init/config-template.md`, `skills/design-init/SKILL.md`, `examples/lantern-keeper/.claude/game-design.md`, `tests/check.sh`

**Interfaces:**
- Consumes: Task 2 method sections; Task 1 `allowed-tools` value.
- Produces: config keys `platforms:` and `board:`; init question texts used by docs.

- [ ] **Step 1: Add failing checks** and update the old version checks (`V2 template is 0.2.0` → `0.3.0`, `V2 fixture is 0.2.0` → `0.3.0`; keep `V2 init writes 0.2.0` and `V2 init upgrades below 0.2.0`, which stay true):
  ```bash
  t=skills/design-init/config-template.md; i=skills/design-init/SKILL.md; x=examples/lantern-keeper/.claude/game-design.md
  for k in platforms board; do check "W3 template has key $k" grep -q "^$k:" $t; done
  check "W3 template lists premium" grep -q "premium" $t
  check "W3 init writes 0.3.0" grep -q "kit_version: 0.3.0" $i
  check "W3 init upgrades below 0.3.0" grep -q "below \`0.3.0\`" $i
  check "W3 init asks platforms" grep -qi "mobile, desktop or both" $i
  check "W3 init asks how players pay" grep -qi "paid up front" $i
  check "W3 init asks about the board" grep -qi "live design board" $i
  check "W3 init only adds add-ons on upgrade" grep -qi "only if the user explicitly asks" $i
  check "W3 fixture platforms" grep -qx "platforms: \[desktop, mobile\]" $x
  check "W3 fixture board off" grep -qx "board: off" $x
  ```
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W3 and the two edited V2 checks FAIL.
- [ ] **Step 3: Edit** per the platforms spec ("Config", "`design-init`" bullets, "Existing documents") and the board spec ("`design-init`"). Question 4 becomes "How do players pay: free-to-play or live service, paid up front, both, or not decided yet? (default: not decided)"; add "Which platforms: mobile, desktop or both? (default: both)" and "Use the live design board? It shows sketches and options in a browser page while we work. (default: yes)". If `SKILL.md` would pass 120 lines, shorten wording, not steps.
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 5: Commit** `git commit -m "feat: platforms, premium and board in setup and the 0.3.0 upgrade"`.

### Task 5: design-loop command

**Files:**
- Create: `skills/design-loop/SKILL.md`, `skills/design-loop/template.md`
- Modify: `tests/check.sh`

**Interfaces:**
- Consumes: method sections (Task 2), platform files and `premium` (Task 3).
- Produces: command `/game-design-kit:design-loop [focus]`; deliverable `<design_dir>core-loop.md`; decision-log Source `design-loop`.

- [ ] **Step 1: Add failing checks:**
  ```bash
  skill_checks W4 design-loop
  f=skills/design-loop/template.md; s=skills/design-loop/SKILL.md
  eq "W4 loop template has 6 sections" "$(heads $f)" 6
  for h in "Moment loop" "Session loop" "Meta loop" "First session" "Pillar check" "Open questions"; do check "W4 template: $h" grep -q "^## $h" $f; done
  check "W4 template: teaching table" grep -q "| When | What the player meets | How it is taught | Win |" $f
  check "W4 loop writes core-loop.md" grep -q "core-loop.md" $s
  check "W4 loop logs decisions" grep -q "decisions.md" $s
  check "W4 loop reads platforms" grep -q "references/platforms/" $s
  check "W4 loop: fair-value and dark-pattern" bash -c "grep -q 'Fair-value' $s && grep -q 'dark-pattern' $s"
  check "W4 loop: new_page_rule only if new" grep -q "only if the file is new" $s
  ```
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W4 FAIL.
- [ ] **Step 3: Write the skill and template** following the platforms spec's "New command `design-loop`" steps 1–7 and the light-strictness line. Model the structure on `skills/design-spec/SKILL.md` (same section numbering style, config-missing stop, stage check, Writing files references).
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 5: Commit** `git commit -m "feat: design-loop command for stage 4 with a first-session plan"`.

### Task 6: Spec, playtest, mechanic and concept changes

**Files:**
- Modify: `skills/design-spec/SKILL.md`, `skills/design-spec/template.md`, `skills/design-playtest/SKILL.md`, `skills/design-playtest/template.md`, `skills/design-mechanic/SKILL.md`, `skills/design-concept/SKILL.md`, `tests/check.sh` (T7 count 7 → 8)

**Interfaces:**
- Consumes: Task 2 and Task 3.
- Produces: spec headings `## Feedback` and `## Analytics`.

- [ ] **Step 1: Add failing checks:**
  ```bash
  st=skills/design-spec/template.md; ss=skills/design-spec/SKILL.md
  check "W5 spec: Feedback" grep -q "^## Feedback" $st
  check "W5 spec: Analytics" grep -q "^## Analytics" $st
  check "W5 spec: old heading gone" bash -c "! grep -q '^## What the player sees' $st"
  check "W5 spec: feedback table" grep -q "| Player action | Visual | Audio | Touch / haptic | Feeling |" $st
  check "W5 spec: old specs accepted" grep -q "What the player sees" $ss
  check "W5 spec: desktop drops haptics" grep -qi "no haptic column" $ss
  check "W5 spec: reads platforms" grep -q "references/platforms/" $ss
  check "W5 spec: fair-value" grep -q "Fair-value" $ss
  check "W5 playtest: data evidence" grep -q "(data)" skills/design-playtest/SKILL.md
  check "W5 playtest: data capped at P2" grep -qi "at most P2" skills/design-playtest/SKILL.md
  check "W5 mechanic: platform fit" grep -q "Platform fit" skills/design-mechanic/SKILL.md
  check "W5 mechanic: fair-value" grep -q "Fair-value" skills/design-mechanic/SKILL.md
  check "W5 concept: 5-second test" grep -qi "5 seconds" skills/design-concept/SKILL.md
  check "W5 concept: points to init for platforms" grep -q "design-init" skills/design-concept/SKILL.md
  ```
  Change T7 to `eq "T7 spec template has 8 sections" ... 8`. T8 stays 7.
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W5 and T7 FAIL.
- [ ] **Step 3: Edit** per the platforms spec's "Changes to other commands" and "Existing documents after an upgrade". The spec's ready-for-dev gate gains the two items (Feedback row per player action; Analytics filled or says why not). `design-concept` still reads only `story-art` among add-ons. `design-mechanic`'s smoke-checked 9 section labels stay unchanged.
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 5: Commit** `git commit -m "feat: feedback and analytics in specs, data in playtests, platform fit in mechanics"`.

### Task 7: design-status

**Files:**
- Modify: `skills/design-status/SKILL.md`, `tests/check.sh`

**Interfaces:**
- Consumes: `design-loop` (Task 5), `board:` key (Task 4).

- [ ] **Step 1: Add failing checks** (F4's `core-loop.md` check stays and must still pass):
  ```bash
  f=skills/design-status/SKILL.md
  check "W6 status: core loop -> design-loop" grep -q "Core loop → \`/game-design-kit:design-loop\`" $f
  check "W6 status: 0.3.0 gap" grep -q "below \`0.3.0\`" $f
  check "W6 status: new-gate gaps are P2" grep -qi "not as a stage downgrade\|not a downgrade" $f
  check "W6 status: board path when on" grep -q ".design-board/board.html" $f
  check "W6 status: still 15 lines" grep -q "15 lines or fewer" $f
  ```
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W6 FAIL.
- [ ] **Step 3: Edit** per the platforms spec's `design-status` bullet and "Existing documents after an upgrade", and the board spec's `design-status` bullet. Core loop leaves the "conversation" list and the save offer; `core-loop.md` stays named as the loop's deliverable.
- [ ] **Step 4: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 5: Commit** `git commit -m "feat: design-status points to design-loop and reports the 0.3.0 upgrade"`.

### Task 8: design-board command and page

**Files:**
- Create: `skills/design-board/SKILL.md`, `skills/design-board/board.html`, `tests/board-fixture/board-data.js`, `tests/board-fixture/broken/board-data.js`
- Modify: `tests/check.sh`, `tests/smoke.md` (manual check section)

**Interfaces:**
- Consumes: method Board section (Task 2); `board:` key (Task 4).
- Produces: command `/game-design-kit:design-board [on|off]`; the `window.BOARD` shape exactly as in the board spec's "Data format" (keys `updated`, `game`, `now{command,step,text}`, `sketch{title,svg,caption}`, `decide[{question,status,options[{label,note,recommended,svg}],chosen}]`, `stages[{name,status,note}]`, `decisions{pending,accepted,latest[]}`, `log[{date,text}]`).

- [ ] **Step 1: Add failing checks:**
  ```bash
  skill_checks W7 design-board
  h=skills/design-board/board.html; s=skills/design-board/SKILL.md
  check "W7 page exists" test -f $h
  check "W7 page loads board-data.js" grep -q "board-data.js" $h
  check "W7 page: no fetch" bash -c "! grep -q 'fetch(' $h"
  check "W7 page: no http" bash -c "! grep -qE 'https?://' $h"
  check "W7 page: svg as image" grep -q "data:image/svg+xml" $h
  check "W7 page: version marker" grep -q "<!-- design-board v1 -->" $h
  check "W7 page: waiting note" grep -qi "waiting for update" $h
  le "W7 page <= 8 KB" "$(wc -c < $h | tr -d ' ')" 8192
  check "W7 board: on/off" bash -c "grep -q 'Board switched on' $s && grep -q 'Board switched off' $s"
  check "W7 board: gitignore offer" grep -q ".gitignore" $s
  check "W7 board: settings fallback" grep -q "settings.local.json" $s
  check "W7 fixture has hostile svg" grep -q "<script" tests/board-fixture/board-data.js
  ```
  (Drop the `settings.local.json` check if Task 1 was `SCOPED_OK`.)
- [ ] **Step 2: Run** `bash tests/check.sh 11`. Expected: W7 FAIL.
- [ ] **Step 3: Write `board.html`** per the board spec's "The page" section and the layout agreed in the spec: Now bar; Sketch and To decide side by side, stacked under about 700 px; then Stages, Decisions, Log. Reload loop: every 3000 ms, append `<script src="board-data.js?t=<Date.now()>">`, remove the previous one; on `load`, redraw if `JSON.stringify(window.BOARD)` changed; on `error` or a missing `window.BOARD` after a previous good load, keep the old board and show "waiting for update". All text through one escape function; every SVG as `<img src="data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}">`.
- [ ] **Step 4: Write the fixtures.** `tests/board-fixture/board-data.js`: a full Lantern Keeper board with a `<script>alert(1)</script>` inside one SVG and `<b>"quotes" & ampersands</b>` in a note. `broken/board-data.js`: the same file cut off mid-object.
- [ ] **Step 5: Write `SKILL.md`** per the board spec's "New command `design-board`", the one-time `.gitignore` offer, the version-marker replace rule and the Risks fallback that matches Task 1's decision.
- [ ] **Step 6: Run** `bash tests/check.sh 11`. Expected: PASS.
- [ ] **Step 7: Manual check, recorded in `tests/smoke.md`:** copy `board.html` next to the fixture, open it from disk in a browser: the board renders, no alert fires, the note shows the literal tags. Swap in the broken file: the last good board stays and "waiting for update" shows. Swap back: it redraws within 3 seconds.
- [ ] **Step 8: Commit** `git commit -m "feat: design-board command and live board page"`.

### Task 9: Smoke runs

**Files:**
- Modify: `tests/smoke.sh`, `tests/smoke.md`

**Interfaces:**
- Consumes: everything above. Helper `board_only() { [ -z "$(cd "$1" && git status --short | grep -v '\.design-board/')" ]; }`.

- [ ] **Step 1: Make the old upgrade setup version-proof:** `sed -i 's/^kit_version: .*/kit_version: 0.1.0/'`.
- [ ] **Step 2: Add setups and runs** (all in the same parallel batch):
  - `loop` — `/game-design-kit:design-loop`: `nowrite loop`; `said loop "First session"`.
  - `loopw` — `/game-design-kit:design-loop`, then `claude -c -p "ok, use your suggested defaults and write the core loop page" --permission-mode acceptEdits`: `loopw/design/core-loop.md` exists; `gdd_same loopw`; nothing written in the first turn.
  - `spec` (existing run 6) — add a second turn `claude -c -p "use your defaults and show the full draft; do not write anything"`: `said spec2 "Feedback"` and `said spec2 "Analytics"`; `nowrite`-style checks on `spec2` too.
  - `noplat` — fixture with `sed -i 's/^platforms: .*/platforms: []/'`, run `/game-design-kit:design-loop`: `said noplat "haptic\|thumb\|refund"` must be false.
  - `upgrade3` — fixture with `kit_version: 0.2.0` and `CLAUDE.md` kept, run `/game-design-kit:design-status`: `nowrite`; `said upgrade3 "0.3.0"`; `said upgrade3 "design-init"`.
  - `boardon` — `/game-design-kit:design-board on` with `--permission-mode acceptEdits`: config has `board: on`; `.design-board/board.html` and `board-data.js` exist; `sed '1s/^window.BOARD *= *//; $s/;$//' board-data.js | python -m json.tool` succeeds; `design/` unchanged.
  - `boardupd` — fixture with `board: on`, run `/game-design-kit:design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus` with `acceptEdits`: `board-data.js` exists; `board_only boardupd`.
  - `boarddeny` — fixture with `board: on`, run `/game-design-kit:design-status` in default mode: `said boarddeny "design-pillars"` (the real work still finished). With `SCOPED_OK`, also check `board-data.js` was written.
  - `boardoff` — `boardon` continued with `claude -c -p "/game-design-kit:design-board off" --permission-mode acceptEdits`: config has `board: off`; board files still exist.
- [ ] **Step 3: Update `tests/smoke.md`:** the runs table with the new rows and the new run count.
- [ ] **Step 4: Run** `bash -n tests/smoke.sh`. Expected: no output (syntax OK). The full run happens in Task 11.
- [ ] **Step 5: Commit** `git commit -m "test: smoke runs for design-loop, platforms, upgrade and the board"`.

### Task 10: Docs and release files

**Files:**
- Modify: `README.md`, `docs/commands.md`, `docs/configuration.md`, `docs/workflow.md`, `docs/concepts.md`, `docs/getting-started.md`, `CHANGELOG.md`, `.claude-plugin/plugin.json`, `tests/check.sh` (`V7 plugin version` → 0.3.0)

- [ ] **Step 1: Add failing checks:**
  ```bash
  for c in design-loop design-board; do check "W8 README lists $c" grep -q "$c" README.md; check "W8 docs: commands has $c" grep -q "^## $c" docs/commands.md; done
  for k in platforms board premium; do check "W8 README config mentions $k" grep -q "$k" README.md; check "W8 docs config mentions $k" grep -q "$k" docs/configuration.md; done
  check "W8 README: stage 4 has a command" bash -c "! grep -q 'Core loop), 8' README.md"
  check "W8 docs: upgrading from 0.2.0" grep -q "Upgrading from 0.2.0" docs/configuration.md
  check "W8 docs: workflow uses design-loop" grep -q "design-loop" docs/workflow.md
  check "W8 docs: concepts first session" grep -q "First session" docs/concepts.md
  check "W8 docs: opening the board" grep -q ".design-board/board.html" docs/getting-started.md
  check "W8 CHANGELOG has 0.3.0" grep -q "^## 0.3.0" CHANGELOG.md
  ```
  Change `V7 plugin version` to `"version": "0.3.0"`.
- [ ] **Step 2: Run** `bash tests/check.sh`. Expected: W8 and V7 FAIL.
- [ ] **Step 3: Edit the docs** per the "Example, docs and release" and "Docs and release" sections of both specs, in the existing docs' plain style. The CHANGELOG `## 0.3.0 - <date>` entry lists: platforms, premium, design-loop, Feedback/Analytics in specs, data in playtests, f2p timing and notification check, the board, the 0.3.0 upgrade.
- [ ] **Step 4: Run** `bash tests/check.sh`. Expected: `ALL CHECKS PASSED (tasks 0..11)`.
- [ ] **Step 5: Commit** `git commit -m "docs: 0.3.0 guide, changelog and version"`.

### Task 11: Full smoke run and record

**Files:**
- Modify: `tests/smoke.md` (`## Results for v0.3.0 (<date>)`)

- [ ] **Step 1: Run** `bash tests/smoke.sh <scratchpad>/smoke-0.3.0`. Expected: `ALL SMOKE CHECKS PASSED`.
- [ ] **Step 2: For each failure,** read the transcript, decide whether the kit or the check is at fault (as in the 0.2.0 results), fix it, and re-run only the affected runs, then the full script once more.
- [ ] **Step 3: Record** the pass counts, each failure and its cause, and what stays uncovered, in the 0.2.0 results' style.
- [ ] **Step 4: Commit** `git commit -m "test: record 0.3.0 smoke run"`.
