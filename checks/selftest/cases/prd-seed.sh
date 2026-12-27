#!/bin/sh
# Purpose: selftest case — the person's words saved first (SPEC-ON-CODEX R5). `prd.sh --seed <file>` keeps them verbatim in SEED.md, its
# own `## ` headings and all, and begins PRD.md with its title and the Seed: line, which the court takes; again before the last approval the
# new words stand under the date and the hash is new; the same words again change nothing; after the last approval, over a PRD.md or a
# SEED.md it did not write, and with an empty file it refuses and changes nothing. The words survive the consolidation byte for byte.
# `--words` keeps a message in the git folder, private and out of every commit, and `--words --done` deletes it. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-known-good.md — the fixture it reads by name
set -eu
unset CODEX_THREAD_ID GIT_DIR GIT_INDEX_FILE 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "prd-seed: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P() { RC=0; sh "$CHECKS/prd.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sum() { { shasum -a 256 "$1" 2>/dev/null || sha256sum "$1"; } | cut -d' ' -f1; }
G=$CHECKS/selftest/fixtures/prd-known-good.md; mkdir "$T/toy"; cd "$T/toy"; git init -q
printf 'I want a job digest.\n\n## Background\n\n"Quoted", $HOME, back\\slash and `ticks`' > "$T/w1"
P --seed "$T/w1"; [ "$RC" = 0 ] || fail 'the first words are refused'
cmp -s "$T/w1" SEED.md || fail 'the words are not kept verbatim'
[ "$(cat PRD.md)" = "# toy — PRD
Seed: SEED.md (sha256 $(sum SEED.md))" ] || { cat PRD.md > "$T/out"; fail 'PRD.md is not its title and the Seed: line'; }
P PRD.md; [ "$RC" = 0 ] || fail 'the court refuses the beginning'
P PRD.md --seed "$T/w1"; cmp -s "$T/w1" SEED.md || fail 'the same words again are added again'
mkdir "$T/part"; ( cd "$T/part"; printf 'Yes: weekly.\nNo: not by mail\n' > "$T/m1"; echo 'by mail' > "$T/m2"; P --seed "$T/m1"; P --seed "$T/m2"; [ "$(tail -n 1 SEED.md)" = 'by mail' ]; P --seed "$T/m2"; [ "$(grep -cx 'by mail' SEED.md)" = 1 ] ) || fail 'new words that end an earlier line are lost, or the newest are added twice'
echo 'And weekly, too.' > "$T/w2"; P PRD.md --seed "$T/w2"; [ "$RC" = 0 ] || fail 'more words are refused'
{ cat "$T/w1"; printf '\n\n### %s\n\n' "$(date -u +%Y-%m-%d)"; cat "$T/w2"; } > "$T/want"; cmp -s "$T/want" SEED.md || { cat SEED.md > "$T/out"; fail 'the new words do not stand under the date'; }
grep -qx "Seed: SEED.md (sha256 $(sum SEED.md))" PRD.md || fail 'the hash is not renewed'
# the draft in that file, its seed the words of the known-good one, up to the last approval and through the consolidation
awk '/^## Seed$/ { s = 1; next } s && /^## / { exit } s' "$G" > "$T/w3"; P --seed "$T/w3"; [ "$RC" = 0 ] || fail 'the third words'; cat SEED.md > "$T/all"
{ sed -n 1p PRD.md; sed -n 2p PRD.md; echo; awk '/^## Seed$/ { s = 1; next } /^## / { s = 0; b = 1 } b && !s' "$G"; } > "$T/p"
sed '/^- .* — final — /d' "$T/p" > PRD.md; P PRD.md; [ "$RC" = 0 ] || fail 'the draft with the words beside it is refused'
cat "$T/p" > PRD.md
cksum PRD.md SEED.md > "$T/k"; echo 'Too late.' > "$T/w4"; P --seed "$T/w4"; [ "$RC" = 1 ] && grep -q 'ratified final' "$T/out" || fail 'words after the last approval are taken'
cksum PRD.md SEED.md | cmp -s - "$T/k" || fail 'the refusal changed a file'
sh "$CHECKS/prd-consolidate.sh" > "$T/out" 2>&1 || fail 'the consolidation refuses'; cmp -s "$T/all" SEED.md || fail 'the words did not survive the consolidation byte for byte'
grep -qx "Seed: SEED.md (sha256 $(sum SEED.md))" PRD.md || fail 'the consolidated file does not point at the words'
# files it did not write
for f in PRD.md SEED.md; do mkdir -p "$T/x$f"; cd "$T/x$f"; echo 'theirs' > "$f"; P --seed "$T/w1"; [ "$RC" = 1 ] && [ "$(cat "$f")" = theirs ] && [ "$(ls | wc -l | tr -d ' ')" = 1 ] || fail "a $f of another hand is written over"; done
mkdir "$T/e"; cd "$T/e"; : > "$T/none"; P --seed "$T/none"; [ "$RC" = 1 ] && [ -z "$(ls)" ] || fail 'no words are taken for words'
P --seed; [ "$RC" = 1 ] || fail 'a call with no file'
# the words of a message
P --words "$T/w2"; [ "$RC" = 1 ] || fail 'words with no git folder are taken'
cd "$T/toy"; P --words "$T/w1"; P --words "$T/w2"; [ "$RC" = 0 ] && [ "$(grep -c '^said ' .git/vid-words)" = 2 ] && grep -q 'And weekly, too' .git/vid-words && ! git status --short | grep -q vid-words || fail 'the messages are not kept in the git folder'
case $(ls -l .git/vid-words) in -rw-------*) ;; *) fail 'others can read the messages' ;; esac
P --words --done; [ "$RC" = 0 ] && [ ! -e .git/vid-words ] || fail 'the messages are not deleted'
echo 'prd-seed: ok'
