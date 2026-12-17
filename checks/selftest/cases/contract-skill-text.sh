#!/bin/sh
# Purpose: selftest case — CONTRACTS-1's skill and template text (reads skills/ and templates/; a project's layout has neither, exit
# 77). vid-ecosystem names the copy at join (`parse contract <id> v<n> @<the pin's commit>`), the block put into interface.md by
# `parse contract <id> v<n> ARCHITECTURE.md` at propose, and join's list as the read's eco-seam lines; vid-incorporate names the copy
# landing with the pin, `peer:`, and develop's provider row (`origin: plan provides <id> v<n>`); vid-plan and vid-replan name the
# provider row and the `provides` flag; vid-run names the read's line `eco-provides <id> v<n> [<why>]`; templates/INVENTORY.md names
# the seam row's `peer:`; templates/ARCHITECTURE.md holds the block's form (interface:, operation, message, example) and no
# vid-contract fence line, so no project carries a block it did not write; templates/PLAN.md holds the provider row's form.
# P9-2: the contract skill's step 0 lists its conversation (`checks/design-work.sh conversation`, vid-design draw's own line) in its first item,
# after the mode check and before the versions, and never in /vid run's own conversation, step 6's landing there included; what that
# command and the two hooks say of a listed session fits it too, not the design conversation alone. Run here, in a project the check
# takes: the line it prints, and the session listed once. Env: CHECKS.
# selftest-reads: the files checks/design-work.sh, hooks/reentry.sh, hooks/reread.sh, skills/vid-contract/SKILL.md, skills/vid-ecosystem/SKILL.md, skills/vid-incorporate/SKILL.md, skills/vid-plan/SKILL.md, skills/vid-replan/SKILL.md, skills/vid-run/SKILL.md, templates/ARCHITECTURE.md, templates/INVENTORY.md, templates/PLAN.md — the skill texts and templates it reads by name
set -eu
R=$CHECKS/..; S=$R/skills
[ -d "$S/vid-ecosystem" ] && [ -d "$R/templates" ] || { echo 'contract-skill-text: no skills/ or templates/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "contract-skill-text: $*" >&2; exit 1; }
has() { grep -qF -- "$2" "$1" || fail "$(basename "$(dirname "$1")")/$(basename "$1") does not say: $2"; }
SE=$S/vid-ecosystem/SKILL.md; SI=$S/vid-incorporate/SKILL.md; SP=$S/vid-plan/SKILL.md; SR=$S/vid-replan/SKILL.md; SN=$S/vid-run/SKILL.md
has "$SE" 'parse contract <id> v<n> @<the pin'"'"'s commit>'
has "$SE" 'parse contract <id> v<n> ARCHITECTURE.md'
has "$SE" 'the read'"'"'s `eco-seam` lines'
has "$SE" '```vid-contract'
has "$SI" 'parse contract <id> v<n> @<the pin'"'"'s commit>'
has "$SI" 'peer:'
has "$SI" 'origin: plan provides <id> v<n>'
has "$SP" 'origin: plan provides <id> v<n>'
has "$SP" '`provides <id> v<n>`'
has "$SR" 'origin: plan provides <id> v<n>'
has "$SR" '`provides <id> v<n>`'
has "$SN" 'eco-provides <id> v<n> [<why>]'
TI=$R/templates/INVENTORY.md; TA=$R/templates/ARCHITECTURE.md; TP=$R/templates/PLAN.md
has "$TI" '[| peer: <member>|outside]'
has "$TI" 'peer:'
for l in 'interface: <id> v<n>' 'operation <name>' 'message <name>' 'example EX-<n> | <name>'; do has "$TA" "$l"; done
! grep -q '```vid-contract' "$TA" || fail 'templates/ARCHITECTURE.md holds a vid-contract fence line'
has "$TP" 'origin: plan provides <id> v<n>'
# P9-2
SC=$S/vid-contract/SKILL.md; L='sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" conversation'
has "$S/vid-design/SKILL.md" "$L"; has "$SC" "$L"
at() { grep -nF -- "$1" "$SC" | head -n 1 | cut -d: -f1; }
m=$(at '# the mode'); c=$(at "$L"); v=$(at '2. **The versions.**'); [ "$m" -lt "$c" ] && [ "$c" -lt "$v" ] || fail 'vid-contract does not list its conversation right after the mode check'
I1=$(sed -n "${m},${v}p" "$SC" | tr '\n' ' ' | tr -s ' ')
for w in "Never in \`/vid run\`'s own conversation" 'step 6' 'without a session id'; do printf '%s' "$I1" | grep -qF -- "$w" || fail "vid-contract's step 0.1 does not say: $w"; done
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"; mkdir .vid; for i in 1 2; do CLAUDE_CODE_SESSION_ID=C1 sh "$CHECKS/design-work.sh" conversation > out 2>&1 || fail 'the conversation is not listed'; done
[ "$(cat .vid/design/conversation)" = 'session C1' ] || fail 'the session is not listed once'; [ "$(cat out)" = 'a conversation of its own: session C1' ] || fail "its line calls it something else: $(cat out)"
if CLAUDE_CODE_SESSION_ID='' sh "$CHECKS/design-work.sh" conversation > out 2>&1 || grep -q 'design conversation' out; then fail 'without a session id it is listed, or called the design conversation'; fi
for f in checks/design-work.sh hooks/reentry.sh hooks/reread.sh; do grep -q '#.*conversation of its own' "$R/$f" || fail "$f's comment speaks of the design conversation alone"; done
exit 0
