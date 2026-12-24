#!/bin/sh
# Purpose: selftest case — what who writes a request is told (docs/specs/THREE-LAYERS-2-SPEC.md, R5): the section "Asked by the delivery" of vid-connect/SPEC-FOLDER.md, the one text both a
# helper and a command get, whole enough to be read alone. No question to anybody, no start, no end, nothing handed in, nothing written outside the folder and nothing committed; its reviewer is handed no
# steps; a disputed criterion is never `nothing`; the draft with no plan block; its last act the answer's file, in the three forms ask.sh takes, and an end without it a failure.
# It names nothing of the plan. The file's start sends such a folder to it, and the review brief still asks of a row's step only when it is handed the steps. Env: CHECKS.
# selftest-reads: the files skills/vid-connect/SPEC-FOLDER.md, skills/vid-create-prd/passes/whole-set-review.md — the texts it reads by name
set -eu
fail() { echo "ask-writer-text: $*" >&2; exit 1; }
F=$CHECKS/../skills/vid-connect/SPEC-FOLDER.md; [ -f "$F" ] || { echo 'ask-writer-text: needs the skills beside checks/'; exit 77; }
S=$(awk '/^## / { s = ($0 ~ /^## Asked by the delivery/) } s' "$F" | tr '\n' ' ' | tr -s ' '); [ -n "$S" ] || fail 'no section, Asked by the delivery'
for w in 'Every command begins in this folder' 'you write no file outside it' 'Nothing is committed here' 'its GitHub manual branch, up to the draft' 'no start and no end, no question to anybody, nothing handed in' 'by a fresh agent of your own, in the foreground. Hand it no steps' 'the one `A-` row' 'and never `nothing`' 'no `--plan`, no `--for`, no `--replaces`' 'Your last act, in one write: the file `.vid/asked/answer`' '`draft <d>`' '`question <the question' '`nothing <the id>: <its words>`' 'With no such file the request counts as failed'; do
  printf '%s' "$S" | grep -qF -- "$w" || fail "it does not say: $w"; done
! printf '%s' "$S" | grep -qiE 'ticket|PLACING|plan block|/vid:vid-|\.vid/tw/|spec-writer|helper' || fail 'it names the plan, or what is the delivery'"'"'s'
awk '/^## 1\. / { exit } { print }' "$F" | grep -q '`asked:`.*Asked by the delivery' || fail 'the start of the text does not send such a folder there'
W=$CHECKS/../skills/vid-create-prd/passes/whole-set-review.md; tr '\n' ' ' < "$W" | tr -s ' ' | grep -qiF 'you are handed the steps' || fail 'the review brief asks of the steps always'
echo 'ask-writer-text: ok'
