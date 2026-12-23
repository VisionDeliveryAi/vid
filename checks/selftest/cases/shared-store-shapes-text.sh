#!/bin/sh
# Purpose: selftest case — the `shared:` mark on a seam row and the eight shared-store shapes, as text. A text check gated on
# ViD's own skills beside checks/ (a project keeps no copy). Convicts unless: templates/INVENTORY.md's seam grammar line holds
# `[| shared:` after `peer:`, and its `shared:` bullet names the promise-against-mechanism lens, the shared-store shapes and
# that no court reads it; vid-test-inventory §4.2 names `shared:`, that the owner ratifies it with the row, that it is proposed
# before the genus lenses start and gates the shapes; the pass table's genus-lens row and genus-lens.md's `receives:` line name
# the seam rows carrying `shared:` and the shapes; genus-lens.md holds the section after the floor's shape 28, S1 to S8 each
# with its mark (S2, S3, S6 (P); S7 (E); S1, S4, S5, S8 none), S8 routed to a deploy-owed row, the gate on `shared:`, the
# promises crossing a shared seam alone, and the two-run drop rule; seed/README.md names the shapes as its exception outside the folder (mistakes.md, part J, the one inside).
# Env: CHECKS.
# selftest-reads: the files templates/INVENTORY.md, skills/vid-test-inventory/SKILL.md, skills/vid-test-inventory/passes/genus-lens.md, seed/README.md — the texts it reads by name
set -eu
R=$CHECKS/..
[ -f "$R/skills/vid-test-inventory/SKILL.md" ] || { echo 'needs skills/'; exit 77; }
BAD=''
no() { BAD="$BAD
shared-store-shapes-text: $*"; }
flat() { tr '\n' ' ' | tr -s ' '; }
has() { case "$1" in *"$2"*) ;; *) no "$3" ;; esac; }
# templates/INVENTORY.md: the grammar line and the bullet
G=$(grep '^ *seam | SEAM-NNN' "$R/templates/INVENTORY.md" || true)
case "$G" in *'[| peer:'*'[| shared:'*) ;; *) no "the seam grammar line does not hold '[| shared:' after peer:" ;; esac
B=$(awk '/^- Optional `\| shared:/ { on = 1 } on && /^$/ { exit } on' "$R/templates/INVENTORY.md" | flat)
[ -n "$B" ] || no 'templates/INVENTORY.md has no bullet for the optional `| shared:` field'
has "$B" 'promise against mechanism' 'the shared: bullet does not name the promise-against-mechanism lens'
has "$B" 'shared-store shapes' 'the shared: bullet does not name the shared-store shapes'
has "$B" 'No court reads it' 'the shared: bullet does not say no court reads it'
has "$B" 'a data store that other live systems also write, and names them in product words' 'the shared: bullet does not say what the field means'
has "$B" 'nor one proposed at the sitting' 'the shared: bullet does not let a mark proposed at the sitting gate the shapes'
# vid-test-inventory §4.2 and the pass table
I=$R/skills/vid-test-inventory/SKILL.md
F=$(awk '/^### 4\.2 / { on = 1; next } /^### 4\.3 / { exit } on' "$I" | flat)
has "$F" '`shared:`' '§4.2 does not name `shared:`'
has "$F" 'ratifies or strikes it with the row' '§4.2 does not say the owner ratifies or strikes `shared:` with the row'
has "$F" 'before §2'"'"'s genus lenses start' '§4.2 does not say the proposal is made before the genus lenses start'
has "$F" 'gates the shared-store shapes' '§4.2 does not say the proposed mark gates the shapes'
has "$F" 'Whoever writes a seam row (this sitting, and every door that writes or amends one)' '§4.2 does not give the proposal to every writer of a seam row'
has "$F" 'no new question is asked' '§4.2 does not say no new question is asked'
has "$F" 'at init and in append mode' '§4.2 does not place the proposal at init and in append mode'
has "$F" 'the candidates the shapes raised for that seam fall with it' '§4.2 does not drop a struck mark'"'"'s candidates'
has "$F" 'A later change to it is an inventory amendment, the owner'"'"'s' '§4.2 does not make a later change the owner'"'"'s amendment'
T=$(grep '^| Genus lens (§2) |' "$I" || true)
has "$T" 'when a seam row carries `shared:` or the sitting proposes it (§4.2), the seam rows carrying `shared:` or proposed to carry it' "the pass table's genus-lens row does not give the seam rows carrying shared: or proposed to, on that condition"
has "$T" 'at init, before the rows are written, the seams the sitting proposes to mark' "the pass table's genus-lens row does not give the seams proposed at init"
has "$T" 'shared-store shapes' "the pass table's genus-lens row does not name the shared-store shapes"
# genus-lens.md
L=$R/skills/vid-test-inventory/passes/genus-lens.md
RC=$(grep '^receives:' "$L" || true)
has "$RC" 'when a seam row carries `shared:` or the sitting proposes it, the seam rows carrying `shared:` or proposed to carry it' "genus-lens.md's receives: line does not give the seam rows carrying shared: or proposed to, on that condition"
has "$RC" 'at init, before the rows are written, the seams the sitting proposes to mark' "genus-lens.md's receives: line does not give the seams proposed at init"
has "$RC" 'shared-store shapes' "genus-lens.md's receives: line does not name the shared-store shapes"
awk '/^28\. / { f = 1 } f && /^\*\*Shared-store shapes/ { ok = 1 } END { exit !ok }' "$L" || no 'genus-lens.md has no **Shared-store shapes** section after the floor'"'"'s shape 28'
S=$(awk '/^\*\*Shared-store shapes/ { on = 1 } on' "$L")
SF=$(printf '%s\n' "$S" | awk '/^- \*\*S1\.\*\*/ { exit } { print }' | flat)
has "$SF" 'only when a seam row' 'the section does not gate the shapes on a seam row carrying shared:'
has "$SF" '`shared:`' 'the section does not name `shared:`'
has "$SF" 'only to promises that cross' 'the section does not apply the shapes only to promises crossing a shared seam'
has "$SF" 'given none, it applies none' 'the section does not tell a lens given no shared seam row to apply none of the shapes'
has "$SF" 'at init, before the rows are written, the seam the sitting proposes to mark' 'the section does not let a seam proposed at init gate the shapes'
has "$SF" 'the delta'"'"'s promises that cross a shared seam' 'the section does not scope the shapes in append mode to the delta'"'"'s promises'
has "$SF" 'when the delta adds `shared:` to a seam row, to every promise crossing that seam, changed or not' 'the section lacks the first mark'"'"'s every-promise rule'
has "$SF" 'passes the bar above' 'the section does not put the shapes'"'"' candidates through the bar'
has "$SF" 'a mark struck at ratification takes the candidates raised for its seam with it' 'the section does not drop a struck mark'"'"'s candidates'
has "$SF" 'spawns its hostility sibling under §4.3' 'the section does not give a ratified (P) shape its hostility sibling'
has "$SF" 'fires nothing across two runs of shared-store projects' 'the section lacks the two-run drop rule'
shape() { printf '%s\n' "$S" | awk -v n="$1" '$0 ~ ("^- \\*\\*S" n "\\.\\*\\*") { on = 1; print; next } on && (/^$/ || /^- /) { exit } on' | flat; }
for n in 1 2 3 4 5 6 7 8; do X=$(shape $n)
  [ -n "$X" ] || { no "shape S$n is missing"; continue; }
  case $n in 2|3|6) want='(P)' ;; 7) want='(E)' ;; *) want='' ;; esac
  for m in '(P)' '(E)'; do case "$X" in *"$m"*) [ "$m" = "$want" ] || no "S$n carries $m, which the table does not give it" ;;
    *) [ "$m" != "$want" ] || no "S$n lacks its mark $m" ;; esac; done
done
has "$(shape 8)" 'deploy-owed row' 'S8 is not routed to a deploy-owed row'
has "$(shape 1)" 'delivers every change or the latest state' 'S1 lost its behaviour'
has "$(shape 2)" 'never moves past a change still uncommitted' 'S2 lost its behaviour'
has "$(shape 3)" 'survives the loss of any store holding it' 'S3 lost its behaviour'
has "$(shape 4)" 'names the common point both sides are read at' 'S4 lost its behaviour'
has "$(shape 5)" 'attributed to its owner after the record is gone' 'S5 lost its behaviour'
has "$(shape 6)" 'is one comparable value' 'S6 lost its behaviour'
has "$(shape 7)" 'A rule row with a census of intake paths' 'S7 lost its behaviour'
has "$(shape 8)" 'rehearsed at representative size against its window before it first runs for real' 'S8 lost its behaviour'
# seed/README.md
D=$(flat < "$R/seed/README.md")
has "$D" 'shared-store shapes' 'seed/README.md does not name the shared-store shapes'
has "$D" 'genus-lens.md' 'seed/README.md does not name where the shapes live'
has "$D" 'offered only for a seam marked `shared:`' 'seed/README.md does not say the exception is offered only for a seam marked shared:'
has "$D" 'One more exception ships outside this folder: the shared-store shapes' 'seed/README.md does not call the shapes its exception outside the folder'
has "$D" 'two-run rule' 'seed/README.md does not put the shapes under the two-run drop rule'
[ -z "$BAD" ] || { printf '%s\n' "$BAD" >&2; exit 1; }
echo 'shared-store-shapes-text: ok'
