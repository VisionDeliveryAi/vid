#!/bin/sh
# Purpose: selftest case — ViD's look for a new version of itself in Codex, where the sandbox closes ViD's settings folder and the network (CODEX-REPAIRS-SPEC R1,
# R2), checks/update.sh on stand-ins (fixtures/update.sh). The sandbox is stood in for by CODEX_THREAD_ID with no CLAUDECODE, the folder vid/update without write
# rights, a TMPDIR of the case's own and the git that finds no host. The question asked once, its marks in the temporary folder and read from either; after a
# yes and with no network the line for `look again`, once a day for the computer; `look again` past the day's mark, once a day, on a yes alone; a version told
# once, from either folder; both folders closed, or Claude Code with the folder closed: silent, nothing in the temporary folder. Skipped for root. Env: CHECKS.
# selftest-reads: the files checks/update.sh, checks/lib.sh, checks/net.sh — the script and what it loads
set -eu
[ "$(id -u)" != 0 ] || { echo 'root writes in every folder'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'chmod -R u+w "$T"; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/update.sh"
TMPDIR=$T/tmp; export TMPDIR; TM=$TMPDIR/vid-update-$(id -u)
fail() { echo "update-codex: $*" >&2; echo "printed: ${OUT:-}" >&2; cat "$T/err" >&2 2>/dev/null; find "$UU" "$TM" >&2 2>/dev/null; exit 1; }
is() { [ "$RC" = 0 ] && [ "$OUT" = "$1" ] || fail "$2 ($RC): not: $1"; }
# cx <what>…: a run in Codex; cc: one in Claude Code; shut, open_: the settings folder; new: nothing said, asked or answered anywhere
cx() { RC=0; OUT=$(unset CLAUDECODE; CODEX_THREAD_ID=x; export CODEX_THREAD_ID; sh "$UC/$(up_v 16.0)/checks/update.sh" "$@" 2> "$T/err") || RC=$?; }
cc() { up 16.0 "$@"; }
shut() { mkdir -p "$UU"; chmod 555 "$UU"; }; open_() { chmod 755 "$UU"; }
new() { [ ! -d "$UU" ] || open_; up_new; rm -rf "$TMPDIR"; mkdir -p "$TMPDIR"; up_in user 16.0; up_tags 16.0; up_offer 16.0; }
nonet() { echo 'fatal: Could not resolve host: github.com' > "$T/net"; }; net() { rm -f "$T/net"; }
mkdir -p "$T/p" "$T/q"; "$UGIT" init -q "$T/p"; "$UGIT" init -q "$T/q"; cd "$T/p"
ASK='update: ask — run the vid-update skill now: ViD has not yet asked whether it may update itself on this computer'
AGAIN="update: look again — ask Codex's permission and run outside its sandbox: sh \"$UC/$(up_v 16.0)/checks/update.sh\" look again"
OUTNOW="update: $(up_v 17.0) is out; in Codex ViD does not update itself: it is taken by hand, and Codex then asks you to trust the hook of ViD again; on each computer that runs DevAgent, take it there first"
# no answer, closed: asked once an hour until the words are fetched, and then never again, closed or open, in Codex or in Claude Code
new; shut; up_at 2026-12-25T12:00
cx look; is "$ASK" 'the first look in the sandbox'; cx look; is '' 'a second look in the same hour'; open_; cc look; is '' 'the same hour, in Claude Code'; cx look; is '' 'the same hour, outside the sandbox'; shut
up_at 2026-12-25T13:00; cx look; is "$ASK" 'the next hour, not yet asked'
cx question; case $OUT in *'and what to type; Codex may ask you to allow a look.'*) ;; *) fail "the question's words in Codex" ;; esac
[ -z "$(ls "$UU")" ] || fail 'something was written in the closed folder'
for w in 2026-12-25T14:00 2026-12-26T14:00; do up_at "$w"; shut; cx look; is '' "asked again in the sandbox, $w"; open_; cx look; is '' "asked again outside the sandbox, $w"; cc look; is '' "asked again in Claude Code, $w"; done
# an answer the folder does not take is not taken for kept
shut; cx on yes; is "update: the answer could not be written in $UU" 'an answer in the sandbox'; cx status; case $OUT in *'is open'*) ;; *) fail 'an answer that was not kept passes for kept' ;; esac
# a yes, no network, Claude Code having looked first that day: the line, once for the computer
new; cc on yes; up_at 2026-12-25T12:00; cc look; is '' 'the look of Claude Code'; printf '2026-12-25T12:00:00Z\t%s\tnothing new\n' "$T/p" > "$UU/last"; up_tags 16.0 17.0; nonet; shut
cx look; is "$AGAIN" 'closed, no network'; cx look; is '' 'the line said twice in a day'; cd "$T/q"; cx look; is '' 'the line said again from a second project'; cd "$T/p"
cx now; is 'update: could not look today: fatal: Could not resolve host: github.com' 'now, closed'
cx look again; is 'update: could not look today: fatal: Could not resolve host: github.com' 'look again, still inside the sandbox'; cx status; case $OUT in *"the last look, "*'Could not resolve host'*) ;; *) fail "status does not read the temporary folder's last look" ;; esac
# with the permission: past both day marks, once
open_; net; cx look; is '' 'a plain look the same day'; cx look again; is "$OUTNOW" 'look again, outside the sandbox'; cx look again; is '' 'a second look again'
cx status; case $OUT in *"$(up_v 17.0) is out"*) ;; *) fail 'status does not say the later of the two last looks' ;; esac
up_at 2026-12-26T12:00; shut; cx look; is '' 'a version told outside the sandbox, the next day inside it'
# a version told in the sandbox, its network open: not told again outside it
new; cc on yes; up_tags 16.0 17.0; up_at 2026-12-25T12:00; shut; cx look; is "$OUTNOW" 'closed, with network'; up_at 2026-12-26T12:00; open_; cx look; is '' 'the same version told outside the sandbox the next day'
# look again needs the yes, and the hour
new; up_tags 16.0 17.0; cx look again; is '' 'look again with no answer'; cc off no; cx look again; is '' 'look again after a no'; cc on yes; up_at 2026-12-26T08:59; cx look again; is '' 'look again before the hour'
# both folders closed: silent. Claude Code with the folder closed: silent, and nothing in the temporary folder
new; up_at 2026-12-25T12:00; shut; chmod 555 "$TMPDIR"; cx look; is '' 'both closed, no answer'; open_; cc on yes; shut; nonet; cx look; is '' 'both closed, a yes'; chmod 755 "$TMPDIR"
new; shut; cc look; is '' 'Claude Code, the folder closed'; open_; cc on yes; shut; cc look; is '' 'Claude Code, the folder closed, a yes'; [ ! -e "$TM" ] || fail 'Claude Code wrote in the temporary folder'
# with full access nothing goes to the temporary folder, and what a run could not reach is said as before
new; cx look; is "$ASK" 'full access'; cx on yes; nonet; cx look; is 'update: could not look today: fatal: Could not resolve host: github.com' 'full access, no network'; [ ! -e "$TM" ] || fail 'a run that may write wrote in the temporary folder'
echo 'update-codex: ok'
