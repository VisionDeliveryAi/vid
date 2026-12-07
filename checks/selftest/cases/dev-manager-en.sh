#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH DR-4, DR-8.1 and DR-8.4, a text case: devagent/agents/dev-manager.md takes its engineer's
# `EN: decision` as an answer (quoted word for word in a new job note, a Decisions line `— decided by <login>`, the reply `DM: taken "…"`),
# moves nothing on another login's, records a decision given in its conversation as `DM: decision from <login>, given in the conversation`
# before acting, posts a `Question: architecture —` question with its default before building, and replies `DM: taken "<the RM: line>"`
# when it applies an architecture answer; devagent/README.md says the engineers' access (EW-5) and what the notes hold (EW-7). Skips where
# devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md — the document it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
D=$CHECKS/../devagent/agents/dev-manager.md; R=$CHECKS/../devagent/README.md
fail() { echo "dev-manager-en: $*" >&2; exit 1; }
[ -f "$D" ] && [ -f "$R" ] || fail 'dev-manager.md or README.md is missing'
para() { awk -v k="$2" 'BEGIN { RS = "" } index($0, k) { print; exit }' "$1"; }
P=$(para "$D" 'EN: decision <key>'); [ -n "$P" ] || fail 'dev-manager.md has no paragraph on `EN: decision <key>`'
for w in 'engineer:' 'word for word' 'new job note' '— decided by <login>' 'DM: taken "' 'by: <login>'; do printf '%s\n' "$P" | grep -qF -- "$w" || fail "the engineer's decision paragraph lacks: $w"; done
printf '%s\n' "$P" | grep -qF 'DM: not taken' && printf '%s\n' "$P" | grep -qiE 'another login|anyone else' || fail 'the paragraph does not say another login'"'"'s decision is answered and moves nothing'
P=$(para "$D" 'given in the conversation'); printf '%s\n' "$P" | grep -qF 'DM: decision from <login>, given in the conversation' && printf '%s\n' "$P" | grep -qiF 'before you act' || fail 'dev-manager.md does not record a decision given in its conversation before acting'
P=$(para "$D" 'Question: architecture —'); [ -n "$P" ] || fail 'dev-manager.md has no `Question: architecture —` paragraph'
for w in 'ARCHITECTURE.md' 'before building' 'default' 'RM:' 'DM: taken "<the RM: line' 'scope: project'; do printf '%s\n' "$P" | grep -qiF -- "$w" || fail "the architecture paragraph lacks: $w"; done
grep -qF 'decided by <login>' "$D" && para "$D" '**The Decisions section**' | grep -qF 'decided by' || fail 'the Decisions section does not take the engineer'"'"'s decisions'
A=$(para "$R" '**Access**'); for w in 'triage role' 'vid-results/*' 'spec repository' 'state repository' 'EN: decision' 'watch issues' 'machine account' 'production data' 'host:'; do
  printf '%s\n' "$A" | grep -qF -- "$w" || fail "README.md's access paragraph lacks: $w"; done
N=$(para "$R" '**Its notes**'); for w in 'dm-note.txt' 'tickets/' 'known-limits.txt' 'dm-report.txt' 'production/' '1 MB' 'vid: notes not saved' 'vid: notes saved'; do
  printf '%s\n' "$N" | grep -qF -- "$w" || fail "README.md's notes paragraph lacks: $w"; done
exit 0
