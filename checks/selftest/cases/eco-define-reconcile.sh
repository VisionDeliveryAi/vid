#!/bin/sh
# Purpose: selftest case — EC-9.1 (ECOSYSTEM): `define`'s reconcile and review, as the vid-ecosystem skill states them (define is
# the session's judgement: what is scriptable of it is `landscape`, eco-join's and eco-define-nohub's). The skill's define reads
# full local ViD projects' law files alone (PRD.md, ARCHITECTURE.md, DECISIONS.md, INVENTORY.md's seam rows, STAGES.md's cards),
# never code, and lists a missing file and asks about it; its reconcile names each mismatch kind: a need no one provides, an offer
# no one uses, two sides naming, versioning or directing one interface differently, one decision written differently in two
# systems; it drafts at one level, the system landscape (`ecosystem.sh landscape`, never committed); one fresh agent reviews the
# draft against the specs as vid-row-review does, each mismatch a question with a recommendation on one page; on the owner's yes
# the shared files go up as proposals, each through impact and accept, and define writes no systems/<name>/ folder and nothing
# into any system. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the files skills/vid-ecosystem/SKILL.md — the skill text it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'eco-define-reconcile: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "eco-define-reconcile: $*" >&2; exit 1; }
K=$S/vid-ecosystem/SKILL.md; [ -f "$K" ] || fail 'there is no skills/vid-ecosystem/SKILL.md'
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# define's section alone, flattened
awk '/^## / { on = ($0 ~ /define/) } on' "$K" | tr '\n' ' ' | tr -s ' ' > "$T/d"; [ -s "$T/d" ] || fail 'the skill has no section for define'
for s in 'a need no one provides' 'an offer no one uses' 'naming' 'versioning' 'directing' 'one decision written differently' \
  'PRD.md' 'ARCHITECTURE.md' 'DECISIONS.md' 'INVENTORY.md' 'STAGES.md' 'never code' 'missing' 'one level' 'landscape' \
  'fresh agent' 'vid-row-review' 'recommendation' 'impact' 'accept' 'systems/<name>/'; do
  grep -qiF -- "$s" "$T/d" || fail "define's section does not say: $s"; done
echo 'eco-define-reconcile: ok'
