#!/bin/sh
# Purpose: selftest fixture — an outside team's review of the spec (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, part 2a). Sourced after pages-toy.sh and
# tickets.sh (Env: CHECKS, T).
# sr_project <dir>: the pages' toy there, entered, in local develop: its PRD, a STAGES.md of two stages with a card, its BASELINE.md, ARCHITECTURE.md and
#   DECISIONS.md, and a file $T/look of what to look at; the fake gh. RV the review's repository, RF its folder in the fake
# S <spec-review.sh's arguments>: its exit in RC, its output in $T/out; sr_open [<until>]: the pages made and the round opened, or fail
# sr_line <login> <page:line> <words>: a comment on a line of the open pull request, its id in ID; sr_more <id> <login> <words>: one below it
# sr_whole <login> <words>, sr_said <login> <state> <words>: on the whole, a review's own text; sr_issue <login> <title> <words>: an issue, its number in
#   ID; sr_imore <n> <login> <words>: a comment on it
# sr_posts: how many answers GitHub holds; sr_calls: the writes to GitHub, `<repository> <what>` a line, but the issues made
RV=owner/jobs-spec-review; RF=$T/gh/repos/owner%jobs-spec-review
sr_project() { pg_toy "$1"; mkdir -p "$T/gh"; echo owner/code > "$T/gh/repo"; gh_fake
  cat > STAGES.md <<'MD'
# JobDigest — STAGES

```vid-stages
STAGE-1 | the digest and search | features: FEAT-01 FEAT-02
STAGE-2 | care and exit | features: FEAT-03
```

## Stage 1 — the digest and search

- **Outcome:** a job seeker reads one digest a day.
MD
  git add STAGES.md; git -c core.hooksPath=/dev/null commit -qm stages; echo 'Is the daily digest what you need?' > "$T/look"; }
S() { RC=0; sh "$CHECKS/spec-review.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sr_open() { S pages --look-at "$T/look"; [ "$RC" = 0 ] || fail 'the pages were not made'; S open --repo "$RV" --until "${1:-2099-01-31}" --words 'yes, send it'; [ "$RC" = 0 ] || fail 'the round was not opened'
  PRN=$(sed -n 's/^pr //p' ".vid/tw/reviews/$(ls .vid/tw/reviews | sort -n | tail -n 1)/round"); }
sr_id() { ID=$(($(cat "$RF/cid" 2>/dev/null || echo 900) + 1)); echo "$ID" > "$RF/cid"; }
sr_more() { sr_id; mkdir -p "$RF/prs/$PRN/threads/$1/comments" "$RF/prs/$PRN/threads/$1/cby"; printf '%s' "$3" > "$RF/prs/$PRN/threads/$1/comments/$ID"; echo "$2" > "$RF/prs/$PRN/threads/$1/cby/$ID"; }
sr_line() { _sn=$(($(cat "$RF/cid" 2>/dev/null || echo 900) + 1)); sr_more "$_sn" "$1" "$3"; printf '%s' "${2%:*}" > "$RF/prs/$PRN/threads/$_sn/path"; printf '%s' "${2##*:}" > "$RF/prs/$PRN/threads/$_sn/line"; }
sr_whole() { printf '%s' "$2" > "$T/sb"; FAKE_GH_LOGIN=$1 gh pr comment "$PRN" -R "$RV" --body-file "$T/sb" > /dev/null; }
sr_said() { sr_id; mkdir -p "$RF/prs/$PRN/rvs/$ID"; echo "$1" > "$RF/prs/$PRN/rvs/$ID/who"; echo "$2" > "$RF/prs/$PRN/rvs/$ID/state"; printf '%s' "$3" > "$RF/prs/$PRN/rvs/$ID/body"; }
sr_issue() { printf '%s' "$3" > "$T/sb"; ID=$(FAKE_GH_LOGIN=$1 gh issue create -R "$RV" --title "$2" --body-file "$T/sb" | sed 's#.*/##'); echo "$1" > "$RF/issues/$ID/author"; }
sr_imore() { printf '%s' "$3" > "$T/sb"; FAKE_GH_LOGIN=$2 gh issue comment "$1" -R "$RV" --body-file "$T/sb" > /dev/null; }
sr_posts() { grep -rl '^vid: answered — ' "$RF/prs" "$RF/issues" 2>/dev/null | grep -c /comments/ || :; }
sr_calls() { grep -v 'issue create$' "$T/gh/writes" 2>/dev/null || :; }
