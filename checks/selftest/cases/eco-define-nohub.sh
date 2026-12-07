#!/bin/sh
# Purpose: selftest case — EC-9.1 (ECOSYSTEM): `define` needs the hub made first, and with none it stops and makes nothing; ViD
# creates no repository. By script: in an ecosystem folder with no hub named (no .vid/ecosystem, no block), and in one naming a hub
# with no clone of it, `ecosystem.sh landscape` (define's draft of the landscape) is refused, saying there is no hub, makes no file
# and no folder, and calls no gh at all (a stand-in gh logs every call). Where skills/ is beside checks/, the vid-ecosystem skill's
# define says that with no hub it stops and says so, makes nothing, and that ViD creates no repository; no skill line runs
# `gh repo create`. Env: CHECKS.
# selftest-reads: the files skills/vid-ecosystem/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "eco-define-nohub: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\necho "$*" >> "%s"\nexec "%s" "$@"\n' "$T/calls" "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
mkdir -p "$T/folder"; cd "$T/folder"
E=$CHECKS/ecosystem.sh
# made <what>: the folder holds nothing it did not hold, and no gh call was made
made() { [ "$(find . | sort | cksum)" = "$1" ] || fail "$2: a file or a folder was made: $(find . | sort)"
  [ ! -s "$T/calls" ] || fail "$2: gh was called: $(cat "$T/calls")"; }
F0=$(find . | sort | cksum); RC=0; sh "$E" landscape > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -qi 'no hub' "$T/out" || fail "with no hub named, landscape was not refused saying so ($RC)"
made "$F0" 'no hub named'
mkdir -p .vid; printf 'hub: acme-eco/hub\n' > .vid/ecosystem; F1=$(find . | sort | cksum)
RC=0; sh "$E" landscape > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -qi 'no hub' "$T/out" || fail "with a hub named and no clone of it, landscape was not refused saying so ($RC)"
made "$F1" 'a hub named, no clone'
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'eco-define-nohub: ok (no skills/ beside checks/: the skill not read)'; exit 0; }
K=$S/vid-ecosystem/SKILL.md; [ -f "$K" ] || fail 'there is no skills/vid-ecosystem/SKILL.md'
awk '/^## / { on = ($0 ~ /define/) } on' "$K" | tr '\n' ' ' | tr -s ' ' > "$T/d"
for s in 'with no hub it stops' 'makes nothing' 'creates no repository'; do grep -qiF -- "$s" "$T/d" || fail "define's section does not say: $s"; done
! grep -q 'gh repo create' "$K" || fail 'the skill runs gh repo create'
echo 'eco-define-nohub: ok'
