#!/bin/sh
# Purpose: selftest case — an incorporation's work kept as it goes, in the ticket modes. On the writer's toy, two records
# committed: `incorporate.sh work` prints nothing while none is kept. Keep at each point (map, rows, review), each time with a
# non-spec file changed too, then a fresh tree (the spec files as HEAD holds them): `work` names both cites, the base (HEAD at the
# first keep) and the point reached, and lists the kept files; the kept spec copies are spec files alone, each differing from
# HEAD; `work back` gives back the tree the session left, byte for byte. At the review point, after `github.sh state-save`, a
# `state-restore` into a fresh folder brings the kept work back whole and `work back` gives the tree back there. Refused, the
# tree left as it was: `work back` while a spec file differs from both HEAD and its kept copy, one not kept differs from HEAD,
# or one is a symlink.
# A refused `work back` puts nothing back, even files listed before the one refused. A HEAD moved by a spec file's
# commit refuses `work keep` (writing nothing) and `work back`. `work drop` removes it. Each keep is whole: a spec file HEAD lacks is kept and recreated, one the
# tree removed is listed as removed and removed again, and a later keep carries no file it was not given. The skill says the calls.
# Env: CHECKS.
# selftest-reads: the files skills/vid-incorporate/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "incorporate-work-kept: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; H=$CHECKS/incorporate.sh; W=.vid/decide/incorporate
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
mkdir -p records; printf '# Feed store\n\nOne shared table.\n' > records/a.md; printf '# Feed writer\n\nOne writer.\n' > records/b.md
g add -A && g commit -qm 'two records'
C1=$(sh "$H" cite records/a.md 2> "$T/out") && C2=$(sh "$H" cite records/b.md 2> "$T/out") || fail 'the cites were refused'
B=$(git rev-parse HEAD); B12=$(printf %.12s "$B")
SPEC='CLAUDE.md PRD.md BASELINE.md ARCHITECTURE.md DECISIONS.md INVENTORY.md GRADING-CHECKLIST.md STAGES.md PLAN.md'
[ -z "$(sh "$H" work 2> "$T/out")" ] || fail '`work` printed something while nothing is kept'
# snap <dir>: the spec files as the tree holds them; fresh: the tree as HEAD holds it (a new session's)
snap() { rm -rf "$1"; mkdir "$1"; for f in $SPEC; do [ ! -f "$f" ] || cp "$f" "$1/$f"; done; }
fresh() { git checkout -q -- .; git clean -qfd -e .vid -e records > /dev/null; }
same() { snap "$T/now"; diff -r "$1" "$T/now" > "$T/out" 2>&1 || fail "$2"; }
# shown <point>: `work` names both cites, the base and the point; the kept copies are spec files alone, each differing from HEAD
shown() { sh "$H" work > "$T/w" 2> "$T/out" || fail "\`work\` failed at $1"; cp "$T/w" "$T/out"
  head -n 1 "$T/w" | grep -qE "^work $C1,$C2 base=$B12 reached=$1 at=[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z\$" || fail "\`work\` does not name the cites, the base and $1"
  [ -d "$W/spec" ] || fail "no spec copies kept at $1"
  for k in $(ls -A "$W/spec"); do case " $SPEC " in *" $k "*) ;; *) fail "the kept work holds $k, not a spec file" ;; esac
    ! git cat-file -e "HEAD:$k" 2>/dev/null || ! git show "HEAD:$k" | cmp -s - "$W/spec/$k" || fail "the kept copy of $k is HEAD's"
    grep -qxF "spec $k" "$T/w" || fail "\`work\` does not list the kept $k"; done; }
# point 1, the map: the spec text, a map; a file that is not a spec file changes too
printf -- '- **D-004** every run writes one shared table | why: %s | enforced: convention\n' "$C1" >> DECISIONS.md
printf '\nThe feed store keeps one shared table.\n' >> ARCHITECTURE.md; printf 'scratch\n' > notes.txt
printf 'DECISIONS.md | D-004 | today: none | change: one table | record: "One shared table."\n' > "$T/map"
sh "$H" work keep --record "$C1" --record "$C2" --words 'take all of it' --reached map --map "$T/map" > "$T/out" 2>&1 || fail 'keep at the map was refused'
snap "$T/s1"; fresh; shown map; grep -qxF "map $W/map" "$T/w" && cmp -s "$T/map" "$W/map" || fail 'the map is not kept, or not listed'
grep -qxF 'take all of it' "$W/words" || fail "the owner's words are not kept"
sh "$H" work back > "$T/out" 2>&1 || fail '`work back` at the map was refused'; same "$T/s1" '`work back` did not give back the tree left at the map'
# point 2, the rows ratified: INVENTORY.md too
printf '\nROW-099 is added for the shared table.\n' >> INVENTORY.md
sh "$H" work keep --record "$C1" --record "$C2" --words 'take all of it' --reached rows --map "$T/map" > "$T/out" 2>&1 || fail 'keep at the rows was refused'
snap "$T/s2"; fresh; shown rows; grep -qxF 'spec INVENTORY.md' "$T/w" || fail 'INVENTORY.md is not kept at the rows'
sh "$H" work back > "$T/out" 2>&1 || fail '`work back` at the rows was refused'; same "$T/s2" '`work back` did not give back the tree left at the rows'
# point 3, the review: the review and the plan block too; then saved, and restored into a fresh folder
printf 'none\n' > "$T/rv"; printf 'S02 | ROW-099\n' > "$T/plan"
sh "$H" work keep --record "$C1" --record "$C2" --words 'take all of it' --reached review --map "$T/map" --review "$T/rv" --plan "$T/plan" > "$T/out" 2>&1 || fail 'keep at the review was refused'
snap "$T/s3"; cp -R "$W" "$T/kept"; fresh; shown review
for x in review plan; do grep -qxF "$x $W/$x" "$T/w" || fail "\`work\` does not list the kept $x"; done
cmp -s "$T/rv" "$W/review" && cmp -s "$T/plan" "$W/plan" || fail 'the review or the plan block is not kept as given'
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'
mkdir "$T/new"; mv "$T/toy" "$T/toy.off"; cd "$T/new"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'state-restore failed'
diff -r "$T/kept" "$W" > "$T/out" 2>&1 || fail 'the restore did not bring the kept work back whole'
shown review; sh "$H" work back > "$T/out" 2>&1 || fail '`work back` after the restore was refused'; same "$T/s3" '`work back` did not give back the tree after the restore'
# refused before anything is put back: the earlier kept files at HEAD's, a later one in a third state
git checkout -q -- .; printf '\nA third state.\n' >> INVENTORY.md; snap "$T/x0"
if sh "$H" work back > "$T/out" 2>&1; then fail '`work back` passed INVENTORY.md in a third state'; fi
same "$T/x0" 'a refused `work back` put some files back'
cp "$W/spec/INVENTORY.md" INVENTORY.md; sh "$H" work back > "$T/out" 2>&1 || fail '`work back` was refused after the put-back'
# refused, the tree left as it was: a spec file in neither HEAD nor its kept copy; one not kept that differs from HEAD
printf '\nA third state.\n' >> DECISIONS.md; snap "$T/x1"
if sh "$H" work back > "$T/out" 2>&1; then fail '`work back` overwrote a change in neither HEAD nor the kept copy'; fi
grep -qF DECISIONS.md "$T/out" || fail 'the refusal does not name DECISIONS.md'; same "$T/x1" 'a refused `work back` changed the tree'
cp "$W/spec/DECISIONS.md" DECISIONS.md; printf '\nREQ-077 | functional | T1 | a stray line\n' >> PRD.md; snap "$T/x2"
if sh "$H" work back > "$T/out" 2>&1; then fail '`work back` passed a change of PRD.md, which the work does not keep'; fi
grep -qF PRD.md "$T/out" || fail 'the refusal does not name PRD.md'; same "$T/x2" 'a refused `work back` changed the tree'
git checkout -q -- PRD.md
# a spec file made a symlink to a file holding HEAD's bytes is neither: refused, nothing written through it
git show HEAD:PRD.md > notes.txt; rm PRD.md; ln -s notes.txt PRD.md; cp notes.txt "$T/nt"
if sh "$H" work back > "$T/out" 2>&1; then fail '`work back` passed a spec file that is a symlink'; fi
cmp -s notes.txt "$T/nt" || fail 'a refused `work back` wrote through the symlink'; rm PRD.md notes.txt; git checkout -q -- PRD.md
# a moved HEAD: keep refused, writing nothing; back refused
printf '\nA line committed since.\n' >> PRD.md; g commit -q -m 'moved on' -- PRD.md; cp -R "$W" "$T/k2"
if sh "$H" work keep --record "$C1" --words 'take all of it' --reached review > "$T/out" 2>&1; then fail '`work keep` ran on another HEAD'; fi
diff -r "$T/k2" "$W" > "$T/out" 2>&1 || fail 'a refused keep changed the kept work'
if sh "$H" work back > "$T/out" 2>&1; then fail '`work back` ran on another HEAD'; fi
sh "$H" work drop > "$T/out" 2>&1 || fail '`work drop` failed'; [ ! -e "$W" ] && [ -z "$(sh "$H" work 2> "$T/out")" ] || fail '`work drop` did not remove the work'
# kept whole each time: a spec file HEAD lacks is kept and recreated, one the tree removed is named and removed again; a later
# keep without the map, with a file back at HEAD's, keeps neither
NF=''; for f in $SPEC; do git cat-file -e "HEAD:$f" 2>/dev/null || { NF=$f; break; }; done; [ -n "$NF" ] || fail 'the toy holds every spec file'
printf '# A new spec file\n' > "$NF"; rm BASELINE.md; printf '\nD-005 pending\n' >> DECISIONS.md; cp "$NF" "$T/nf"
sh "$H" work keep --record "$C1" --words 'take all of it' --reached rows --map "$T/map" > "$T/out" 2>&1 || fail 'keep with a new and a removed spec file was refused'
sh "$H" work > "$T/w" 2> "$T/out"; grep -qxF "spec $NF" "$T/w" && grep -qxF 'removed BASELINE.md' "$T/w" || fail "\`work\` does not list $NF kept and BASELINE.md removed"
head -n 1 "$T/w" | grep -q "^work $C1 base=" || fail 'a later keep did not replace the cites'
rm "$NF"; git checkout -q -- BASELINE.md DECISIONS.md; sh "$H" work back > "$T/out" 2>&1 || fail '`work back` with a removed file was refused'
cmp -s "$NF" "$T/nf" && [ ! -e BASELINE.md ] || fail "\`work back\` did not recreate $NF or remove BASELINE.md"
git checkout -q -- DECISIONS.md
sh "$H" work keep --record "$C1" --words 'take all of it' --reached map > "$T/out" 2>&1 || fail 'the later keep was refused'
[ ! -e "$W/map" ] && [ ! -e "$W/spec/DECISIONS.md" ] || fail 'a later keep carried over a file it was not given, or a file back at HEAD'"'"'s'
sh "$H" work drop > /dev/null; rm -f "$NF"; git checkout -q -- BASELINE.md
# the skill: in the ticket modes, `work` first, `work keep` at each point and the save after it, `work drop` once drafted
if [ -d "$CHECKS/../skills/vid-incorporate" ]; then SK=$CHECKS/../skills/vid-incorporate/SKILL.md
  for p in 'sh checks/incorporate.sh work`' 'work back' 'work drop' '--reached map' '--reached rows' '--reached review' 'sh checks/github.sh state-save'; do
    grep -qF -- "$p" "$SK" || fail "the skill does not say $p"; done
  ! grep -qE 'HEAD is no longer the base|when HEAD has moved since' "$SK" || fail 'the skill still says a moved HEAD alone refuses the kept work'; fi
exit 0
