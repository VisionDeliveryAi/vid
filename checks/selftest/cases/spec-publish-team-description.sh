#!/bin/sh
# Purpose: selftest case — the spec publish's pull request says what the team's rules ask of every one (SP-F70): its first line naming
# the ticket, and the export's decisions under the team's own heading. On the form fixture's toy (fixtures/form.sh), `layout: one`,
# GitHub manual, the record installed by its own command: a `first-line` rule `ticket: #{issue}` with the team's line `ticket: #N`, a
# section rule Decisions and a form pr holding {vid-decisions} under that heading, between How it was tested and Risk. The install
# refuses a second first-line rule, one with no team's line, and {vid-decisions} in any other form or among other words.
# A publish into another folder counts for nothing in this one's. Published, the body begins
# `ticket: #<its publish ticket>`, its Decisions section holds each decision of the export, `- <choice> | why: <why>`, and the trailer
# ends it; the next export, which adds one decision, names that one alone; the one after, which adds none, says `Decisions: none`,
# its ticket made by a later call that puts the first line on too. A form with no Decisions heading is refused before anything is
# written, the line naming {vid-decisions}. A record that asks for neither leaves the description as before, and so does GitHub auto,
# whatever the record holds: the team's rules are GitHub manual's. Env: CHECKS.
# selftest-limit: 1200 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "spec-publish-team-description: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t'); GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'Every pull request begins with the line ticket: #N, has a Decisions section (Decisions: none, or its lines) and ends Refs: #N.\n' >> .vid/tw/rules-src/CONTRIBUTING.md; PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)
{ grep -v '^layout:' .vid/tw/settings; printf 'layout: one\nspec-path: upstream/vid\n'; } > "$T/s"; cat "$T/s" > .vid/tw/settings
printf '# Decisions\n\n- **D-001** digests go out at six | why: readers open them | enforced: convention\n- **D-002** one store for every search | why: one copy to keep | enforced: test:ROW-001\n' > DECISIONS.md
mkdir -p forms; printf '# {vid-title}\n\n## Summary\n\n{vid-body}\n\n## How it was tested\n\nDocuments only.\n\n## Decisions\n\n{vid-decisions}\n\n## Risk\n\nNone.\n' > forms/pr.md
grep -v 'Decisions\|{vid-decisions}' forms/pr.md > forms/pr-old.md; printf '{vid-title}\n\n{vid-body}\n{vid-decisions}\n' > forms/commit.md
g add -A; g commit -qm 'the forms and two decisions'
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\nf="%s/fail-$1-$2"; if [ -f "$f" ]; then rm -f "$f"; echo "a 502" >&2; exit 1; fi\nexec "%s/bin/gh-fake" "$@"\n' "$T" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"
S="source${TB}CONTRIBUTING.md${TB}$PR_SRC"; FL="rule${TB}pr${TB}first-line${TB}ticket: #{issue}${TB}CONTRIBUTING.md"
SD="rule${TB}pr${TB}section${TB}Decisions${TB}CONTRIBUTING.md"; TR="rule${TB}pr${TB}trailer${TB}Refs: #{issue}${TB}CONTRIBUTING.md${TB}Refs: #N"
R="$S
$FL${TB}ticket: #N
$SD
$TR
form${TB}pr${TB}forms/pr.md"
bad() { if pr_set "$1"; then fail "the install took $2"; fi; cp "$T/prs" "$T/out"; grep -q "$3" "$T/prs" || fail "the refusal of $2 does not say why"; }
bad "$R
$FL${TB}ticket: #N" 'a second first-line rule' 'a second first-line rule'
bad "$S
$FL" "a first-line rule with no team's line" 'the first-line rule ticket: #{issue} has no sixth field'
bad "$S
${FL}${TB}ticket: N" 'a line that is in no source' "the first-line rule .* is on no line of"
bad "$R
form${TB}commit${TB}forms/commit.md" '{vid-decisions} in form commit' 'holds {vid-decisions}, a placeholder it does not know'
printf '{vid-title}\n\n{vid-body} {vid-decisions}\n' > forms/mixed.md; g add forms; g commit -qm 'a form to refuse'
bad "$S
form${TB}pr${TB}forms/mixed.md" '{vid-decisions} among other words' 'it stands on a line of its own'
pr_set "$R" || { cp "$T/prs" "$T/out"; fail 'the record was refused'; }
export_new() { git rev-parse HEAD > .vid/tw/applied; sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; E12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log); }
sp() { RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1); PB=$FAKEGH/prs/$P/body; }
# body_ <what> <the Decisions section's lines>: the whole body
body_() { [ "$RC" = 0 ] && [ -n "$I" ] || fail "$1: the publish exited $RC"
  { printf 'ticket: #%s\n\n## Summary\n\nvid: this pull request brings the spec ViD exported, export %s, into the folder upstream/vid, and changes nothing outside it.\n\nMerge it before working on a ticket that quotes this export. ViD merges nothing.\n\n## How it was tested\n\nDocuments only.\n\n## Decisions\n\n%s\n\n## Risk\n\nNone.\n\nRefs: #%s\n' "$I" "$E12" "$2" "$I"; } > "$T/eb"
  cmp -s "$T/eb" "$PB" || { diff "$T/eb" "$PB" > "$T/out" || :; fail "$1: the pull request's description is not what the team's rules ask"; }; }
export_new; E1=$E12; sp; body_ 'the first publish' '- D-001 digests go out at six | why: readers open them
- D-002 one store for every search | why: one copy to keep'
printf -- '- **D-003** a digest is never sent twice | why: readers complain | enforced: test:ROW-003\n' >> DECISIONS.md; g commit -qam 'a third decision'; export_new; sp; body_ 'one decision more' '- D-003 a digest is never sent twice | why: readers complain'
# no decision more, its ticket owed, then made by the next call
printf 'spec-published pr=- export=%s path=elsewhere stamp=- at=2026-11-03T09:00:00Z by=hand\n' "$E1" >> .vid/tw/log   # the first export, into another folder
echo 'A new line of the spec.' >> PRD.md; g commit -qam 'a line'; export_new; touch "$T/fail-issue-create"; sp; [ "$RC" != 0 ] && [ -z "$I" ] || fail 'the scene is wrong: the ticket did not fail'
sp; body_ 'no decision more, the ticket made later' 'Decisions: none'
# a form with no Decisions heading: refused, nothing written
pr_put "$(printf '%s\n' "$R" | sed 's#forms/pr.md#forms/pr-old.md#')"; echo 'One more.' >> PRD.md; g commit -qam 'one more'; export_new; gh_wclear; sp
[ "$RC" = 1 ] && [ ! -s "$FAKEGH/writes" ] || fail "a description with no Decisions section went out ($RC)"
grep -qF "the team's rule (section Decisions, from CONTRIBUTING.md) is not met by pr" "$T/out" && grep -qF '{vid-decisions} under that heading' "$T/out" || fail 'the refusal does not name the rule and {vid-decisions}'
# as before where the record asks for neither
asbefore() { [ "$RC" = 0 ] && ! grep -q '^ticket: \|Decisions' "$PB" || { cp "$PB" "$T/out" 2>/dev/null; fail "$1: the description is not as before ($RC)"; }; }
pr_put "$S
$TR
form${TB}pr${TB}forms/pr-old.md"; sp; asbefore 'a record asking for neither'; [ "$(sed -n 2p "$PB")" = '## Summary' ] || fail 'the form is not as before'
# GitHub auto: the record is not read
pr_put "$R"; grep -v 'key=github-mode' .vid/plan/setup > "$T/su" || :; printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-03T09:00:00Z\n' >> "$T/su"; cat "$T/su" > .vid/plan/setup
echo 'And one in auto.' >> PRD.md; g commit -qam 'one in auto'; sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed in GitHub auto'; sp; asbefore 'GitHub auto'; [ "$(sed -n 1p "$PB" | cut -c1-5)" = 'vid: ' ] || fail "GitHub auto: the description is not ViD's own"
exit 0
