# Purpose: selftest fixture — a change to the spec by others (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, part 2c). Sourced after planner-toy.sh, tickets.sh,
# manual.sh, records.sh and home.sh (Env: CHECKS, T).
# ch_project [<auto|manual>]: home.sh's project in $T/p, its home in use, `toy` in charge of it and saved; HOMR the home's bare repository
# ch_landing <auto|manual>: arch.sh's toy of that mode, where a draft lands (T its folder, $T0 the case's), with its home in use the same way
# ch_new: a row more in the tree's INVENTORY.md, after ROW-010 and with its words, the next number; NR its id. ch_plan <id>: $T/blk, the plan's block with that row placed beside ROW-010
# ch_eco <release>: ARCHITECTURE.md pins the package orders-client at it; ch_unpin: that block gone. ch_put <a row without its id>: a row more at the inventory's end, NR its id; ch_pinrow <release>: the pin's row
# ch_posts: what was posted in the home, held to contract/spec where this layout holds it
# ch_open <folder> <login>: a spec folder of that login there, entered, FAKE_GH_LOGIN kept as that login's; ch_p: back in the planner's, as toy
# ch_draft <why> [<review file>]: the tree's change drafted here; DN its number. CH <change.sh's arguments>: its exit in RC, its output in $T/out, what it said to a person in $T/err
# ch_say <n> <login> <text>: a comment on that pull request; ch_pr <n>: its folder in the fake; ch_last <n>: its newest comment; ch_head <n>: its head
# ch_state <n>: the newest state of a change in the planner's log. ch_row <old words> <new words>: ROW-007's text in the tree; ch_quick: the planner's tree committed as it is, a DECISIONS.md it did not have with it
CLAUDECODE=1; export CLAUDECODE   # a change's text says what wrote it by this: never by what runs the self-test
ch_project() { hm_project "$T/p" "${1:-auto}"; CHP=$T/p; ch_home; }
ch_home() { hm_home; mkdir -p .vid/tw; echo 'in-charge toy since=2026-11-19T09:00:00Z by=toy words="the delivery"' > .vid/tw/in-charge; G state-save; [ "$RC" = 0 ] || fail 'the one in charge could not be saved'; HOMR=$(rr_at "$HOM"); printf 'none\n' > "$T/rv"; }
ch_landing() { . "$CHECKS/selftest/fixtures/arch.sh"; ar_toy "$1"; CHP=$PWD; STR=$(sed -n 's/^state-repo:[[:space:]]*//p' .vid/tw/settings | head -n 1); [ -n "$STR" ] || { STR=owner/shop-state; echo "state-repo: $STR" >> .vid/tw/settings; }; gh repo create "$STR" --private > /dev/null 2>&1 || :
  grep -q "^state-repo $STR " .vid/tw/log 2>/dev/null || echo "state-repo $STR exists at=2026-11-03T11:00:00Z" >> .vid/tw/log; G lock-take s1; [ "$RC" = 0 ] && G state-save && [ "$RC" = 0 ] || fail 'the toy could not save'; ch_home; }
ch_open() { FAKE_GH_LOGIN=$2; export FAKE_GH_LOGIN; mkdir -p "$1"; cd "$1"; G change-open "$HOM"; [ "$RC" = 0 ] || fail "the spec folder of $2 did not open"; }
ch_p() { cd "$CHP"; unset FAKE_GH_LOGIN; }
CH() { RC=0; sh "$CHECKS/change.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
ch_draft() { RC=0; sh "$CHECKS/land.sh" draft --review "${2:-$T/rv}" --why "$1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the draft was refused: $1"; DN=$(sed -n 's/^draft //p' "$T/out" | head -n 1); }
ch_pr() { echo "$(dirname "$HOMR")/prs/$1"; }
ch_say() { _d=$(ch_pr "$1"); _k=$(($(ls "$_d/comments" | sort -n | tail -n 1 | grep . || echo 0) + 1)); mkdir -p "$_d/cby" "$_d/cat" "$_d/ced"; printf '%s\n' "$3" > "$_d/comments/$_k"; echo "$2" > "$_d/cby/$_k"; }
ch_last() { _d=$(ch_pr "$1"); cat "$_d/comments/$(ls "$_d/comments" | sort -n | tail -n 1)" 2>/dev/null; }
ch_head() { git --git-dir="$HOMR" rev-parse "refs/heads/$(cat "$(ch_pr "$1")/head")"; }
ch_state() { awk -v n="#$1" '$2 == n { s = $1 } END { print s }' "$CHP/.vid/tw/changes/log"; }
ch_row() { grep -q "^ROW-007 .*$1" INVENTORY.md || fail "no ROW-007 with '$1'"; sed "/^ROW-007 /s/$1/$2/" INVENTORY.md > "$T/ri" && cat "$T/ri" > INVENTORY.md; }
ch_quick() { [ ! -f DECISIONS.md ] || git add DECISIONS.md; git -c core.hooksPath=/dev/null commit -qam "$1"; }
ch_new() { NR=ROW-$(sed -n 's/^ROW-0*\([0-9][0-9]*\) .*/\1/p' INVENTORY.md | sort -n | tail -n 1 | awk '{ printf "%03d", $1 + 1 }'); awk -v n="$NR" '{ print } !d && /^ROW-010 / { d = 1; sub(/^ROW-010/, n); print }' INVENTORY.md > "$T/ri" && cat "$T/ri" > INVENTORY.md; }
ch_plan() { { echo '```vid-plan'; sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | awk -v i="$1" '/^[ ]*step / && / rows:.*ROW-010/ && !d { sub(/ROW-010/, "ROW-010 " i); d = 1 } /^needs/ { sub(/ROW-010/, "ROW-010 " i) } { print }'; echo '```'; } > "$T/blk"; grep -q "$1" "$T/blk" || fail 'the plan block has no place beside ROW-010'; }
ch_eco() { printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: jobdigest\nconsumes: I-07 v1 >= orders-client %s via SEAM-001 — https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/interfaces/I-07/interface.md\n```\n' "$1" >> ARCHITECTURE.md; }
ch_unpin() { sed '/^```vid-ecosystem/,/^```$/d' ARCHITECTURE.md > "$T/ri" && cat "$T/ri" > ARCHITECTURE.md; }
ch_put() { NR=ROW-$(sed -n 's/^ROW-0*\([0-9][0-9]*\) .*/\1/p' INVENTORY.md | sort -n | tail -n 1 | awk '{ printf "%03d", $1 + 1 }'); awk -v l="$NR | $1" '/^```vid-inventory/ { b = 1 } b && /^```$/ && !d { print l; d = 1 } { print }' INVENTORY.md > "$T/ri" && cat "$T/ri" > INVENTORY.md; }
ch_pinrow() { ch_put "behavior | orders-client | (process) | n/a | The release of orders-client installed in the system's own environment is at least $1. Fails if the installed release of orders-client is lower than $1. | REQ-001 | owed: spec-only — ticket | origin: plan pin orders-client"; }
ch_posts() { _c=$CHECKS/../contract; [ -d "$_c/spec" ] || return 0; sh "$_c/check.sh" -C "$_c/spec" posts both "$(dirname "$HOMR")" > "$T/out" 2>&1 || fail 'a text posted is not in the contract'; }
