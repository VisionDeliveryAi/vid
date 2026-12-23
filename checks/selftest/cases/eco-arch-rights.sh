#!/bin/sh
# Purpose: selftest case — EC-10 (ECOSYSTEM): every change to the vid-ecosystem block is an architecture change, the owner's, and
# lands through the owner's door, in today's landing order. On the writer's toy in GitHub auto (fixtures/tw-toy.sh, the fake gh)
# under the real pre-commit hook (stub courts; the real label join and law files; ecosystem.sh beside them for the block's court),
# the first job feed (SEAM-002) is another system's I-07: a first landing (land.sh draft, the owner's yes) writes the block pinning
# I-07 v1 >= feed-client 1.2.0 via SEAM-002, SEAM-002's purpose naming I-07 v1 and the pin's row (EC-11) placed in S02 (where planner.sh knows a pin's origin, lane A's; before it, no pin row). Then the
# answer to an architecture question moves the pin to v2 >= 2.0.0: the block, a decision line labelled with ingest that names
# SEAM-002 in its text, SEAM-002's purpose naming I-07 v2 with its probe unpaid, the pin row's release. Its yes lands three commits,
# in order: ARCHITECTURE.md; INVENTORY.md; DECISIONS.md (FP-P2 §11.2: the decisions last); SEAM-002 and the pin row are reset (.vid/decide/landed). Where
# skills/ is beside checks/, the vid-ecosystem skill states EC-10's rights: every block change the owner's, through the door; the
# dev side never changes the block and writes to the hub one file alone, an engineer's changes/<release>.md, a DevAgent nothing;
# a DevAgent's need is `Question: architecture —`; ViD's standing lines are the owner's. Env: CHECKS.
# selftest-reads: the files checks/planner.sh, skills/vid-ecosystem/SKILL.md — the skill text and the script it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "eco-arch-rights: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; git config user.email vid@selftest; git config user.name vid
mkdir -p checks/hooks; for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\necho "%s ok"\n' "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" "$CHECKS/lawfiles" "$CHECKS/ecosystem.sh" "$CHECKS/lib.sh" checks/
printf '.ran/\n' >> .gitignore; g add -A && g commit -qm 'the courts'; git config core.hooksPath checks/hooks
tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
LS=$CHECKS/land.sh; printf 'none\n' > "$T/rv"
ld() { RC=0; sh "$LS" "$@" > "$T/out" 2>&1 || RC=$?; }
C1=0123456789abcdef0123456789abcdef01234567; C2=89abcdef0123456789abcdef0123456789abcdef
LK() { printf 'https://github.com/acme-eco/hub/blob/%s/interfaces/I-07/interface.md' "$1"; }
# pin <v> <release> <commit>: the block, SEAM-002's purpose and the pin row at that version and release
pin() { awk '/^```vid-ecosystem/ { s = 1 } !s { print } s && /^```$/ && n++ { s = 0 }' ARCHITECTURE.md > "$T/a"
  printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: jobdigest\nconsumes: I-07 %s >= feed-client %s via SEAM-002 — %s\n```\n' "$1" "$2" "$(LK "$3")" >> "$T/a"; cp "$T/a" ARCHITECTURE.md
  sed -e "s/^\(seam | SEAM-002 | the first job feed | \)[^|]*|/\1scheduled read of the partner's active jobs through I-07 $1 |/" \
      -e "s/^\(ROW-030 | .* | \)The installed feed-client is release [^ ]* or later\. Fails if an older release is installed\./\1The installed feed-client is release $2 or later. Fails if an older release is installed./" INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md; }

# the join's landing: the block pinning I-07 v1, SEAM-002 naming it, the pin row placed in S02
# the pin row (EC-11) where planner.sh knows a pin's origin (lane A's EC-11); before it, the scene has none, and its check is skipped
PR=''; ! grep -q 'plan pin' "$CHECKS/planner.sh" || PR=ROW-030
[ -z "$PR" ] || { awk '{ print } /^ROW-020 \|/ { print "ROW-030 | behavior | REQ-001 | (process) | n/a | The installed feed-client is release 1.2.0 or later. Fails if an older release is installed. | REQ-001 | owed: spec-only — ticket | origin: plan pin feed-client" }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md; }
pin v1 1.2.0 "$C1"; grep -q '^seam | SEAM-002 | .* through I-07 v1 |' INVENTORY.md || fail 'the scene is wrong: SEAM-002 does not name I-07 v1'
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed -e "s/^\(step S02 .*\) SEAM-002 /\1 SEAM-002 $PR /" -e "s/^\(needs .*\) SEAM-002 \(.*\)\$/\1 SEAM-002 $PR \2/" -e 's/  */ /g' > "$T/plan"
[ -z "$PR" ] || { grep -q '^step S02 .* ROW-030 ' "$T/plan" && grep -q '^needs .* ROW-030 ' "$T/plan"; } || fail 'the scene is wrong: the pin row is not placed in S02'
ld draft --review "$T/rv" --why 'seen: the old words ; right: the join: the job feed is the partner system'"'"'s I-07 v1 ; stays: the rest' --plan "$T/plan"; [ "$RC" = 0 ] || fail "the join was not drafted ($RC)"
ld 1 --words 'Yes, join'; [ "$RC" = 0 ] || fail "the join did not land ($RC)"
grep -q "^consumes: I-07 v1 >= feed-client 1.2.0 via SEAM-002 — " ARCHITECTURE.md || fail 'the join did not land the block'

# the architecture answer moves the pin to v2: the block, the decision, the amended seam row and pin row
pin v2 2.0.0 "$C2"
D5="- **D-005** the job feed is read through the partner system's I-07 v2, the pin moved from v1 with SEAM-002's row amended | why: the owner's answer to an architecture question | enforced: convention | applies-to: ingest"
printf '%s\n' "$D5" >> DECISIONS.md
grep -q '^seam | SEAM-002 | .* through I-07 v2 | .* | probe: unreachable-risk(credentials not-yet) |' INVENTORY.md && { [ -z "$PR" ] || grep -q '^ROW-030 | .* release 2\.0\.0 or later' INVENTORY.md; } || fail 'the scene is wrong: the rows were not amended'
ld draft --review "$T/rv" --why 'seen: the old words ; right: the architecture answer: the job feed moves to I-07 v2 ; stays: the rest'; [ "$RC" = 0 ] || fail "the pin's move was not drafted ($RC)"
H1=$(git rev-parse HEAD); ld 2 --words 'Yes, move to v2'; [ "$RC" = 0 ] || fail "the pin's move did not land ($RC)"
[ "$(git log --reverse --format=%H "$H1..HEAD" | while read -r c; do git diff-tree --no-commit-id --name-only -r "$c" | paste -sd ' ' -; done | paste -sd '|' -)" = 'ARCHITECTURE.md|INVENTORY.md|DECISIONS.md' ] ||
  fail "the landing's commits are not ARCHITECTURE.md, INVENTORY.md, DECISIONS.md in order: $(git log --stat --oneline "$H1..HEAD")"
grep -q "^consumes: I-07 v2 >= feed-client 2.0.0 via SEAM-002 — $(LK "$C2")\$" ARCHITECTURE.md && grep -qxF -- "$D5" DECISIONS.md || fail 'the landed files lack the move'
for r in SEAM-002 $PR; do grep -q "^$r " .vid/decide/landed || fail "$r is not reset by the landing: $(cat .vid/decide/landed)"; done

# the skill's rights (EC-10), where skills/ is beside checks/
K=$CHECKS/../skills/vid-ecosystem/SKILL.md; [ -d "$CHECKS/../skills" ] || { echo 'eco-arch-rights: ok (no skills/ beside checks/: the skill not read)'; exit 0; }
[ -f "$K" ] || fail 'there is no skills/vid-ecosystem/SKILL.md'
tr '\n' ' ' < "$K" | tr -s ' ' > "$T/k"
for s in 'every change to the block is an architecture change' 'changes/<release>.md' 'a DevAgent writes nothing to the hub' 'Question: architecture —' 'hub-pending' 'eco-due' 'eco-index' 'eco-provides' 'eco-seam'; do
  grep -qiF -- "$s" "$T/k" || fail "the skill does not say: $s"; done
echo 'eco-arch-rights: ok'
