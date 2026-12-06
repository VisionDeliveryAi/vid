#!/bin/sh
# Purpose: selftest case — the design's records are saved with ViD's records and come back as they were. On the writer's toy:
# .vid/design/ (the canvas line, the conversation line, a round folder and the work copy, a name with a space among them) and an
# open delta's folder, .vid/design-delta/<name>/ (its brief and its pack); state-save, then state-restore in an empty folder: both
# folders byte for byte. Then that folder saves newer design records, and the first, holding design and delta records not saved,
# restores: .vid/replaced/<time>/ keeps both its folders byte for byte, and the live ones are the newer saved ones. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "state-save-design: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
mkdir -p .vid/design/rounds/2 ".vid/design/work/design/screens" .vid/design-delta/settings-page/pack
printf 'https://canvas.example.invalid/c/123\n' > .vid/design/canvas
printf 'session D1\n' > .vid/design/conversation
printf 'request 1\nRedraw the empty inbox.\n' > .vid/design/rounds/2/request
printf '<section data-screen="inbox">x</section>\n' > ".vid/design/work/design/screens/the inbox.html"
printf '# Delta brief\nThe settings page.\n' > .vid/design-delta/settings-page/DESIGN-DELTA-BRIEF.md
printf '{"screens":["settings"]}\n' > .vid/design-delta/settings-page/pack/index.json
cp -R .vid/design "$T/d"; cp -R .vid/design-delta "$T/dd"
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'
mkdir "$T/new"; mv "$T/toy" "$T/toy.off"; cd "$T/new"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'state-restore failed'
diff -r "$T/d" .vid/design > "$T/out" 2>&1 || fail '.vid/design/ did not come back as it was saved'
diff -r "$T/dd" .vid/design-delta > "$T/out" 2>&1 || fail ".vid/design-delta/ did not come back as it was saved"
# newer design records saved from here; the first folder, with design and delta records not saved, restores
printf 'session D2\n' >> .vid/design/conversation; printf 'The settings page, redrawn.\n' > .vid/design-delta/settings-page/notes
sh "$GS" state-save > "$T/out" 2>&1 || fail 'the newer save failed'; cp -R .vid/design "$T/n"; cp -R .vid/design-delta "$T/nd"
mv "$T/toy.off" "$T/toy"; cd "$T/toy"; printf 'request 2\nDrawn here, not saved.\n' > .vid/design/rounds/2/request
printf '{"unsaved":true}\n' > .vid/design-delta/settings-page/pack/local.json; cp -R .vid/design "$T/o"; cp -R .vid/design-delta "$T/od"
sh "$GS" state-restore > "$T/out" 2>&1 || fail 'the restore over design records not saved failed'
K=$(sed -n "s|^ViD github: this folder's records before the restore are kept in \(\.vid/replaced/[^ ]*\) (records not saved from here are there)$|\1|p" "$T/out")
[ -n "$K" ] && diff -r "$T/o" "$K/design" > "$T/out" 2>&1 && diff -r "$T/od" "$K/design-delta" > "$T/out" 2>&1 || fail "the restore did not keep this folder's design records, byte for byte, in ${K:-.vid/replaced/}"
diff -r "$T/n" .vid/design > "$T/out" 2>&1 && diff -r "$T/nd" .vid/design-delta > "$T/out" 2>&1 || fail 'the restore did not put the newer saved design records in'
exit 0
