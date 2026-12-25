#!/bin/sh
# Purpose: selftest case — the plan is out of the spec's skills (THREE-LAYERS, step 1). skills/LAYERS.md gives every skill its layer, each once and
# no other. No skill of the layer Spec, its files beside SKILL.md included, names the plan's block, PLAN.md or `--plan` outside a section headed
# `### develop`, but for two review briefs' lines that say what the planner's sitting or the door hands over. The door in vid-fix alone points to the
# planner's text, vid-plan/PLACING.md, once, for GitHub auto, in its step 2 before the draft; the verbs that draft through it send to that step.
# PLACING.md holds what moved: where each kind of row goes, PLAN.md's lines, the pin and provider rows, the calls that take the block, the refusals.
# Each fault is planted on a copy and must be found. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the whole tree — every skill's folder and text
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-fix" ] || { echo 'skill-layers: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "skill-layers: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
# layers <skills folder>: `<layer><TAB><skill>` a line, from LAYERS.md's table
layers() { awk -F'|' '/^\| *Layer *\|/ { on = 1; next } on && !/^\|/ { exit } on && !/^\|-/ { l = $2; gsub(/^ +| +$/, "", l); n = split($3, a, ","); for (i = 1; i <= n; i++) { gsub(/ /, "", a[i]); print l "\t" a[i] } }' "$1/LAYERS.md"; }
# court <skills folder>: a line for each fault, none when it is right
court() {
  [ -f "$1/LAYERS.md" ] && [ -f "$1/vid-plan/PLACING.md" ] || { echo 'no LAYERS.md, or no vid-plan/PLACING.md'; return 0; }
  layers "$1" | cut -f 2 | LC_ALL=C sort > "$T/named"; for d in "$1"/*/; do basename "$d"; done | LC_ALL=C sort > "$T/there"
  diff "$T/there" "$T/named" | sed -n 's/^< \(.*\)/\1 has no layer/p; s/^> \(.*\)/\1 is named twice, or is no skill/p'
  for k in $(layers "$1" | awk -F'\t' '$1 == "Spec" { print $2 }'); do
    find "$1/$k" -type f -name '*.md' ! -path '*/selftest/*' | LC_ALL=C sort | while IFS= read -r f; do w=${f#"$1/"}
      # out: a develop section, up to the next heading of its level or above; in a review brief, its receives: line; the strength lens's sitting of the planner's
      awk -v W="$w" '/^### develop$/ { d = 1; next } d && /^##?#? / { d = 0 } W ~ /passes\// && /^receives:/ { next }
        W ~ /passes\/counterexample-lens\.md$/ && /^\*\*Mode `plan`, at the planner/ { m = 1 } m && !NF { m = 0 } !d && !m' "$f" > "$T/f"
      one "$T/f" | awk -v W="$w" '{ l = $0 " "; while (match(l, /plan(\047s)? block|block file|PLAN\.md|--plan[^a-zA-Z-]/)) { print W " names the plan: " substr(l, (RSTART > 40 ? RSTART - 40 : 1), 80); l = substr(l, RSTART + RLENGTH) } }'
      n=$(grep -c 'PLACING\.md' "$f" || :); case $w in vid-fix/SKILL.md) [ "$n" = 1 ] || echo "$w does not point to PLACING.md on one line" ;; *) [ "$n" = 0 ] || echo "$w points to PLACING.md itself, not to the door" ;; esac
    done; done
  s2=$(awk '/^\*\*Ticket mode/ { on = 1 } on && /^2\. / { p = 1 } p && /^3\. / { exit } p' "$1/vid-fix/SKILL.md" | tr '\n' ' ')
  case $s2 in *'**In GitHub auto, then, its place in the plan:** read `${CLAUDE_PLUGIN_ROOT}/skills/vid-plan/PLACING.md` and do what it says'*'Run the courts on it'*) ;; *) echo "the door's step 2 does not send to PLACING.md in GitHub auto, before its courts" ;; esac
  for k in vid-add vid-stage vid-design; do one "$1/$k/SKILL.md" | grep -qF "as the door's step 2 says" || echo "$k does not send to the door's step 2"; done
  one "$1/vid-incorporate/SKILL.md" | grep -qF "its place in the plan as that branch's step 2 says (in GitHub auto)" || echo "vid-incorporate does not send to the door's step 2"
  one "$1/vid-plan/PLACING.md" > "$T/p"
  while IFS= read -r l; do grep -qF -- "$l" "$T/p" || echo "PLACING.md does not say: $l"; done <<'L'
no plan block, no `--plan`, PLAN.md as HEAD holds it
the step each goes in, or a new step with its name, modules, lane and builds-on, and its `needs` line, so `sh checks/planner.sh check` passes
the open ticket never takes it, and the step's follow-up ticket carries it once the ticket merges
`<row> | moved: STAGE-<M> A-NNN` each
in a step of that stage, but one chosen at its end where its `door:` line says; a production- or staging-owed row a difference brings, in a step of the next stage
each row whose stage changed moved out of its step into a step of its new stage
a block only when a module a step names is renamed or gone
PLAN.md's standing lines when the change needs them, as a first stored entity needs its standing rehearsal
also when its lowest release moves
also when a block's examples change
`sh checks/land.sh draft …`
`design-work.sh draft …`
`sh checks/queue.sh ask decision …`
`sh checks/incorporate.sh work keep … --reached review`
A `provides` or `pin` flag among them means the draft lacks a contract's or a package's row
L
}
court "$S" > "$T/out"; [ ! -s "$T/out" ] || fail "$(cat "$T/out")"
[ "$(layers "$S" | grep -c '^Spec	')" -ge 10 ] || fail 'the table was not read: fewer than ten skills of the spec'
# plant <what is found> <file> <text added at its end>
plant() { rm -rf "$T/c"; mkdir "$T/c"; cp -R "$S/." "$T/c/"; mkdir -p "$(dirname "$T/c/$2")"; printf '\n%s\n' "$3" >> "$T/c/$2"; court "$T/c" > "$T/out"; grep -qF -- "$1" "$T/out" || fail "planted and not found: $1 ($2)"; }
plant 'vid-add/SKILL.md names the plan' vid-add/SKILL.md 'Write the plan
block in a file.'
plant 'vid-design/SKILL.md names the plan' vid-design/SKILL.md 'Then the draft, `--plan <file>`.'
plant 'vid-criteria/SKILL.md names the plan' vid-criteria/SKILL.md 'Its line in PLAN.md.'
plant 'vid-stage/SKILL.md points to PLACING.md itself' vid-stage/SKILL.md 'Read PLACING.md.'
plant 'vid-new has no layer' vid-new/SKILL.md '# new'
awk '{ print } /^\|---/ { print "| Spec | vid-gone |" }' "$S/LAYERS.md" > "$T/l"; cp "$T/l" "$T/c/LAYERS.md"
court "$T/c" > "$T/out"; grep -qF 'vid-gone is named twice, or is no skill' "$T/out" || fail 'a skill named that is not there is not found'
echo 'skill-layers: ok'
