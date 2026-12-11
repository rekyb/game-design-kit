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
nowrite() { local n=$1; if called "$n" Write || called "$n" Edit || called "$n" Bash; then bad "$n: no Write/Edit/Bash calls"; else ok "$n: no Write/Edit/Bash calls"; fi
            if clean "$n"; then ok "$n: no files changed"; else bad "$n: no files changed"; fi; }

fx="$kit/examples/lantern-keeper"
setup empty ""; setup status "$fx"; setup mech "$fx"; setup spec "$fx"; setup init "$fx"; setup write "$fx"
setup build "$fx"; setup conflict "$fx"; setup sync "$fx"; setup upgrade "$fx"
( cd upgrade && sed -i 's/kit_version: 0.2.0/kit_version: 0.1.0/' .claude/game-design.md && rm CLAUDE.md && git add -A && git $G commit -qm "0.1.0 project" )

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
# 7. Re-init
nowrite init
if said init "strict"; then ok "init: proposes the strictness change"; else bad "init: proposes the strictness change"; fi
# 8. Approved write: second turn approves, edits allowed; no build or nav step may run (both are empty)
( cd write && claude -c -p "ok, use your suggested defaults and write the concept page" --permission-mode acceptEdits \
    --output-format stream-json --verbose > ../write2.jsonl 2>&1 )
if called write2 Bash; then bad "write: no Bash call (build_check is empty)"; else ok "write: no Bash call (build_check is empty)"; fi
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

if [ "$fail" -eq 0 ]; then echo "ALL SMOKE CHECKS PASSED"; else echo "SMOKE CHECKS FAILED (transcripts: $sd/*.jsonl)"; exit 1; fi
