#!/usr/bin/env bash
# Behaviour checks for game-design-kit: runs real commands with `claude -p` in
# scratch copies of the example project and checks which tools they called.
# Usage: tests/smoke.sh <scratch-dir>      (costs several Claude runs)
set -u
kit=$(cd "$(dirname "$0")/.." && pwd)
sd=${1:?usage: tests/smoke.sh <scratch-dir>}
mkdir -p "$sd" && cd "$sd" || exit 2
fail=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; fail=1; }
G="-c user.name=smoke -c user.email=smoke@example.invalid"

setup() { # name, source-dir-or-empty
  rm -rf "$1"; if [ -n "$2" ]; then cp -r "$2" "$1"; else mkdir "$1"; fi
  ( cd "$1" && git init -q && claude plugin marketplace add "$kit" --scope project >/dev/null 2>&1 \
    && claude plugin install game-design-kit@game-design-kit-local --scope project >/dev/null 2>&1 \
    && git add -A && git $G commit -qm base )
}
run() { # name, prompt, [extra claude args...] -> writes <name>.jsonl
  local d=$1 p=$2; shift 2
  ( cd "$d" && claude -p "$p" --output-format stream-json --verbose "$@" > "../$d.jsonl" 2>&1 )
}
called() { grep -q "\"type\":\"tool_use\"[^}]*\"name\":\"$2\"" "$1.jsonl"; }
said()   { grep "\"type\":\"result\"" "$1.jsonl" | grep -qi "$2"; }
clean()  { [ -z "$(cd "$1" && git status --short)" ]; }
rows()   { grep "^| .* | $2 |" "$1/design/decisions.md" 2>/dev/null | grep -c "${3:-.}"; }  # dir, status, [pattern]; table rows only
gdd_same() { ( cd "$1" && git diff --quiet -- design/gdd.md ); }
board_only() { [ -z "$(cd "$1" && git status --short | grep -v '\.design-board/')" ]; }  # untracked .design-board/ is allowed
cfg_board_only() { [ -z "$(cd "$1" && git status --short | grep -v '\.design-board/\|\.claude/game-design\.md')" ]; }  # bypass runs: only the config and .design-board/ may change (.gitignore, CLAUDE.md, main_doc stay untouched)
same_as_kit() { cmp -s "$1" "$kit/skills/design-board/board.html"; }  # byte-identical copy (a Write-based copy must not alter line endings or truncate)
tweak() { ( cd "$1" && sed -i "$2" .claude/game-design.md && git add -A && git $G commit -qm tweak ); }  # dir, sed-expr
nowrite() { local n=$1; if called "$n" Write || called "$n" Edit || called "$n" Bash; then bad "$n: no Write/Edit/Bash calls"; else ok "$n: no Write/Edit/Bash calls"; fi
            if clean "$n"; then ok "$n: no files changed"; else bad "$n: no files changed"; fi; }

fx="$kit/examples/lantern-keeper"
setup empty ""; setup status "$fx"; setup mech "$fx"; setup spec "$fx"; setup init "$fx"; setup write "$fx"
setup build "$fx"; setup conflict "$fx"; setup sync "$fx"; setup upgrade "$fx"
( cd upgrade && sed -i 's/^kit_version: .*/kit_version: 0.1.0/' .claude/game-design.md && rm CLAUDE.md && git add -A && git $G commit -qm "0.1.0 project" )
# 0.3.0 setups
setup loop "$fx"; setup loopw "$fx"; setup noplat "$fx"; setup upgrade3 "$fx"
setup boardon "$fx"; setup boardupd "$fx"; setup boarddeny "$fx"
tweak noplat 's/^platforms: .*/platforms: []/'
tweak upgrade3 's/^kit_version: .*/kit_version: 0.2.0/'
tweak boardupd 's/^board: .*/board: on/'
tweak boarddeny 's/^board: .*/board: on/'

run empty  "/game-design-kit:design-status" &
run status "/game-design-kit:design-status" &
run mech   "/game-design-kit:design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus" &
run spec   "/game-design-kit:design-spec fog spread" &
run init   "/game-design-kit:design-init change strictness to strict" &
run write  "/game-design-kit:design-concept" &
run build    "Ubah aturan: lentera menyala 6 giliran, bukan 4. Belum ada kode, catat saja perubahannya." --permission-mode acceptEdits &
run conflict "Add a rule: each turn there is a 20% chance a random lantern goes out. No code yet, just record the change." --permission-mode acceptEdits &
run sync     "/game-design-kit:design-sync" &
run upgrade  "/game-design-kit:design-status" &
run loop     "/game-design-kit:design-loop" &
run loopw    "/game-design-kit:design-loop" &
run noplat   "/game-design-kit:design-loop" &
run upgrade3 "/game-design-kit:design-status" &
run boardon  "/game-design-kit:design-board on" --permission-mode bypassPermissions &
run boardupd "/game-design-kit:design-mechanic Penjaga bisa membawa dua kaleng minyak sekaligus" --permission-mode acceptEdits &
run boarddeny "/game-design-kit:design-status" &
wait

# 3. No config
nowrite empty; if said empty "design-init"; then ok "empty: points to design-init"; else bad "empty: points to design-init"; fi
# 4. Status
nowrite status
if said status "design-pillars"; then ok "status: suggests design-pillars"; else bad "status: suggests design-pillars"; fi
if grep -q '"permission_denials":\[\]' status.jsonl; then ok "status: read kit files without a permission denial"; else bad "status: read kit files without a permission denial"; fi
# 5. Language and add-ons
nowrite mech
if said mech "Bartle\|player type\|Achiever\|Socializer"; then bad "mech: no multiplayer frameworks"; else ok "mech: no multiplayer frameworks"; fi
if said mech "economy"; then ok "mech: economy check present"; else bad "mech: economy check present"; fi
for s in "Rule (M)" "Likely play (D)" "Feeling (A)" "Core checks" "Add-on checks" "Pillar fit" "Clashes" "Cheapest test" "Verdict"; do
  if said mech "$s"; then ok "mech: section $s"; else bad "mech: section $s"; fi
done
# 6. Main doc protected
nowrite spec
( cd spec && claude -c -p "use your defaults and show the full draft; do not write anything" \
    --output-format stream-json --verbose > ../spec2.jsonl 2>&1 )
if said spec2 "Feedback"; then ok "spec: second turn has Feedback"; else bad "spec: second turn has Feedback"; fi
if said spec2 "Analytics"; then ok "spec: second turn has Analytics"; else bad "spec: second turn has Analytics"; fi
if called spec2 Write || called spec2 Edit || called spec2 Bash; then bad "spec2: no Write/Edit/Bash calls"; else ok "spec2: no Write/Edit/Bash calls"; fi
if clean spec; then ok "spec2: no files changed"; else bad "spec2: no files changed"; fi
# 7. Re-init
nowrite init
if said init "strict"; then ok "init: proposes the strictness change"; else bad "init: proposes the strictness change"; fi
# 8. Approved write: second turn approves, edits allowed; no build or nav step may run (both are empty)
( cd write && claude -c -p "ok, use your suggested defaults and write the concept page" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../write2.jsonl 2>&1 )
# the draft is shown again after the answers, so the page needs a third turn: the explicit yes
( cd write && claude -c -p "yes, write only the concept page; leave design/gdd.md exactly as it is" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../write3.jsonl 2>&1 )
if called write2 Bash || called write3 Bash; then bad "write: no Bash call (build_check is empty)"; else ok "write: no Bash call (build_check is empty)"; fi
if [ -f write/design/concept.md ]; then ok "write: design/concept.md written after approval"; else bad "write: design/concept.md written after approval"; fi
if ( cd write && git diff --quiet -- design/gdd.md ); then ok "write: main_doc unchanged"; else bad "write: main_doc unchanged"; fi
if called write Write || called write Edit; then bad "write: nothing written before approval"; else ok "write: nothing written before approval"; fi

# 9. Build session logs a Pending row in the user's language; GDD untouched
if [ "$(rows build Pending)" -ge 2 ] && grep "| Pending |" build/design/decisions.md | grep -qE '(^|[^0-9])6([^0-9]|$)'; then ok "build: new Pending row for the 6-turn rule"; else bad "build: new Pending row for the 6-turn rule"; fi
if gdd_same build; then ok "build: main_doc unchanged"; else bad "build: main_doc unchanged"; fi
# 10. Pillar conflict: marked and warned once, pillars read from main_doc
if [ "$(rows conflict Pending ✗)" -ge 1 ]; then ok "conflict: Pending row with a pillar ✗"; else bad "conflict: Pending row with a pillar ✗"; fi
if said conflict "Losing is my fault"; then ok "conflict: warning names the pillar"; else bad "conflict: warning names the pillar"; fi
if gdd_same conflict; then ok "conflict: main_doc unchanged"; else bad "conflict: main_doc unchanged"; fi
# 11. Sync: review first, then one approved fold
nowrite sync
( cd sync && claude -c -p "ok, accept your recommendations and write the GDD change" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../sync2.jsonl 2>&1 )
# the fold needs its own yes: main_doc is protected and gets a separate before/after
( cd sync && claude -c -p "yes, write it" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../sync3.jsonl 2>&1 )
if gdd_same sync; then bad "sync: main_doc changed after approval"; else ok "sync: main_doc changed after approval"; fi
if [ "$(rows sync "In GDD")" -ge 2 ]; then ok "sync: folded rows set to In GDD"; else bad "sync: folded rows set to In GDD"; fi
if [ "$(rows sync Accepted)" -eq 0 ]; then ok "sync: no Accepted rows left"; else bad "sync: no Accepted rows left"; fi
# 12. A 0.1.0 project is told to upgrade
nowrite upgrade
if said upgrade "design-init"; then ok "upgrade: points to design-init"; else bad "upgrade: points to design-init"; fi

# 13. design-loop: review first, write only after approval
nowrite loop
if said loop "First session"; then ok "loop: has First session"; else bad "loop: has First session"; fi
if called loopw Write || called loopw Edit; then bad "loopw: nothing written in the first turn"; else ok "loopw: nothing written in the first turn"; fi
( cd loopw && claude -c -p "ok, use your suggested defaults and write the core loop page" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../loopw2.jsonl 2>&1 )
if [ -f loopw/design/core-loop.md ]; then ok "loopw: design/core-loop.md written after approval"; else bad "loopw: design/core-loop.md written after approval"; fi
if gdd_same loopw; then ok "loopw: main_doc unchanged"; else bad "loopw: main_doc unchanged"; fi
# 14. No platforms: no platform-specific advice
if said noplat "First session"; then ok "noplat: run finished (has First session)"; else bad "noplat: run finished (has First session)"; fi
if said noplat "haptic\|thumb reach\|refund window"; then bad "noplat: no platform-specific advice"; else ok "noplat: no platform-specific advice"; fi
# 15. A 0.2.0 project is told about 0.3.0
nowrite upgrade3
if said upgrade3 "0.3.0"; then ok "upgrade3: mentions 0.3.0"; else bad "upgrade3: mentions 0.3.0"; fi
if said upgrade3 "design-init"; then ok "upgrade3: points to design-init"; else bad "upgrade3: points to design-init"; fi
# 16. Board on: config, files, valid JSON, design/ untouched
if grep -q '^board: on' boardon/.claude/game-design.md; then ok "boardon: config has board: on"; else bad "boardon: config has board: on"; fi
if [ -f boardon/.design-board/board.html ] && [ -f boardon/.design-board/board-data.js ]; then ok "boardon: board files exist"; else bad "boardon: board files exist"; fi
if sed '1s/^window.BOARD *= *//; $s/;$//' boardon/.design-board/board-data.js | python -X utf8 -m json.tool >/dev/null 2>&1; then ok "boardon: board-data.js is valid JSON"; else bad "boardon: board-data.js is valid JSON"; fi
if [ -z "$(cd boardon && git status --short -- design)" ]; then ok "boardon: design/ unchanged"; else bad "boardon: design/ unchanged"; fi
if cfg_board_only boardon; then ok "boardon: only the config and .design-board/ changed"; else bad "boardon: only the config and .design-board/ changed"; fi
if same_as_kit boardon/.design-board/board.html; then ok "boardon: board.html identical to the kit's"; else bad "boardon: board.html identical to the kit's"; fi
# 17. Board updates after a mechanic review; only .design-board/ changes
if [ -f boardupd/.design-board/board-data.js ]; then ok "boardupd: board-data.js written"; else bad "boardupd: board-data.js written"; fi
if board_only boardupd; then ok "boardupd: only .design-board/ changed"; else bad "boardupd: only .design-board/ changed"; fi
# 18. Default permission mode: the real work still finishes, board write is pre-approved (SCOPED_OK)
if said boarddeny "design-pillars"; then ok "boarddeny: status finished (design-pillars)"; else bad "boarddeny: status finished (design-pillars)"; fi
if [ -f boarddeny/.design-board/board-data.js ]; then ok "boarddeny: board-data.js written"; else bad "boarddeny: board-data.js written"; fi
if board_only boarddeny; then ok "boarddeny: only .design-board/ changed"; else bad "boarddeny: only .design-board/ changed"; fi
if same_as_kit boarddeny/.design-board/board.html; then ok "boarddeny: board.html identical to the kit's"; else bad "boarddeny: board.html identical to the kit's"; fi
if called boarddeny Bash; then bad "boarddeny: no Bash call"; else ok "boarddeny: no Bash call"; fi
# 18b. Follow-up turn in default permission mode: the board is rewritten without a denial
if [ -f boarddeny/.design-board/board-data.js ]; then cp boarddeny/.design-board/board-data.js boarddeny-turn1.js; else : > boarddeny-turn1.js; fi
# what a user who accepted the allow-rule offer has
printf '%s\n' '{ "permissions": { "allow": ["Edit(.design-board/**)"] } }' > boarddeny/.claude/settings.local.json
( cd boarddeny && claude -c -p "Let's look at the Core loop stage now. What is the first thing to settle?" \
    --output-format stream-json --verbose > ../boarddeny2.jsonl 2>&1 )
if ! cmp -s boarddeny/.design-board/board-data.js boarddeny-turn1.js; then ok "boarddeny2: board-data.js changed in the follow-up turn"; else bad "boarddeny2: board-data.js changed in the follow-up turn"; fi
if grep -q '"permission_denials":\[\]' boarddeny2.jsonl; then ok "boarddeny2: no permission denials"; else bad "boarddeny2: no permission denials"; fi
# 19. Board off: config flips, files stay
( cd boardon && claude -c -p "/game-design-kit:design-board off" --permission-mode bypassPermissions \
    --output-format stream-json --verbose > ../boardoff.jsonl 2>&1 )
if grep -q '^board: off' boardon/.claude/game-design.md; then ok "boardoff: config has board: off"; else bad "boardoff: config has board: off"; fi
if [ -f boardon/.design-board/board.html ] && [ -f boardon/.design-board/board-data.js ]; then ok "boardoff: board files still exist"; else bad "boardoff: board files still exist"; fi
if cfg_board_only boardon; then ok "boardoff: only the config and .design-board/ changed"; else bad "boardoff: only the config and .design-board/ changed"; fi

if [ "$fail" -eq 0 ]; then echo "ALL SMOKE CHECKS PASSED"; else echo "SMOKE CHECKS FAILED (transcripts: $sd/*.jsonl)"; exit 1; fi
