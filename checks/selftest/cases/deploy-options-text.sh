#!/bin/sh
# Purpose: selftest case — the deploy options' texts. vid-staging-setup's Part 1 names `infrastructure: provided` beside the hosting
# block's keys; its Part 2 holds the paragraph for it: steps 2 to 4 create and change nothing, each a read-only check, a missing one a
# stop that names it, DEPLOYMENT.md recording the release path, and another value a stop. vid-deploy's credential boundary names the
# option and that nothing is provisioned under it. DevAgent's deployer role names `infrastructure: provided`, `resources:` and `ready:`,
# that it sets nothing up under the option and that its question names each missing resource; setup.md lists the three record
# lines; DevAgent's README names both options and leaves `resources:` and `ready:` out of the notes. The deployer role, setup.md and the README
# each say that a staging or production reachable only inside the team's private network needs DevAgent to run on a machine inside it.
# Skips where skills/ or devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files skills/vid-staging-setup/SKILL.md, skills/vid-deploy/SKILL.md, devagent/agents/deployer.md, devagent/test-manager/setup.md, devagent/README.md — the texts it reads by name
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/devagent" ] && [ -d "$R/skills" ] || { echo 'needs skills/ and devagent/'; exit 77; }
fail() { echo "deploy-options-text: $*" >&2; exit 1; }
SS=$R/skills/vid-staging-setup/SKILL.md; DE=$R/skills/vid-deploy/SKILL.md; DPM=$R/devagent/agents/deployer.md; SU=$R/devagent/test-manager/setup.md; RD=$R/devagent/README.md
# sec <file> <heading>: the section under that heading, to the next `## `, its spaces squeezed
sec() { awk -v h="$2" '$0 == h { on = 1; next } on && /^## / { exit } on' "$1" | tr -s '[:space:]' ' '; }
in_() { printf '%s' "$1" | grep -qF -- "$2" || fail "$3 lacks: $2"; }
P1=$(sec "$SS" '## Part 1 — "Where it runs": the questions and their record'); P2=$(sec "$SS" '## Part 2 — "Build the test site": from the block')
in_ "$P1" '`infrastructure: provided`' "vid-staging-setup's Part 1"; in_ "$P1" 'later answer' "vid-staging-setup's Part 1"
for l in '`infrastructure: provided`' 'create and change nothing' 'read-only check' 'a stop that names it' 'release path' 'DEPLOYMENT.md' 'any other value'; do in_ "$P2" "$l" "vid-staging-setup's Part 2"; done
CB=$(sec "$DE" '## The credential boundary (hard law)'); in_ "$CB" '`infrastructure: provided`' "vid-deploy's credential boundary"; in_ "$CB" 'provision nothing' "vid-deploy's credential boundary"
D=$(tr -s '[:space:]' ' ' < "$DPM"); for l in '`infrastructure: provided`' '`resources:' '`ready:' 'set nothing up' 'naming each missing resource'; do in_ "$D" "$l" 'deployer.md'; done
for k in infrastructure resources ready; do grep -q "^$k: " "$SU" || fail "setup.md does not list $k:"; done
N=$(tr -s '[:space:]' ' ' < "$RD"); for l in '`infrastructure: provided`' '`resources:`' '`ready:`' '`production-logs:`, `resources:` and `ready:` lines'; do in_ "$N" "$l" "DevAgent's README"; done
for f in "$DPM" "$SU" "$RD"; do in_ "$(tr -s '[:space:]' ' ' < "$f")" 'needs DevAgent to run on a machine inside' "${f#"$R"/}"; done
echo 'deploy-options-text: ok'
