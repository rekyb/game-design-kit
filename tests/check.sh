#!/usr/bin/env bash
# Structural checks for game-design-kit, taken from the plan's Verify steps.
# Usage: tests/check.sh [LAST_TASK]   (runs the checks for tasks 0..LAST_TASK; default 11)
set -u
cd "$(dirname "$0")/.."
last=${1:-11}
fail=0
ok()   { echo "PASS  $1"; }
bad()  { echo "FAIL  $1"; fail=1; }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
eq()   { local name=$1 got=$2 want=$3; if [ "$got" = "$want" ]; then ok "$name"; else bad "$name (got '$got', want '$want')"; fi; }
le()   { local name=$1 got=$2 max=$3; if [ -n "$got" ] && [ "$got" -le "$max" ]; then ok "$name"; else bad "$name (got '$got', max $max)"; fi; }
heads() { [ -f "$1" ] && grep -c "^## " "$1" || echo 0; }
lines() { [ -f "$1" ] && wc -l < "$1" | tr -d ' ' || echo ""; }

skill_ok() { # frontmatter has exactly the 4 required keys plus allowed-tools: Read, Edit(.design-board/**)
  local f=$1
  [ -f "$f" ] || return 1
  local fm; fm=$(awk 'NR==1&&/^---$/{on=1;next} on&&/^---$/{exit} on' "$f")
  local keys; keys=$(printf '%s\n' "$fm" | grep -oE '^[a-z-]+:' | sort | tr '\n' ' ')
  [ "$keys" = "allowed-tools: argument-hint: description: disable-model-invocation: name: " ] || return 1
  printf '%s\n' "$fm" | grep -qx 'allowed-tools: Read, Edit(.design-board/\*\*)' || return 1
  printf '%s\n' "$fm" | grep -qx 'disable-model-invocation: true'
}
reads_method() { grep -q 'CLAUDE_PLUGIN_ROOT}/references/method.md' "$1" && grep -q '.claude/game-design.md' "$1" && grep -q 'design-init' "$1"; }

check "plugin validates" claude plugin validate .

if [ "$last" -ge 0 ]; then
  check "T0 plugin.json exists" test -f .claude-plugin/plugin.json
  check "T0 marketplace.json exists" test -f .claude-plugin/marketplace.json
  check "T0 README.md exists" test -f README.md
  check "T0 CHANGELOG.md exists" test -f CHANGELOG.md
  check "T0 .gitignore exists" test -f .gitignore
fi

if [ "$last" -ge 1 ]; then
  eq "T1 method.md has 12 sections" "$(heads references/method.md)" 12
  le "T1 method.md <= 200 lines" "$(lines references/method.md)" 200
  for f in core/sdt core/flow core/rite addons/story-art addons/multiplayer addons/economy addons/mastery; do
    eq "T1 $f.md has 4 sections" "$(heads references/$f.md)" 4
    le "T1 $f.md <= 80 lines" "$(lines references/$f.md)" 80
  done
  eq "T1 addons/f2p.md has 5 sections" "$(heads references/addons/f2p.md)" 5
  le "T1 addons/f2p.md <= 80 lines" "$(lines references/addons/f2p.md)" 80
fi

skill_checks() { # task name
  local t=$1 n=$2 f=skills/$2/SKILL.md
  check "$t $n frontmatter keys" skill_ok "$f"
  le "$t $n SKILL.md <= 120 lines" "$(lines $f)" 120
  if [ "$n" != design-init ]; then check "$t $n reads method.md and config" reads_method "$f"; fi
}

if [ "$last" -ge 2 ]; then
  skill_checks T2 design-init
  check "T2 config-template.md exists" test -f skills/design-init/config-template.md
  check "T2 boundary-snippet.md has the section" grep -q "^## Design and code" skills/design-init/boundary-snippet.md
  check "T2 fixture config exists" test -f examples/lantern-keeper/.claude/game-design.md
  check "T2 fixture gdd exists" test -f examples/lantern-keeper/design/gdd.md
  check "T2 fixture addons = [economy]" grep -qx 'addons: \[economy\]' examples/lantern-keeper/.claude/game-design.md
  for k in kit_version game design_dir main_doc build_check new_page_rule strictness addons; do
    check "T2 template has key $k" grep -q "^$k:" skills/design-init/config-template.md
  done
fi
if [ "$last" -ge 3 ]; then skill_checks T3 design-status; fi
if [ "$last" -ge 4 ]; then
  skill_checks T4 design-concept
  eq "T4 concept template has 6 sections" "$(heads skills/design-concept/template.md)" 6
fi
if [ "$last" -ge 5 ]; then
  skill_checks T5 design-pillars
  eq "T5 pillars template has 4 sections" "$(heads skills/design-pillars/template.md)" 4
fi
if [ "$last" -ge 6 ]; then
  skill_checks T6 design-mechanic
  check "T6 mechanic has Add-on checks" grep -q "Add-on checks" skills/design-mechanic/SKILL.md
fi
if [ "$last" -ge 7 ]; then
  skill_checks T7 design-spec
  eq "T7 spec template has 8 sections" "$(heads skills/design-spec/template.md)" 8
fi
if [ "$last" -ge 8 ]; then
  skill_checks T8 design-playtest
  eq "T8 playtest template has 7 sections" "$(heads skills/design-playtest/template.md)" 7
fi
if [ "$last" -ge 9 ]; then
  check "T9 tests/smoke.md exists" test -f tests/smoke.md
  check "T9 no real project names" bash -c '! grep -rqiE "sire""n|warne""t|mampi""r|dari 3 p""c|rp 5\\.000|renovas""i|sebla""k" --exclude-dir=.git --exclude-dir=.superpowers --exclude=SESSIONS.md .'
  check "T9 CHANGELOG has 0.1.0" grep -q "0.1.0" CHANGELOG.md
  for s in "What it is" "Install" "Commands" "Config reference" "Frameworks"; do
    check "T9 README has '$s'" grep -q "^## $s" README.md
  done
  # Final review fixes
  check "F1 method: switched-off add-ons are never mentioned" grep -q "Never mention an add-on's frameworks unless" references/method.md
  check "F2 smoke: asserts on tool calls" grep -q "stream-json" tests/smoke.md
  check "F2 smoke: has an approved-write run" grep -q "Approved write" tests/smoke.md
  check "F3 method: missing main_doc handled" grep -q "If \`main_doc\` does not exist" references/method.md
  check "F3 init: offers a main_doc skeleton" grep -q "skeleton" skills/design-init/SKILL.md
  for f in research.md core-loop.md prototypes/ scope.md handoff.md; do
    check "F4 status: conversation stages save to $f" grep -q "$f" skills/design-status/SKILL.md
  done
  check "F5 method: status values stay English" grep -q "status values" references/method.md
  for n in concept pillars spec playtest; do
    check "F6 $n: new_page_rule only for a new file" grep -q "only if the file is new" skills/design-$n/SKILL.md
  done
  check "F7 init: design_dir ends with /" grep -q "ends with \`/\`" skills/design-init/SKILL.md
fi

if [ "$last" -ge 10 ]; then
  # 0.2.0: decision log and design-sync
  check "V1 method has Decision log" grep -q "^## Decision log" references/method.md
  check "V1 method: log path" grep -q "decisions.md" references/method.md
  for s in Pending Accepted Dropped "In GDD"; do check "V1 method: status $s" grep -q "$s" references/method.md; done
  check "V1 method: design rule change defined" grep -qi "design rule change" references/method.md
  check "V1 log template exists" test -f skills/design-sync/log-template.md
  check "V1 log template columns" grep -q "| Date | Decision | Status | Source | Pillars |" skills/design-sync/log-template.md
  sn=skills/design-init/boundary-snippet.md
  check "V2 snippet heading" grep -q "^## Design and code" $sn
  for w in "<design_dir>decisions.md" Pending pillars.md design-sync "bug fix" "<main_doc>"; do check "V2 snippet mentions $w" grep -q "$w" $sn; done
  le "V2 snippet <= 30 lines" "$(lines $sn)" 30
  check "V2 init writes 0.2.0" grep -q "kit_version: 0.2.0" skills/design-init/SKILL.md
  check "V2 init upgrades below 0.2.0" grep -q "below \`0.2.0\`" skills/design-init/SKILL.md
  check "V2 template is 0.3.0" grep -qx "kit_version: 0.3.0" skills/design-init/config-template.md
  check "V2 fixture is 0.3.0" grep -qx "kit_version: 0.3.0" examples/lantern-keeper/.claude/game-design.md
  check "V2 fixture CLAUDE.md has the log rule" grep -q "design/decisions.md" examples/lantern-keeper/CLAUDE.md
  for s in Pending Accepted Dropped "In GDD"; do check "V2 fixture log has $s" grep -q "| $s |" examples/lantern-keeper/design/decisions.md; done
  skill_checks V3 design-sync
  f=skills/design-sync/SKILL.md
  check "V3 sync: nothing to sync stops" grep -qi "nothing to sync" $f
  check "V3 sync: groups of up to 3" grep -q "up to 3" $f
  check "V3 sync: exception marker" grep -q "· exception" $f
  check "V3 sync: one before/after" grep -qi "one before/after" $f
  check "V3 sync: sets In GDD" grep -q "In GDD" $f
  check "V3 sync: new_page_rule only if new" grep -q "only if the file is new" $f
  for n in mechanic playtest spec; do
    check "V4 $n writes the decision log" grep -q "decisions.md" skills/design-$n/SKILL.md
    check "V4 $n names design-sync" grep -q "design-sync" skills/design-$n/SKILL.md
  done
  check "V4 mechanic: offer only on keep" grep -qi "only if the verdict is keep\|only when the verdict is keep" skills/design-mechanic/SKILL.md
  f=skills/design-status/SKILL.md
  check "V5 status reads the log" grep -q "decisions.md" $f
  check "V5 status points to design-sync" grep -q "design-sync" $f
  check "V5 status: lag line" grep -q "Decision log:" $f
  check "V5 status: upgrade gap" grep -q "below \`0.2.0\`" $f
  check "V5 status: still 15 lines" grep -q "15 lines or fewer" $f
  check "V7 README lists design-sync" grep -q "design-sync" README.md
  check "V7 docs: commands has design-sync" grep -q "^## design-sync" docs/commands.md
  check "V7 docs: workflow mentions the log" grep -q "decisions.md" docs/workflow.md
  check "V7 CHANGELOG has 0.2.0" grep -q "^## 0.2.0" CHANGELOG.md
  check "V7 plugin version" grep -q '"version": "0.3.0"' .claude-plugin/plugin.json
  # Final review fixes (0.2.0)
  check "G1 init offers the section whatever the version" grep -q "whatever the \`kit_version\`" skills/design-init/SKILL.md
  check "G1 init records a declined section" grep -q "Design and code section declined" skills/design-init/SKILL.md
  check "G1 status honours a declined section" grep -q "Design and code section declined" skills/design-status/SKILL.md
  for f in skills/design-init/boundary-snippet.md examples/lantern-keeper/CLAUDE.md docs/configuration.md; do
    check "G2 $f: no unapproved GDD open item" bash -c "! grep -q 'open item in the main design document' $f"
  done
  check "G3 spec logs settled or changed rules" grep -q "settles or changes" skills/design-spec/SKILL.md
  check "G4 docs: build-session exception to 'nothing written'" grep -q "build sessions" docs/getting-started.md
  check "G4 docs: re-run init mentions the upgrade" grep -q "0.2.0" docs/getting-started.md
fi

if [ "$last" -ge 11 ]; then
  # 0.3.0: platforms, first session, feedback and the board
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
  # Task 3: platform references, premium, f2p additions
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
  # Task 4: config, design-init, example
  t=skills/design-init/config-template.md; i=skills/design-init/SKILL.md; x=examples/lantern-keeper/.claude/game-design.md
  for k in platforms board; do check "W3 template has key $k" grep -q "^$k:" $t; done
  check "W3 template lists premium" grep -q "premium" $t
  check "W3 init writes 0.3.0" grep -q "kit_version: 0.3.0" $i
  check "W3 init offers .gitignore for the board" grep -q "gitignore" $i
  check "W3 init offers the allow rule" grep -q "settings.local.json" $i
  check "W3 init upgrades below 0.3.0" grep -q "below \`0.3.0\`" $i
  check "W3 init asks platforms" grep -qi "mobile, desktop or both" $i
  check "W3 init asks how players pay" grep -qi "paid up front" $i
  check "W3 init asks about the board" grep -qi "live design board" $i
  check "W3 init only adds add-ons on upgrade" grep -qi "only if the user explicitly asks" $i
  check "W3 fixture platforms" grep -qx "platforms: \[desktop, mobile\]" $x
  check "W3 fixture board off" grep -qx "board: off" $x
  # Task 5: design-loop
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
  # Task 6: spec, playtest, mechanic, concept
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
  check "W5 concept: points to init for platforms" grep -q "suggesting \`/game-design-kit:design-init\` to set \`platforms\`" skills/design-concept/SKILL.md
  # Task 7: design-status
  f=skills/design-status/SKILL.md
  check "W6 status: core loop -> design-loop" grep -q "Core loop → \`/game-design-kit:design-loop\`" $f
  check "W6 status: 0.3.0 gap" grep -q "below \`0.3.0\`" $f
  check "W6 status: new-gate gaps are P2" grep -qi "not as a stage downgrade\|not a downgrade" $f
  check "W6 status: board path when on" grep -q ".design-board/board.html" $f
  check "W6 status: still 15 lines" grep -q "15 lines or fewer" $f
  # Task 8: design-board
  skill_checks W7 design-board
  h=skills/design-board/board.html; s=skills/design-board/SKILL.md
  check "W7 page exists" test -f $h
  check "W7 page loads board-data.js" grep -q "board-data.js" $h
  check "W7 page: no fetch" bash -c "! grep -q 'fetch(' $h"
  check "W7 page: no network URLs" bash -c "! sed 's#http://www\.w3\.org/2000/svg##g' $h | grep -qE 'https?://'"
  check "W7 page: svg as image" grep -q "data:image/svg+xml" $h
  check "W7 page: version marker" grep -q "<!-- design-board v1 -->" $h
  check "W7 page: waiting note" grep -qi "waiting for update" $h
  le "W7 page <= 8 KB" "$(wc -c < $h | tr -d ' ')" 8192
  check "W7 board: on/off" bash -c "grep -q 'Board switched on' $s && grep -q 'Board switched off' $s"
  check "W7 board: gitignore offer" grep -q ".gitignore" $s
  check "W7 fixture has hostile svg" grep -q "<script" tests/board-fixture/board-data.js
  # Docs and release (0.3.0)
  for c in design-loop design-board; do check "W8 README lists $c" grep -q "$c" README.md; check "W8 docs: commands has $c" grep -q "^## $c" docs/commands.md; done
  for k in platforms board premium; do check "W8 README config mentions $k" grep -q "$k" README.md; check "W8 docs config mentions $k" grep -q "$k" docs/configuration.md; done
  check "W8 README: stage 4 has a command" bash -c "! grep -q 'Core loop), 8' README.md"
  check "W8 docs: upgrading from 0.2.0" grep -q "Upgrading from 0.2.0" docs/configuration.md
  check "W8 docs: workflow uses design-loop" grep -q "design-loop" docs/workflow.md
  check "W8 docs: concepts first session" grep -q "First session" docs/concepts.md
  check "W8 docs: opening the board" grep -q ".design-board/board.html" docs/getting-started.md
  check "W8 CHANGELOG has 0.3.0" grep -q "^## 0.3.0" CHANGELOG.md
fi

if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASSED (tasks 0..$last)"; else echo "CHECKS FAILED"; exit 1; fi
