#!/bin/sh
# Purpose: bring a project's checks/ up to this plugin's, the one refresh of ticket mode and of local mode (v0.26.10.26.7,
# R1, W-1). Run as the plugin's own copy, sh "${CLAUDE_PLUGIN_ROOT}/checks/refresh.sh", from the project's top level. The project's checks/ is
# current when every file of this plugin's checks/ that a project carries is in it, byte for byte, and none of ViD's own cases
# is: a project carries the plugin's checks/ less ViD's own cases, every file of selftest/cases/ that selftest/shipped names
# (call-cost §6.1); files the project adds (its generated cases) are never compared, kept and never removed. ViD's own cases are
# also those an older ViD published and a later one removed, the names selftest/retired lists (0.26.12.10.1): one is ViD's when
# its bytes in HEAD or the working tree are a form that list names, or the project's history at that path, back to its last
# deletion, holds one (a ViD case the project edited: listed, and removed at the yes); else it is the project's own, kept. The records version
# is not read: it stood still through changes that left an old
# checks/ refusing options the skills now pass. Prints `refresh: current` and exits 0, or, when not current, `stale <path>`
# a line, then a `carried <n> of ViD's own cases …` line when the project holds any and a `retired <n> …` line naming the removed ones it holds, then local-changes.sh's list of the local
# edits a copy overwrites. With none listed, or with --yes (the owner's yes
# to that list), it copies the plugin's checks/ less ViD's own cases over ./checks/, removes ViD's own cases from
# ./checks/selftest/cases/, and commits checks/ alone, VID_ROLE=fix, the subject
# `Refresh checks/ to VID <version>` (the form local-changes.sh counts from), and prints `refresh: refreshed <version> <sha>`.
# Exit 3, `refresh: waits for the owner's yes`, when edits are listed and --yes is not given; 2 outside a repository; 4 when the
# commit is refused: checks/ is put back as it was, and current is read against HEAD's checks/, so no later run is fooled.
# BL-B6 (B-22): current means both copies — each file of the plugin's checks/ matches the project's committed copy and its
# working-tree copy (what a verb runs), so a file that differs in the working tree alone is stale and a refresh puts it back.
# The commit checks (checks/hooks/) are current only as programs, in HEAD and on disk: git passes over one held as a plain file, as a
# project made where git keeps no program mark (core.fileMode false) holds them; the refresh's commit marks them, wherever it runs.
# --check, the read-only form local mode's develop, fix and deploy run after their floor check: `refresh: current` and exit
# 0, or the `stale <path>` lines and a last line saying the project's checks/ differs from the installed plugin's, exit 5;
# it copies, stages and commits nothing.
# A newer checks/ (SELF-UPDATE R8): when the project's checks/ came from a newer ViD (the version in its last `Refresh checks/ to VID <v>` commit, or its
# records-version, above this plugin's), the line `newer checks/ from <v>: this conversation runs <own>` is one more thing that waits for the yes, exit 3;
# --check prints it too, and --newer prints it alone, or nothing, exit 0
# Usage: sh refresh.sh [--yes | --check | --newer]
# serves: both (0.26.10.28.4, M9; BL-B6: local mode's --check)
set -eu
case $0 in */*) HERE=${0%/*} ;; *) HERE=. ;; esac; HERE=$(cd "$HERE" && pwd)   # no dirname: the process starts stay a constant (call-cost §6.2)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
YES=no; CHK=no; case "${1:-}" in --yes) YES=yes ;; --check) CHK=yes ;; esac; [ "${1:-}" = --newer ] && NWO=1 || NWO=
TOP=$(git rev-parse --show-toplevel 2>/dev/null) || { git rev-parse --git-dir > /dev/null 2>&1 || { echo 'ViD refresh: not inside a repository' >&2; exit 2; }; TOP=.; }
cd "$TOP"
[ "$(cd checks 2>/dev/null && pwd -P || true)" != "$(cd "$HERE" && pwd -P)" ] || { [ -n "$NWO" ] || echo 'refresh: current'; exit 0; }
# own: this plugin's version, V, and its records number, VR, read only once they are needed. newer: R8's line, when the project's checks/ came from a newer ViD
own() { V=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$HERE/../.claude-plugin/plugin.json" 2>/dev/null | head -n 1); VR=$(sed -n 's/^records: //p' "$HERE/records-version" | head -n 1)
  [ -n "$V" ] || V="records $VR"; }
newer() { _v=$(git log -n 1 --format=%s --grep='^Refresh checks/ to VID [0-9]' 2>/dev/null | sed 's/^Refresh checks\/ to VID //') || _v=''; _r=$(sed -n 's/^records: //p' checks/records-version 2>/dev/null | head -n 1)
  case $V in records*) _v='' ;; esac
  if [ -n "$_v" ] && vgt "$_v" "$V"; then echo "newer checks/ from $_v: this conversation runs $V"; elif [ -n "$_r" ] && vgt "$_r" "$VR"; then echo "newer checks/ from a ViD of records $_r: this conversation runs $V, records $VR"; fi; }
[ -z "$NWO" ] || { own; newer; exit 0; }
# §6.1 (the owner's answer to §13 Q1): SH reads the names selftest/shipped lists; own(r) is true for ViD's own cases, the files
# of selftest/cases/ it names, and pl(r), a file a project carries, for every other. The runner, the shipped list and the
# fixtures are carried.
# The paths reach awk through its environment, never -v (which reads a backslash in a folder's name as an escape): VH the
# plugin's folder, VS its shipped list, VT its retired list (rt(r): a case of a name it lists; N[name " " id]: a form it lists). ok(f) is true for a file awk can open and read (one the old rule's cmp could read).
SH='BEGIN { h = ENVIRON["VH"]; s = ENVIRON["VS"]; while ((getline x < s) > 0) if (x != "" && x !~ /^#/) S[x] = 1; close(s)
    t = ENVIRON["VT"]; while ((getline x < t) > 0) if (x != "" && x !~ /^#/) { N[x] = 1; sub(/ .*/, "", x); T[x] = 1 } close(t) }
  function rt(r) { return substr(r, 1, 15) == "selftest/cases/" && (substr(r, 16) in T) && !(substr(r, 16) in S) }
  function ok(f,   x, r) { r = (getline x < f); close(f); return r >= 0 }'
PL='function own(r) { return substr(r, 1, 15) == "selftest/cases/" && (substr(r, 16) in S) } function pl(r) { return !own(r) }'
# §6.2: current in a fixed number of processes, whatever the file count, with BL-B6's rule unchanged: each file the project
# carries matches the project's committed copy (HEAD's blob) and its working-tree copy, by content id (equal bytes are an equal
# id, so the answer is the per-file rule's, file for file; the index is never read, so an index-only difference stays current).
# One find lists the plugin's files and the project's checks/, following links as cmp did; one awk picks the plugin's carried
# files and those the working tree holds, each readable, and one git hash-object gives both their ids, the plugin's first; one
# git ls-tree gives HEAD's; one awk joins them, picking the same files again: stale when the id is not HEAD's blob for that
# path, or not the working-tree copy's, or the path is missing or unreadable in either. ViD's own cases in the project, in HEAD
# or the working tree, are one `carried` line; the refresh removes them at every run, so a copy an older ViD or a hand made
# goes too.
FL=$(find -L "$HERE" checks \( -type f -o -type l \) 2>/dev/null || :)   # -L: a link still a link leads nowhere, listed unreadable
# git reads the plugin's paths from its input, where no shell turns a Git for Windows path (/c/…) into one it opens (C:/…):
# VW is the plugin's folder as that git reads it (pwd -W, a builtin there; elsewhere it fails and VW is HERE)
VW=$(cd "$HERE" && pwd -W 2>/dev/null) || VW=$HERE; [ -n "$VW" ] || VW=$HERE
VH=$HERE/; VW=$VW/; VS=$HERE/selftest/shipped; VT=$HERE/selftest/retired; export VH VW VS VT
ID=$(printf '%s\n' "$FL" | awk "$SH $PL"'
  index($0, h) == 1 { r = substr($0, length(h) + 1); if (pl(r) && ok(h r)) { P[++n] = r; print ENVIRON["VW"] r } next }
  substr($0, 1, 7) == "checks/" { r = substr($0, 8); W[r] = 1; if (rt(r)) Q[++q] = r }
  END { for (i = 1; i <= n; i++) if ((P[i] in W) && ok("checks/" P[i])) print "checks/" P[i]
    for (i = 1; i <= q; i++) if (ok("checks/" Q[i])) print "checks/" Q[i] }' | git hash-object --no-filters --stdin-paths 2>/dev/null || :)
HT=$(git -c core.quotePath=false ls-tree -r HEAD -- checks/ 2>/dev/null || :)
NX=''; for x in checks/hooks/*; do [ ! -f "$x" ] || [ -x "$x" ] || NX="$NX ${x#checks/} "; done; export NX   # those not programs on disk
ST=$(printf '%s\n' "$FL" '@@ids' "$ID" '@@head' "$HT" | awk "$SH $PL"'
  $0 == "" { next } $0 == "@@ids" { z = 1; next } $0 == "@@head" { z = 2; next }
  z == 0 { if (index($0, h) == 1) { r = substr($0, length(h) + 1); if (pl(r)) { P[++n] = r; R[r] = ok(h r) } }
    else if (substr($0, 1, 7) == "checks/") { r = substr($0, 8); W[r] = 1; if (own(r)) C[r] = 1; if (rt(r)) { Q[++q] = r; G[r] = 1 } } next }
  z == 1 { I[++k] = $0; next }
  { t = index($0, "\t"); if (!t) next; split(substr($0, 1, t - 1), a, " "); r = substr($0, t + 8); B[r] = a[3]; if (r ~ /^hooks\// && a[1] != "100755") X[r] = 1; if (own(r)) C[r] = 1; if (rt(r)) G[r] = 1 }
  END { for (i = 1; i <= n; i++) if (R[P[i]]) D[P[i]] = I[++m]
    for (i = 1; i <= n; i++) if (R[P[i]] && (P[i] in W) && ok("checks/" P[i])) E[P[i]] = I[++m]
    for (i = 1; i <= q; i++) if (ok("checks/" Q[i])) F[Q[i]] = I[++m]
    for (r in G) { x = substr(r, 16); print (((x " " B[r]) in N) || ((x " " F[r]) in N) ? "gone " : "ask ") x }
    for (i = 1; i <= n; i++) { r = P[i]; if (!(r in D) || D[r] == "" || !(r in B) || B[r] != D[r] || !(r in E) || E[r] != D[r] || (r in X) || index(ENVIRON["NX"], " " r " ")) print "stale " r }
    for (r in C) c++; if (c) print "carried " c " of ViD'"'"'s own cases in checks/selftest/cases/, which the plugin keeps: the refresh removes them" }')
# 0.26.12.10.1: of the names the retired list holds, `gone <name>` is ViD's by its bytes; `ask <name>` is ViD's only when the
# project's history holds a listed form there (newest first, up to the path's last deletion; before or after a change, since a form
# a merge brought in is no change of its own), and is then an edited one
NL='
'
RT=''; ED=''
case "$NL$ST" in *"$NL"gone\ *|*"$NL"ask\ *)
  RT=$(printf '%s\n' "$ST" | sed -n 's/^gone //p'); AK=$(printf '%s\n' "$ST" | sed -n 's|^ask |checks/selftest/cases/|p')
  ST=$(printf '%s\n' "$ST" | grep -v -E '^(gone|ask) ' || :)
  [ -z "$AK" ] || ED=$(printf '%s\n' "$AK" | tr '\n' '\0' | xargs -0 git log --format= --raw --no-abbrev --no-renames HEAD -- 2>/dev/null | awk "$SH"'
    { t = index($0, "\t"); split(substr($0, 1, t - 1), a, " "); x = substr($0, t + 23); if (x in Z) next; if (a[5] == "D") Z[x] = 1; else if (((x " " a[4]) in N) || ((x " " a[3]) in N)) { Z[x] = 1; print x } }' || :)
  RT=$(printf '%s\n' "$RT" "$ED" | grep . | LC_ALL=C sort || :)
  [ -z "$RT" ] || ST="${ST:+$ST$NL}retired $(printf '%s\n' "$RT" | grep -c .) case(s) ViD published and has since removed, in checks/selftest/cases/: $(printf '%s\n' "$RT" | tr '\n' ' ')— the refresh removes them" ;;
esac
[ -n "$ST" ] || { echo 'refresh: current'; exit 0; }
printf '%s\n' "$ST" | LC_ALL=C sort -k1,1r -k2
own; NW=$(newer); [ -z "$NW" ] || echo "$NW"
if [ "$CHK" = yes ]; then echo "refresh: the project's checks/ differs from the installed plugin's ($V) — the files above; nothing changed"; exit 5; fi
LC=$(sh "$HERE/local-changes.sh")
printf '%s\n' "$LC"
N=$(printf '%s\n' "$LC" | grep -c -E '^(commit|uncommitted) ' || true)
# an edited one whose edit is older than the last refresh is in no line of local-changes.sh's: listed here
[ -z "$ED" ] || { printf '%s\n' "$ED" | sed 's|^|edited checks/selftest/cases/|'; N=$((N + $(printf '%s\n' "$ED" | grep -c .))); }
if [ -n "$NW" ] && [ "$YES" != yes ]; then echo "refresh: waits for the owner's yes — $NW$([ "$N" = 0 ] || echo "; and $N local change(s) under checks/ listed above are overwritten")"; exit 3; fi
if [ "$N" -gt 0 ] && [ "$YES" != yes ]; then echo "refresh: waits for the owner's yes — $N local change(s) under checks/ listed above are overwritten"; exit 3; fi
# a commit made in the middle of a merge ends it, and here without what it brought in: git's own refusal, `git commit -- checks`, before a file changes
for x in MERGE_HEAD CHERRY_PICK_HEAD; do ! git rev-parse -q --verify "$x" > /dev/null 2>&1 || { echo "refresh: a merge or a cherry-pick is not finished in this folder: finish it or undo it, then refresh again; nothing is changed"; exit 4; }; done
BK=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$BK"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "refresh.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; [ ! -d checks ] || cp -Rp checks "$BK/checks"   # the tree as it was, for a refused commit
mkdir -p checks
# §6.1: the plugin's files less ViD's own cases, copied by name; then ViD's own cases the working tree holds, removed, the retired ones with them
printf '%s\n' "$FL" | VR=$BK/rm awk "$SH $PL"'
  index($0, h) == 1 { r = substr($0, length(h) + 1); if (pl(r)) print r; next }
  substr($0, 1, 7) == "checks/" && own(substr($0, 8)) { print > ENVIRON["VR"] }' > "$BK/copy"
( cd "$HERE" && tar cf - -T "$BK/copy" ) | ( cd checks && tar xf - )
[ -z "$RT" ] || printf '%s\n' "$RT" | sed 's|^|checks/selftest/cases/|' >> "$BK/rm"
[ ! -s "$BK/rm" ] || xargs rm -f -- < "$BK/rm"
# stg: checks/ into the index, the commit checks as programs: where core.fileMode is false, git add keeps what it held before
stg() { git add -A -- checks && { [ ! -d checks/hooks ] || git ls-files -z -- checks/hooks | xargs -0 git update-index --chmod=+x --; }; }
chmod +x checks/hooks/* 2>/dev/null || :
stg
git diff --cached --quiet -- checks && { echo 'refresh: current'; exit 0; }
# checks/ alone, whatever else is staged: from HEAD in an index of its own (`git commit -- checks` would read the marks again and lose them)
# the commit template the courts read (8.3, 8.1b): REQs:, Decisions:, Seams:; refused, the copy is unstaged
if ! ( GIT_INDEX_FILE=$BK/index; export GIT_INDEX_FILE; if git rev-parse -q --verify HEAD > /dev/null; then git read-tree HEAD; else git read-tree --empty; fi && stg &&
  VID_ROLE=fix git commit -q -m "Refresh checks/ to VID $V" -m "REQs: none
Decisions: none — checks/ copied from the plugin (checks/refresh.sh)
Seams: none" ); then git reset -q -- checks; rm -rf checks; [ ! -d "$BK/checks" ] || cp -Rp "$BK/checks" checks; echo "refresh: the commit was refused (above): checks/ is put back as it was, and nothing is committed"; exit 4; fi
echo "refresh: refreshed $V $(git rev-parse --short HEAD)"
exit
