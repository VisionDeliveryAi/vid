#!/bin/sh
# Purpose: selftest case — the versions are read from the spec's own text (INIT-PHASES R15): over a history file, a tidying and PRD.md, each entry's changes are the rows of the appends
# it names against the wording before them, new, changed or gone; the tidying shows no change; an append with answers alone is not owed. Of two appends under one heading the
# first, named by nobody, is shown as not described, in its place, and named by `owed` with its own reference, and the second stays the version's that names `#2`. The last
# wording is the one in force, or it is said. A version whose append has no requirement, and `steps: planned`, change nothing. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-versions: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; ov page; [ "$RC" = 0 ] && [ ! -s "$T/err" ] || fail 'the page'; ov_flat || fail 'the data'
v() { awk -v p="parts.0.versions.$1.changes." 'index($0, p) == 1 { l = substr($0, length(p) + 1); if (l ~ /\.(req|new|gone)=/ || l ~ /\.rule=/) { sub(/^[0-9]+\./, "", l); print l } }' "$T/flat" | tr '\n' ';'; }
[ "$(ov_get parts.0.first.date) $(ov_get parts.0.first.requirements) $(ov_get parts.0.version)" = '2026-03-01 4 4' ] || fail 'version 1, or the latest'
[ "$(v 0)" = 'req=REQ-002;before.rule=a person writes a note;after.rule=a person writes a note, and the older text stays;' ] || fail "version 2 changes: $(v 0)"
[ "$(v 1)" = 'req=REQ-003;before.rule=a person tags a note;after.rule=a person gives a note up to three tags;req=REQ-006;new=1;after.rule=a person deletes a note;' ] || fail "version 3 changes: $(v 1)"
[ "$(ov_get parts.0.versions.2.undescribed)" = '2026-03-12 (a fix) #1' ] && [ "$(v 2)" = 'req=REQ-001;before.rule=a person signs in;after.rule=a person signs in with a password of twelve signs or more;' ] || fail "the first fix is not shown as not described: $(v 2)"
[ "$(ov_get parts.0.versions.3.n)" = 4 ] && [ "$(v 3)" = 'req=REQ-006;before.rule=a person deletes a note;after.rule=a person deletes a note for good;' ] || fail "version 4 took another append: $(v 3)"
[ -z "$(ov_get parts.0.versions.4.date)" ] || fail 'a version more than there is'
[ "$(ov_get parts.0.versions.0.answers.0.q)" = 'do old notes stay after a change?' ] || fail 'the question of a tidied answer is not read from the history'
ov owed; [ "$(cat "$T/out")" = 'owed version — no version names the append: 2026-03-12 (a fix) #1' ] || fail 'owed'
# the first fix described too, and a version of the plan's steps: nothing owed, five entries, the steps change no requirement
cat >> OVERVIEW.md <<'M'

## version 5
date: 2026-03-20
name: The steps
says: Each stage has its steps.
yes: by the spec
appends: none
steps: planned
M
sed 's/^## version 5/## version 6/; s/^## version 4/## version 5/' OVERVIEW.md | awk '/^## version 5/ { print "## version 4\ndate: 2026-03-12\nname: Longer passwords\nsays: A password has twelve signs.\nyes: you\nappends: 2026-03-12 (a fix) #1\n" } { print }' > "$T/n"; cp "$T/n" OVERVIEW.md; ov check; [ "$RC" = 0 ] || fail 'the form'; ov owed; [ ! -s "$T/out" ] || fail 'something is owed still'
g commit -qam described; ov page; ov_flat || fail 'the data'; [ "$(v 2)" != '' ] && [ "$(ov_get parts.0.versions.2.name)" = 'Longer passwords' ] && [ "$(ov_get parts.0.versions.4.steps) $(ov_get parts.0.versions.4.changes)" = '1 []' ] && [ "$(ov_get parts.0.version)" = 6 ] || fail 'the described ones'
# the end of the sequence is the wording in force; a base edited behind the appends' back is said
sed 's/^REQ-004 \(.*\)a person shares/REQ-004 \1somebody shares/' PRD.md > "$T/n"; cp "$T/n" PRD.md; g commit -qam 'edited in the base'; ov page; [ "$RC" = 0 ] || fail 'the page stops'; grep -q '^ViD overview: the appends do not end in the wording in force: REQ-004$' "$T/err" || fail 'a base edited by hand is not said'
# a requirement for later that changes, one new for later, and a row with two spaces before AMENDED: each has its sign
ov_toy "$T/later"; cat >> PRD.md <<'M'

### 2026-04-02 (later ones)

```vid-prd
REQ-005 AMENDED | functional | T1 | a person shares to three groups | fail-if: a group member misses it | plain: You share with a group. | serves: sharing | phase: later | feature: FEAT-03
REQ-009 | functional | T1 | a person prints | fail-if: nothing is printed | plain: You print. | serves: notes | phase: later | feature: FEAT-02
REQ-004  AMENDED | functional | T0 | a person shares a note with one friend | fail-if: a stranger reads it | plain: You share a note. | serves: sharing | phase: pilot | feature: FEAT-03
```
M
g commit -qam later; ov page; [ ! -s "$T/err" ] || fail 'the end of the sequence'; ov_flat || fail 'the data'
v 4 | grep -q '^req=REQ-005;before.rule=a person shares to a group;after.rule=a person shares to three groups;req=REQ-009;new=1;after.rule=a person prints;req=REQ-004;before.rule=.*after.rule=a person shares a note with one friend;$' || fail "changes of later ones: $(v 4)"
# a history file from before the grammar line: its statement is the fifth field
ov_toy "$T/old"; awk '/^grammar:/ { next } /^REQ-/ { sub(/ \| T[01] \| /, "&P0 | ") } { print }' PRD-HISTORY-2026-03-10.md > "$T/n"; cp "$T/n" PRD-HISTORY-2026-03-10.md; grep -q '| P0 | a person signs in' PRD-HISTORY-2026-03-10.md || fail 'nothing planted'; g commit -qam old; ov page; [ ! -s "$T/err" ] || fail 'an old history file: the sequence'; ov_flat || fail 'the data'
[ "$(v 0)" = 'req=REQ-002;before.rule=a person writes a note;after.rule=a person writes a note, and the older text stays;' ] || fail "an old history file is read by the wrong field: $(v 0)"
# one without the line and with the rows of today
ov_toy "$T/old2"; sed '/^grammar:/d' PRD-HISTORY-2026-03-10.md > "$T/n"; cp "$T/n" PRD-HISTORY-2026-03-10.md; g commit -qam old; ov page; ov_flat || fail 'the data'; [ ! -s "$T/err" ] && v 0 | grep -q '^req=REQ-002;before.rule=a person writes a note;after.rule=a person writes a note, and' || fail "a history file without the grammar line: $(v 0)"
exit 0
