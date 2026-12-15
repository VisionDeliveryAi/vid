#!/bin/sh
# Purpose: selftest case — the call-cost generator makes the project ViD's own publishing makes (CALL-COST-DESIGN §10.2; part 1). The
# same small GitHub manual project (fixtures/call-cost.sh, cc_size 1) is generated twice: each step published through the one
# ticket path, github.sh tw-hand publish, with its whole read and its save each time (CC_PATH=real), and through the generator's
# own way, the export, the sync and github.sh tw-publish, the records saved once (CC_PATH=direct). On each, one /vid next call
# (cc_call, uncounted) prints the same lines: the read, the lines (next.sh triggers --short) and the show (next-move.sh call), each
# with commit ids, hashes and times written alike; and the ticket writer's records hold the same tickets with the same writing.
# Env: CHECKS.
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
fail() { echo "call-cost-fidelity: $*" >&2; exit 1; }
# norm: commit ids and hashes, times and durations written alike
norm() { sed -E 's/[0-9a-f]{7,40}/<id>/g; s/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z/<time>/g; s/[0-9]+ min [0-9]+ s|[0-9]+ s\b/<took>/g' "$@"; }
way() ( T=$TOP/$1; HOME=$T/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; CC_PATH=$1; CC_NOCOUNT=1; export T HOME GIT_CONFIG_GLOBAL CC_PATH CC_NOCOUNT
  unset CLAUDE_CODE_SESSION_ID 2>/dev/null || :; . "$CHECKS/selftest/fixtures/call-cost.sh"; cc_size 1; cc_gen "$T/proj" || exit 1
  CC_TABLE=/dev/null cc_call c > /dev/null; mkdir -p "$TOP/out-$1"
  norm .vid/round/read > "$TOP/out-$1/read"; norm "$T/cc-call/lines.out" > "$TOP/out-$1/lines"; norm "$T/cc-call/show.out" > "$TOP/out-$1/show"
  awk '$1 == "published" { print $2, $3, $4 }' .vid/tw/log > "$TOP/out-$1/published"; awk '$1 == "sent" { print $2, $3 }' .vid/tw/log | sort > "$TOP/out-$1/sent"
  for f in .vid/tw/out/issue-*.md; do printf '%s ' "${f##*/}"; norm "$f" | git hash-object --stdin; done > "$TOP/out-$1/writings"
  for n in $(cut -d' ' -f1 "$T/cc-reg"); do printf '%s ' "$n"; norm "$FAKEGH/issues/$n/body" | git hash-object --stdin; done > "$TOP/out-$1/bodies" )
way real || fail 'the project could not be made through the ticket path'
way direct || fail 'the project could not be made by the generator'
for f in read lines show published sent writings bodies; do
  [ -s "$TOP/out-real/$f" ] || [ "$f" = show ] || fail "the ticket path's project gives no $f"
  cmp -s "$TOP/out-real/$f" "$TOP/out-direct/$f" || { diff "$TOP/out-real/$f" "$TOP/out-direct/$f" | head -n 20 >&2; fail "the $f differ between the two ways (real <, generated >)"; }; done
echo 'call-cost-fidelity: ok'
