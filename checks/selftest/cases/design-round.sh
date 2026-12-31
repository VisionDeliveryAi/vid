#!/bin/sh
# Purpose: selftest case — the design round in the skills' words. A text check, like passes.sh, gated on ViD's own skills
# beside checks/ (a project keeps no copy of them, so there it proves nothing). Convicts when vid-design still asks who
# makes the design or names that sitting; when it lacks the `draw` entry (its first act the conversation's sign), lets
# ViD's conversation draw, or lets the design conversation write a spec file, commit or rule a line; when "The round"
# lacks the canvas link's record, the start from the law, words as the only request, the contract checked before "done",
# "done" starting reconcile, reconcile deleting what the canvas no longer has, the amendment brief in commit B, every
# line to the owner's sitting, or the design changes sent back as a numbered request with the contract restated; when
# the round files (request, reply) or the hand-over are missing; when the canvas names rename a design/ file or lack the
# mapping; when the gate is not run from disk before the owner is told, or a failed gate stops the round; when the
# ticket-mode round does not keep its work copy and draft as a full round; when vid-init's hint, the help card or the
# README still name the owner's own tool as the way; when vid-add lacks the round inside the add, or lets it draft on its
# own in ticket mode; when vid-replan tells of the screens a spec change moves under only at the apply, after the owner's
# yes, not with the proposal, or vid-design's list still says the apply; when vid-design's capability ledger lacks the
# two results of the build (the canvas and the disk draw the same; two conversations pass a request and a reply by
# messages). Env: CHECKS.
# selftest-reads: the files skills/vid-replan/SKILL.md, skills/vid-design/SKILL.md, skills/vid-help/SKILL.md, README.md — the skill texts and the document it reads by name
set -eu
S="$CHECKS/../skills"; D="$S/vid-design/SKILL.md"; I="$S/vid-init/SKILL.md"; A="$S/vid-add/SKILL.md"; H="$S/vid-help/SKILL.md"
M="$CHECKS/../README.md"; P="$S/vid-replan/SKILL.md"
for f in "$D" "$I" "$A" "$H" "$M" "$P"; do [ -f "$f" ] || { echo "needs $f (ViD's own layout)"; exit 77; }; done
fail() { echo "design-round: $*" >&2; exit 1; }
flat() { tr '\n' ' ' < "$1" | tr -s ' '; }
J=$(flat "$D")
has() { printf '%s\n' "$J" | grep -qF -- "$1" || fail "vid-design lacks: $1"; }
not() { printf '%s\n' "$J" | grep -qF -- "$1" && fail "vid-design still says: $1"; :; }
# no question of who makes the design
not 'Who makes the design'; not 'design-who'; not '## 2. The owner authors'; not '### Gated alternates'; not '§1b'
not 'route to the default flow'
# the two conversations
has '## 2. The round'
has '`/vid:vid-design draw`'
has 'Its first act is `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" conversation`'
has "ViD's conversation draws nothing and rules no line"
has 'reads the spec files and writes none of them'
has 'makes no commit, rules no line'
# the round's steps
has '`.vid/design/canvas`'
has '**The canvas starts from the law.**'
has 'carry on from the canvas, or start again from the ratified design'
has '**Each request is words, in the design conversation.**'
has 'sh checks/design-join.sh <scratch>/DESIGN-BRIEF.md .vid/design/draft'
has 'What the owner asked for is never undone to please the court'
has '**"Done" starts reconcile.**'
has 'an artboard that was on the canvas and is gone from it is deleted from design/'
has '`DESIGN-AMENDMENT-BRIEF.md` lands in commit B'
has "Every line of the consistency pass goes to the owner's sitting"
has "becomes ViD's next request"
has 'numbered, one item per ruled line'
has 'the return contract restated word for word'
# the round files and the hand-over
has '`.vid/design/rounds/<n>/request.md`'
has '`.vid/design/rounds/<n>/reply.md`'
has '`reconcile` for ViD, `redraw` for the design, and names no window or button'
has 'they go into no commit and no export'
# the canvas names and what travels
has '`P03.dc.html`'
has 'No file of design/ is renamed'
has 'each space made `-`'
has 'Only artboards travel.**'
has 'No uploads.**'
# the gate, from disk; a failed gate does not stop the round
has 'run on the file itself, from disk'
has 'before the owner is told about that drawing'
has 'the round still runs'
has 'has not been seen'
# ticket mode: the work copy, the chat, the full round's draft
has 'sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" start'
has 'sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" draft --why "/vid design round:'
has 'or, in ticket mode, an item of the chat question that stands for that sitting'
# the notice when the spec moves runs with a re-plan's proposal, before the owner's yes, never at its apply
has "a re-plan's proposal, before the owner's yes"
not "a re-plan's apply"
G=$(awk '/^## GitHub manual/ { on = 1 } on && /^\*\*The apply,\*\*/ { exit } on' "$P" | tr '\n' ' ' | tr -s ' ')
printf '%s\n' "$G" | grep -qF 'checks/design-follows.sh" --base' || fail "vid-replan's proposal does not run design-follows.sh"
printf '%s\n' "$G" | grep -qF "before the owner's yes" || fail "vid-replan's proposal does not tell of the screens before the owner's yes"
awk '/^\*\*The apply,\*\*/ { on = 1 } on && /^## / { exit } on' "$P" | grep -qF 'design-follows' && fail "vid-replan still tells of the screens only at the apply"
# the capability ledger: the build's two results
has 'drew the same on the canvas, seen by the owner, and from disk with no runtime (2026-12-05)'
has 'passed a request and a reply by messages, both ways, twice (2026-12-05)'
# the words outside vid-design
sed -n '3p' "$D" | grep -qF '/vid:vid-design draw' || fail "vid-design's description lacks the draw entry"
sed -n '3p' "$D" | grep -qiE 'who makes the design|own tool' && fail "vid-design's description still asks who makes the design"
K=$(flat "$I")
printf '%s\n' "$K" | grep -qF 'in your own tool' && fail "vid-init's hint still offers the owner's own tool"
printf '%s\n' "$K" | grep -qF 'While the owner designs in their own tool' && fail 'vid-init still waits while the owner designs in their own tool'
printf '%s\n' "$K" | grep -qF 'the design conversation, opened as vid-design §2 says, draws on a canvas' || fail "vid-init's hint does not say the design conversation draws"
printf '%s\n' "$K" | grep -qF '**While the design round runs,**' || fail 'vid-init lacks "While the design round runs"'
grep -F '/vid:vid-design**' "$H" | grep -qiE 'own tool|who makes the design' && fail 'the help card still names the owner'"'"'s own tool'
grep -F '/vid:vid-design**' "$H" | grep -qF '/vid:vid-design draw' || fail 'the help card lacks the draw entry'
R=$(awk '/^- \*\*vid-design\*\*/ { on = 1 } on && /^- \*\*vid-develop\*\*/ { exit } on' "$M" | tr '\n' ' ' | tr -s ' ')
[ -n "$R" ] || fail "the README has no vid-design bullet"
printf '%s\n' "$R" | grep -qiE 'any tool|own tool' && fail "the README still names the owner's own tool as the way"
printf '%s\n' "$R" | grep -qF '/vid:vid-design draw' || fail "the README's vid-design bullet lacks the draw entry"
# vid-add: the round inside the add, no draft of its own in ticket mode
B=$(flat "$A")
printf '%s\n' "$B" | grep -qF "the round runs inside the add" || fail 'vid-add lacks the round inside the add'
printf '%s\n' "$B" | grep -qF 'makes no draft of its own' || fail "vid-add lets the add's round draft on its own"
printf '%s\n' "$B" | grep -qF 'sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" draft --why "/vid add:' || fail "vid-add's ticket-mode round does not join the add's draft"
exit 0
