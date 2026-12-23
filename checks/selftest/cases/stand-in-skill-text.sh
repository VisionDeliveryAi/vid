#!/bin/sh
# Purpose: selftest case — CONTRACTS-2's text places (reads skills/, devagent/, contract/ and templates/; a project's layout has
# none, exit 77). vid-test-inventory holds the member seam's value, that a member seam never carries `place: dev`, that a seam whose
# pin has not landed keeps today's value, and the contract Provenance form; vid-incorporate and vid-ecosystem's join set a member
# `via` seam to the contract value, a seam that sends (its `peer:` not `outside`) to `unreachable-risk(contract <id> v<n>)` when its
# `provides:` line lands, and drop `place: dev`; vid-ecosystem's contract section and templates/ARCHITECTURE.md's comment hold an
# example's `free:` line, vid-ecosystem saying ViD writes it with the version; vid-test-writing holds the member stand-in
# paragraph, its limit, and its table row pointing to it; templates/INVENTORY.md the Provenance form; DevAgent's test author and
# deployer the saved-answers exception; the contract the member meaning of `real`; vid-deploy gate 2's member payment,
# not re-based. Env: CHECKS.
# selftest-reads: the files devagent/agents/deployer.md, devagent/agents/test-author.md, contract/CONTRACT.md, skills/vid-deploy/SKILL.md, skills/vid-ecosystem/SKILL.md, skills/vid-incorporate/SKILL.md, skills/vid-test-inventory/SKILL.md, skills/vid-test-writing/SKILL.md, templates/ARCHITECTURE.md, templates/INVENTORY.md — the skill texts, documents and templates it reads by name
set -eu
R=$CHECKS/..; S=$R/skills
[ -d "$S/vid-ecosystem" ] && [ -d "$R/templates" ] && [ -d "$R/devagent" ] || { echo 'stand-in-skill-text: no skills/, templates/ or devagent/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "stand-in-skill-text: $*" >&2; exit 1; }
[ -f "$R/contract/CONTRACT.md" ] || fail 'no contract/CONTRACT.md'
has() { tr '\n' ' ' < "$1" | sed 's/  */ /g' | grep -qF -- "$2" || fail "${1#"$R"/} does not say: $2"; }
TI=$S/vid-test-inventory/SKILL.md; SI=$S/vid-incorporate/SKILL.md; SE=$S/vid-ecosystem/SKILL.md; TW=$S/vid-test-writing/SKILL.md
SD=$S/vid-deploy/SKILL.md; RF=$R/contract/CONTRACT.md; DTA=$R/devagent/agents/test-author.md; DDP=$R/devagent/agents/deployer.md
TINV=$R/templates/INVENTORY.md; TARC=$R/templates/ARCHITECTURE.md
V='unreachable-risk(contract <id> v<n> at <pin12>)'; VS='unreachable-risk(contract <id> v<n>)'; PV='`contract <id> v<n> at <pin12> <EX-ids>`'
# A: the value, never place: dev, a seam whose pin has not landed
has "$TI" "$V"; has "$TI" "$VS"; has "$TI" 'A member seam never carries `place: dev`'; has "$TI" 'has not landed keeps today'"'"'s value'
for f in "$SI" "$SE"; do has "$f" 'A member `via` seam'; has "$f" "$V"; has "$f" "whose \`peer:\` is not \`outside\`"; has "$f" "$VS"; has "$f" 'a `place: dev` on it is dropped'; done
# B: the free: line, the stand-in paragraph, its limit, the table row, the Provenance form
has "$SE" 'free: <the parts of this example that may take other values>'; has "$SE" 'writes each example'"'"'s `free:` line with the version'
has "$TARC" 'free: <the parts of this example that may take other values>'
has "$TW" '**A member system'"'"'s stand-in**'; has "$TW" 'answers saved on staging never become it'
has "$TW" 'each run gives one other value for a free part, not every one'
has "$TW" '| reaches an external service | a fake checked against the real contract; for a member system, its stand-in (below) |'
has "$TW" 'opens `Provenance: contract <id> v<n> at <pin12> <EX-ids>`'
has "$TINV" "$PV"; has "$TI" "$PV"
# C.2: saved answers stay out
has "$DTA" 'except a member system'"'"'s, whose stand-in stays its contract'"'"'s examples'
has "$DDP" 'except a member system'"'"'s, whose stand-in stays its contract'"'"'s examples'
# D: real for a member, gate 2's member payment
has "$RF" 'for a member seam, `real` means a deployed copy of that member'
has "$SD" 'A member seam, `probe: unreachable-risk(contract …)`, is paid the same way'; has "$SD" 'is **not** re-based'
exit 0
