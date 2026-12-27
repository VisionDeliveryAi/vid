#!/bin/sh
# Purpose: selftest case — an older ViD does not silently undo a newer one (SELF-UPDATE-SPEC R8), checks/refresh.sh and connect.sh refresh-no, from a plugin's
# folder of a known version. A project whose checks/ a newer version refreshed waits for a yes, exit 3, nothing copied, and so does one whose records-version alone
# is higher; --check prints the same line, exit 5; versions are compared as numbers; a yes puts the older one back, and then nothing waits; a checks/ from an older version
# is refreshed as before. A no through refresh-no is said and not recorded there, and recorded where the project's checks/ is not newer. connect.sh's start
# ends with the reason. The three local verbs go on at a no. Env: CHECKS.
# selftest-reads: the whole tree — checks/, copied as a plugin's
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "refresh-newer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b
# old and new, two plugins' folders: 0.26.12.9.0 and 0.26.12.16.0, one file apart
for v in 9 16; do mkdir -p "$T/$v/.claude-plugin"; cp -R "$CHECKS" "$T/$v/checks"; printf '{\n  "name": "vid",\n  "version": "0.26.12.%s.0"\n}\n' "$v" > "$T/$v/.claude-plugin/plugin.json"; done; echo '# newer' >> "$T/16/checks/tell.sh"
rf() { _v=$1; shift; RC=0; sh "$T/$_v/checks/refresh.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
L='newer checks/ from 0.26.12.16.0: this conversation runs 0.26.12.9.0'
mkdir "$T/p"; cd "$T/p"; git init -q; echo x > PRD.md; git add PRD.md; git commit -qm init
rf 9; [ "$RC" = 0 ] || fail "the first refresh ($RC)"; rf 16; [ "$RC" = 0 ] && grep -q '^refresh: refreshed 0.26.12.16.0 ' "$T/out" || fail "from an older version it waits ($RC)"
H=$(git rev-parse HEAD); rf 9; [ "$RC" = 3 ] && grep -qxF "$L" "$T/out" && grep -qF "refresh: waits for the owner's yes — $L" "$T/out" || fail "a newer checks/ does not wait ($RC)"
[ "$(git rev-parse HEAD)" = "$H" ] && [ -z "$(git status --porcelain)" ] || fail 'something was copied before the yes'
rf 9 --check; [ "$RC" = 5 ] && grep -qxF "$L" "$T/out" || fail "--check ($RC)"; rf 9 --newer; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "$L" ] || fail '--newer'; rf 16 --newer; [ ! -s "$T/out" ] || fail '--newer on its own version'
rf 16; grep -qx 'refresh: current' "$T/out" || fail 'the newer one is not current'
# the no, through connect.sh
RC=0; sh "$T/9/checks/connect.sh" refresh-no 'not now' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qF "not recorded, as it is this conversation that is older ($L)" "$T/out" && [ ! -e .vid/next/refresh-no ] || fail "the no to a newer checks/ ($RC)"
sh "$T/16/checks/connect.sh" refresh-no 'not now' > "$T/out" 2>&1; [ -s .vid/next/refresh-no ] || fail 'any other no is no longer recorded'
# with a local edit too, both are said; the yes, and then nothing waits
echo '# mine' >> checks/ask.sh; rf 9; [ "$RC" = 3 ] && grep -qF 'and 1 local change(s)' "$T/out" || fail "a local edit beside it ($RC)"; git checkout -q checks/ask.sh
rf 9 --yes; [ "$RC" = 0 ] && grep -q '^refresh: refreshed 0.26.12.9.0 ' "$T/out" || fail "the yes ($RC)"; rf 9 --newer; [ ! -s "$T/out" ] || fail 'after the yes it still waits'
# by the records number alone: checks/ an init copied, with no refresh commit
mkdir "$T/q"; cd "$T/q"; git init -q; cp -R "$CHECKS" checks; n=$(sed -n 's/^records: //p' checks/records-version | head -n 1); sed "s/^records: .*/records: $((n + 1))/" "$CHECKS/records-version" > checks/records-version; git add -A; git commit -qm init
rf 9; [ "$RC" = 3 ] && grep -q "^newer checks/ from a ViD of records $((n + 1)): this conversation runs 0.26.12.9.0, records $n\$" "$T/out" || fail "a higher records number does not wait ($RC)"
# the start's line repeats the reason
grep -qF 'waits for the owner'"'"'s yes to ${_nw:-the local edits listed above}' "$CHECKS/connect.sh" || fail "connect.sh's line at the wait does not repeat the reason"
[ -f "$CHECKS/../skills/vid-deploy/SKILL.md" ] || { echo 'refresh-newer: ok'; exit 0; }
for k in vid-develop vid-fix vid-deploy; do tr '\n' ' ' < "$CHECKS/../skills/$k/SKILL.md" | tr -s ' ' | grep -qF 'With a line `newer checks/ from <v>` say this instead: a newer ViD brought the project'"'"'s checks up to date, a new conversation has it, and a yes here is only for going back to the older one on purpose (then `--yes`); on their no go on.' || fail "$k does not say what a newer checks/ is"; done
echo 'refresh-newer: ok'
