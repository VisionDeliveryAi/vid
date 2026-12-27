#!/bin/sh
# Purpose: selftest case — the setting of the spec's detail (docs/specs/SPEC-DETAIL-SPEC.md, R3; `checks/prd.sh`, join 23). The header's
# `detail: normal | cautious` and `users: <n>` are read above the first section, and a PRD without them reads as before, its last line the
# same. Refused: another word, a number of users that is none, a requirement that differs with no reason, with another word,
# or with no header line to differ from, detail: on a frame item. A step down to normal withdraws a failure only under an answer that names it as
# `<id> (<n>)` in its question, and none is called kept and gone; users: alone is no setting; a demand requirement keeps its last failure; --pause names the setting, the requirements that differ, those that
# stepped down, and a whole spec that did since the last commit. A consolidation keeps the two header lines. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-094-good.md — the fixture it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
GIT_CEILING_DIRECTORIES=$T; export GIT_CEILING_DIRECTORIES; cd "$T"
fail() { echo "detail-setting: $*" >&2; grep '^GAP' out >&2 2> /dev/null | head -n 5; exit 1; }
awk 'NR <= 3 && /^grammar: 0\.9\.4$/ { print "grammar: 0.26.11.1.2"; next }
  /^(REQ|INV)-[0-9]+( AMENDED)? \|/ { if (match($0, /fail-if: [^|]*[^ |]/)) { f = substr($0, RSTART + 9, RLENGTH - 9); n = 1; o = "(1) "
      while ((i = index(f, ", or ")) > 0) { o = o substr(f, 1, i - 1) "; (" ++n ") "; f = substr(f, i + 5) }
      $0 = substr($0, 1, RSTART + 8) o f substr($0, RSTART + RLENGTH) }
    print $0 " | plain: The owner reads this rule in plain words"; next } { print }' "$CHECKS/selftest/fixtures/prd-094-good.md" > base.md
# h <header lines> [<item> <field>]: base.md with them → v.md
h() { D=$1 I="${2:+$2 | }" F="${3:-}" awk 'BEGIN { d = ENVIRON["D"]; i = ENVIRON["I"]; f = ENVIRON["F"] } NR <= 3 && /^grammar: / { print; if (d != "") print d; next } i != "" && index($0, i) == 1 { $0 = $0 " | " f; m = 1 } { print } END { if (i != "" && !m) exit 3 }' base.md > v.md || fail "no item ${2:-}"; }
prd() { RC=0; sh "$CHECKS/prd.sh" v.md "$@" > out 2>&1 || RC=$?; }
good() { h "$@"; prd; [ "$RC" = 0 ] || fail "refused: $*"; }
bad() { w=$1; shift; h "$@"; prd; [ "$RC" != 0 ] && grep -qF "GAP  join 23$w" out || fail "not refused, or not by join 23$w: $*"; }
N='detail: normal'; NU=$(printf 'detail: normal\nusers: 1,000')
good ''; tail -n 1 out > last; ! grep -q 'detail=' last || fail 'a PRD with no detail: reads otherwise'
prd --pause; ! grep -q '^detail' out || fail 'a PRD with no detail: shows one at the pause'
good "$NU"; [ "$(sed 's/ detail=normal users=1,000//' out | tail -n 1)" = "$(cat last)" ] || fail 'the last line does not name the setting alone'
good 'detail: cautious'; good "$N"; good "$N" REQ-003 'detail: cautious — it moves money'; good 'detail: cautious' INV-001 'detail: normal — a page few read'
bad ": the header's detail:" 'detail: relaxed'; bad ": the header's detail:" "$(printf 'detail: normal\ndetail: cautious')"; for u in many 0 1,000,x; do bad ": the header's users:" "$(printf 'detail: normal\nusers: %s' "$u")"; done
good 'users: 40'; [ "$(tail -n 1 out)" = "$(cat last)" ] || fail 'users: alone changes a PRD that has no detail:'
for d in cautious 'cautious — ' 'cautious, it moves money' 'relaxed — why'; do bad " (REQ-003): detail: '" "$N" REQ-003 "detail: $d"; done
bad ' (REQ-003): it carries detail: and the header names no mode' '' REQ-003 'detail: normal — a page few read'
bad " (NG-001): detail: stands on a demand item" "$N" NG-001 'detail: normal — a frame'
# a step down: REQ-002 (cautious) goes to normal and loses its second failure
down() { h "$1" REQ-002 'detail: cautious — consent'; { cat v.md; printf '\n### 2026-08-30 (owner answer — less of the unsubscribe)\n\n```vid-prd\nREQ-002 AMENDED | functional | T1 | Every digest carries a working one-click unsubscribe that stops all digests for that address within one hour. | fail-if: (1) a digest arrives more than one hour after its address unsubscribed | serves: consent exit — the trust floor of an email product | authority: authoritative | source: seed, A-010 | covers: DIM-consent | phase: pilot | feature: FEAT-03 | arms: 1 strengthened, 2 withdrawn A-010 | plain: The owner reads this rule in plain words%s\n```\n\n```vid-prd-answers\nA-010 | human | 2026-08-30 | Q: %s | A: yes | settles: REQ-002\n```\n' "$3" "$2"; } > w.md; mv w.md v.md; prd; }
NM=' | detail: normal — few unsubscribe'
down "$N" 'may REQ-002 leave out REQ-002 (2), a sign-in before the unsubscribe?' "$NM"; [ "$RC" = 0 ] || fail 'a step down whose question lists its failure is refused'
prd --pause; grep -qx 'detail: normal, users 1000; requirements that differ: 1' out && grep -qx '  REQ-002 | normal — few unsubscribe' out && grep -q '^stepped down from cautious to normal .*: 1$' out || fail '--pause does not name the setting, the item that differs and the step down'
down "$N" 'may REQ-002 say less?' "$NM"; [ "$RC" != 0 ] && grep -qF 'GAP  join 23 (REQ-002 AMENDED): arm 2 withdrawn under A-010, which does not name it' out || fail 'a failure left out that the question did not list passes'
down "$N" 'may REQ-002 say less? | A: no, keep REQ-002 (2)' "$NM"; [ "$RC" != 0 ] && grep -qF 'withdrawn under A-010, which does not name it' out || fail 'the answer names the failure, its question does not'
down "$N" 'may REQ-002 leave out REQ-002 (2)?' "$NM"; sed 's/2 withdrawn A-010/2 retained/' v.md > w; cp w v.md; prd; [ "$RC" != 0 ] && grep -qF 'GAP  join 23 (REQ-002 AMENDED): arms: keeps 2 failure(s) and the row holds 1' out || fail 'a failure called kept is gone'
# what was decided before the setting came stays: the old withdrawal is in HEAD, the header is new
down '' 'may REQ-002 say less?' ''; mkdir o; cp v.md o/v.md; (cd o && git init -q . && git add -A && git commit -qm old); awk 'NR <= 3 && /^grammar: / { print; print "detail: cautious"; next } { print }' v.md > o/v.md
sh "$CHECKS/prd.sh" o/v.md > out 2>&1 || fail 'a project that turns the mode on is refused for a withdrawal of before'
down '' 'may REQ-002 say less?' ''; ! grep -q 'arm 2 withdrawn under A-010, which does not name it' out || fail 'a PRD with no detail: is asked for the list'
# the last failure stays, whatever the mode
sed '/^REQ-003 | /s/fail-if: [^|]*| //' base.md > w; cp base.md b0; cp w base.md; h "$N" REQ-003 'detail: normal — a page few read'; cp b0 base.md; prd; [ "$RC" != 0 ] && grep -q '^GAP  join 3 (REQ-003)' out || fail 'a requirement gone down to normal may lose its last failure'
# the whole spec steps down
mkdir g; h 'detail: cautious'; cp v.md g/v.md; git init -q g; (cd g && git add -A && git commit -qm c); h "$N"; cp v.md g/v.md; sh "$CHECKS/prd.sh" g/v.md --pause > out 2>&1 || fail 'the stepped-down spec is refused'
grep -q '^the whole spec stepped down' out || fail 'a whole spec that stepped down is not named at the pause'
# a consolidation keeps both lines
mkdir c; h "$NU"; cp v.md c/PRD.md; (cd c && sh "$CHECKS/prd-consolidate.sh" PRD.md --date 2026-09-21) > out 2>&1 || fail "the consolidation refused: $(cat out)"
grep -qx 'detail: normal' c/PRD.md && grep -qx 'users: 1,000' c/PRD.md || fail 'the consolidation loses the setting'
echo 'detail-setting: ok'
