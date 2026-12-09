#!/bin/sh
# Purpose: selftest case — the shipped documents say where GitHub auto deploys as devagent/README.md says it: DevAgent deploys staging
# and production to the project's chosen host, after the owner's yes for production; the rehearsal is a sealed copy on its machine;
# local copies are for a test alone. A drift check: none of the stale phrases below is in README.md or in a document or picture
# in the tutorials folder (each says GitHub auto deploys only local copies, has no real host, or leaves the host to a later release),
# devagent/README.md still says the chosen host, and README.md's GitHub auto paragraph names the chosen host too. Skips where the
# tutorials folder and the release set are both absent (a project's layout). Env: CHECKS.
# selftest-reads: the whole tree — README.md, devagent/README.md, and every document and picture in the tutorials folder
set -eu
fail() { echo "docs-deploy-host: $*" >&2; exit 1; }
R=$CHECKS/..; D=$R/docs; TU=$D/tutorials
if [ ! -d "$TU" ]; then [ -f "$D/PUBLISH-SET" ] || { echo 'needs the tutorials folder'; exit 77; }; fail 'the release set is here and the tutorials folder is not'; fi
[ -f "$R/README.md" ] && [ -f "$R/devagent/README.md" ] || fail 'README.md or devagent/README.md is missing'
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cat > "$T/stale" <<'P'
only as local copies
no real host today
in a later release
not part of this mode today
runs on your machine, and nowhere else
not on a host
a real host is a step you take yourself
a local copy, not a host
in this mode, today, a local copy
running as a local copy
this machine, as local copies
a test site: a local copy
ends as local copies
the test site is always the product started on your own machine
answers at an address on your own machine
are run against the local copies
product running on your machine
a deploy command that takes the product to a real host
not yet on a host
the product runs on your machine
the product started on your own machine
local copies on your own machine
P
{ echo "$R/README.md"; find "$TU" -type f \( -name '*.md' -o -name '*.svg' \); } | LC_ALL=C sort > "$T/files"
bad=0; while IFS= read -r f; do grep -n -i -F -f "$T/stale" "$f" > "$T/hit" 2>/dev/null || continue
  sed "s|^|${f#"$R"/}:|" "$T/hit" | cut -c1-200 >&2; bad=1; done < "$T/files"
[ "$bad" = 0 ] || fail 'a shipped document says GitHub auto deploys only local copies, or has no real host (above)'
P="the project's chosen host"
grep -qF "DevAgent deploys staging and production to $P" "$R/devagent/README.md" || fail "devagent/README.md no longer says DevAgent deploys staging and production to $P: this check reads it"
awk '/^- \*\*GitHub auto\*\*/ { g = 1 } g && /^- \*\*/ && !/^- \*\*GitHub auto\*\*/ { exit } g' "$R/README.md" > "$T/ga"
[ -s "$T/ga" ] || fail "README.md has no GitHub auto paragraph"
tr '\n' ' ' < "$T/ga" | sed 's/  */ /g' | grep -qF "$P" || fail "README.md's GitHub auto paragraph does not name $P"
exit 0
