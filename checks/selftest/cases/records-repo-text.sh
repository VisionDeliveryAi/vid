#!/bin/sh
# Purpose: selftest case — what the skills and guides say of ViD's own records (RECORDS-REPO R1 to R4). vid-plan asks state-repo in both modes, with
# no "not yet"; vid-init alone asks for the early copy, once, after the first approval, saying what it holds, and vid-init,
# vid-create-prd, vid-add and vid-plan push it after each approval, vid-develop nowhere; vid-connect says where a paper worth keeping
# goes and how the records move, the act run only on the owner's yes, and vid-run and vid-mode point there; the texts ViD writes to a team and to a
# DevAgent, the guides of GitHub auto and the README no longer say ViD's records are in the spec repository. Skipped outside the plugin. Env: CHECKS.
# selftest-reads: the whole tree — the skills, the guides, README.md, RECORDS.md and checks/writer.sh
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -f "$R/.claude-plugin/plugin.json" ] && [ -d "$R/skills" ] || { echo 'needs the plugin'; exit 77; }
fail() { echo "records-repo-text: $*" >&2; exit 1; }
one() { tr '\n' ' ' < "$R/$1" | tr -s ' '; }
has() { case "$(one "$1")" in *"$2"*) ;; *) fail "$1 does not say: $2" ;; esac; }
no() { case "$(one "$1")" in *"$2"*) fail "$1 still says: $2" ;; esac; }
P='"${CLAUDE_PLUGIN_ROOT}/checks/github.sh"'
has skills/vid-plan/SKILL.md "**Where ViD's own records go** (RECORDS-REPO R1), with the repositories, in both GitHub modes"
has skills/vid-plan/SKILL.md 'There is no "not yet" for it'; has skills/vid-plan/SKILL.md "naming it is your yes for me to make it, private"
has skills/vid-init/SKILL.md "sh $P copy asked"; has skills/vid-init/SKILL.md "It holds the project's files, and its code too once there is some."; has skills/vid-init/SKILL.md 'never inside a pause'
for s in vid-init vid-create-prd vid-add vid-plan; do has "skills/$s/SKILL.md" "$P copy push"; done
for s in "$R"/skills/*/SKILL.md; do n=$(basename "$(dirname "$s")"); case $n in vid-init|vid-plan) ;; *) ! grep -q 'copy asked' "$s" || fail "$n asks for the early copy" ;; esac; done
! tr '\n' ' ' < "$R/skills/vid-develop/SKILL.md" | grep -q 'github.sh" *copy' || fail 'vid-develop pushes the early copy'
has skills/vid-connect/SKILL.md "A draft, a review or a reading note worth keeping goes in \`.vid/next/papers/\`, which is saved with the records; anywhere else under \`.vid/\`, it is on this machine alone."
has skills/vid-connect/SKILL.md "## Moving the records"; has skills/vid-connect/SKILL.md "what could be read before may have been copied"; has skills/vid-connect/SKILL.md 'On their yes to that, and not before, `sh '"$P"' state-move <owner/name> --words'
for s in vid-run vid-mode; do has "skills/$s/SKILL.md" '"Moving the records"'; done; has RECORDS.md '`.vid/next/papers/`'
has checks/writer.sh 'its main alone: its other branches are no part of the spec'; no checks/writer.sh "its other branches hold ViD's records"
TU=docs; TU=$TU/tutorials; for f in "$TU/TUTORIAL-GITHUB-AUTO.md" "$TU/OVERVIEW-GITHUB-AUTO.md" README.md; do no "$f" 'saved on a branch of the spec repository'; no "$f" "ViD's own records on other branches"; done
has "$TU/TUTORIAL-GITHUB-AUTO.md" "Where ViD's own records go"; has README.md 'go to a private repository of their own'
echo 'records-repo-text: ok'
