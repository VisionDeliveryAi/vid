#!/bin/sh
# Purpose: selftest case — a drop the owner answered stays answered (BL-B1 R8, B1-DROP). On the planner's toy in GitHub manual,
# ticket #2 (S02) quotes ROW-001, ROW-005 and ROW-012; the team's body names ROW-001 and ROW-012 alone. `next.sh changes` prints
# `dropped 2 ROW-005 S02 <evidence>`, the evidence 12 hex of `dropped<TAB>2<TAB>ROW-005`, what the drop is about and nothing of
# the body's other words. Once the owner's answer is recorded with that evidence, the drop is not printed: after the team rewords
# the body, after a sub-issue is added under it, and after the team adds ROW-005 back and drops it again. An answer recorded before
# this release, with the whole body's hash as its evidence, still covers its drop while the body is unchanged, and the next
# rewording brings the drop back once, with the new evidence. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "next-dropped-reworded: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
TB=$(printf '\t')
HOME=$T/home; export HOME; mkdir -p "$HOME"
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; g add -A; g commit -qm 'the spec'
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mkdir -p .vid/round .vid/tw/out .vid/tw/body .vid/next; git rev-parse HEAD > .vid/tw/applied
printf 'published 2 kind=step step=S02 rows=ROW-001,ROW-005,ROW-012 plan=p1 base=b1 export=e1 parts=1 at=2026-11-18T09:00:00Z form=f1 words="go"\n' > .vid/tw/log
printf '# Step ticket S02\n\n## Rows\n\n> %s\n> %s\n> %s\n' "$(grep '^ROW-001 ' INVENTORY.md)" "$(grep '^ROW-005 ' INVENTORY.md)" "$(grep '^ROW-012 ' INVENTORY.md)" > .vid/tw/out/issue-2.md
printf 'ROW-001\nROW-005\nROW-012\n' > .vid/tw/body/issue-2
# read_ <a line of the team's own> [<sub-issue line>]: the call's read, #2 open, its body naming ROW-001 and ROW-012 and that line
read_() { { printf 'ticket\t2\tOPEN\t-\t2026-11-18T09:00:00Z\n'; printf '%s\n' '## Tests' '- ROW-001, the first' '- ROW-012, ours' "$1" | sed 's/^/body	2	/'
    [ -z "${2:-}" ] || printf '%s\n' "$2"; } > .vid/round/read; }
bodyhash() { awk -F'\t' '$1 == "body" && $2 == 2 { print substr($0, 8) }' .vid/round/read | git hash-object --stdin; }
chg() { sh "$CHECKS/next.sh" changes > "$T/out" 2>&1 || fail "next.sh changes failed ($1)"; }
EV=$(printf 'dropped\t2\tROW-005' | git hash-object --stdin | cut -c1-12)
read_ 'The team keeps its own notes here.'
chg 'the drop'
grep -qx "dropped${TB}2${TB}ROW-005${TB}S02${TB}$EV" "$T/out" || fail "the drop of ROW-005 is not printed with the evidence of what it is about ($EV), the body's other words left out"
# the owner's answer, recorded with the evidence the change was listed with (as team-change.sh records it)
printf '2\tdropped\tROW-005\t%s\tno\t2026-11-18T10:00:00Z\tROW-005 stays\n' "$EV" > .vid/next/team-answers
chg 'the answered drop'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'the answered drop is printed again'
read_ 'The team reworded its notes: the feed is read at six.'
chg 'a rewording'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'the answered drop came back once the team reworded the body'
read_ 'The team reworded its notes: the feed is read at six.' "sub${TB}2${TB}2${TB}9${TB}OPEN${TB}-${TB}Split out: the feed"
chg 'a sub-issue'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'the answered drop came back once a sub-issue was added'
read_ '- ROW-005, back for now'
chg 'added back'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'ROW-005 added back is still printed as dropped'
read_ 'The team dropped it again.'
chg 'dropped again'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'the same drop from the same ticket, made again, is printed though the owner answered it'
# an answer recorded before this release: the whole body's hash its evidence, covering the drop while that body stands
read_ 'The team keeps its own notes here.'; HB=$(bodyhash)
printf '2\tdropped\tROW-005\t%s\tno\t2026-11-18T10:00:00Z\tROW-005 stays\n' "$HB" > .vid/next/team-answers
chg 'an older answer'; ! grep -q "^dropped${TB}2${TB}ROW-005${TB}" "$T/out" || fail 'an answer with the whole body as its evidence does not cover its drop while the body is unchanged'
read_ 'The team reworded its notes once more.'
chg 'an older answer, reworded'; grep -qx "dropped${TB}2${TB}ROW-005${TB}S02${TB}$EV" "$T/out" || fail 'the drop an older answer covered does not come back, with its new evidence, once the body is reworded'
exit 0
