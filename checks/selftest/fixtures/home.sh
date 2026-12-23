# Purpose: selftest fixture — the spec's home on GitHub (docs/specs/SPEC-ON-GITHUB-1-SPEC.md). Sourced after planner-toy.sh, tickets.sh,
# manual.sh and records.sh (Env: CHECKS, T).
# hm_checks: where checks/github.sh has no `in-charge` of its own, CHECKS set to a copy whose github.sh has a stand-in that writes R6's lines
#   (--first, --take, an open .vid/home-claim put under the new line); else CHECKS as it is
# hm_project <dir> [<auto|manual> [<separate|one> [<approved|not>]]]: records.sh's project there, entered, its records in owner/shop-state,
#   the lock taken by session s1 and its records saved once, no home named. HOM the home's name; STR the state repository's
# hm_home: the home named, made and saved to; hm_edit <words>: a commit of PRD.md; hm_ref <vid ref> <words>: a commit only that ref holds, on top of the one there
# hm_h [<branch>]: the home's branch's commit, main when none is named; hm_ls [<owner/name>]: every branch there, one a line, `<commit> <name>`
# hm_calls: how many calls and pushes named the home since hm_zero (each act there reads its address first)
# hm_no <owner/name>: that repository refuses every push from now; hm_yes: takes them again
# hm_git: a git on PATH that runs $T/onpush <k> before the k-th push with --atomic it makes, counted from hm_zero, and $T/onls, once, before an ls-remote
# as <login> <command…>: the command signed in to GitHub as that login
HOM=owner/shop-vid-home; STR=owner/shop-state
hm_checks() { ! grep -q '^  in-charge)' "$CHECKS/github.sh" || return 0; mkdir "$T/ck"; cp "$CHECKS"/*.* "$T/ck/"; cp -R "$CHECKS/lib" "$CHECKS/hooks" "$T/ck/"; mkdir "$T/ck/selftest"; cp -R "$CHECKS/selftest/fixtures" "$T/ck/selftest/"
  cat > "$T/arm" <<'ARM'
  in-charge) IM=$(auth; ghme) || exit 1; IF=.vid/tw/in-charge; mkdir -p .vid/tw; touch "$IF"; IN="in-charge $IM since=$(now) by=$IM words=\"${2:--}\""
    [ ! -f .vid/home-claim ] || grep '^in-charge ' .vid/home-claim | while IFS= read -r l; do grep -qF "$l " "$IF" || echo "$l words=\"-\"" >> "$IF"; done
    case ${1:-} in --first) [ -s "$IF" ] || echo "$IN" >> "$IF" ;; --take) echo "$IN" >> "$IF" ;; esac; echo "me $IM"; exit 0 ;;

ARM
  awk -v A="$T/arm" '/^  state-move\)/ { while ((getline l < A) > 0) print l } { print }' "$CHECKS/github.sh" > "$T/ck/github.sh"; CHECKS=$T/ck; export CHECKS; }
hm_project() { rr_project "$1" "${4:-approved}"; echo "state-repo: $STR" >> .vid/tw/settings; echo "state-repo $STR exists at=2026-11-03T11:00:00Z" >> .vid/tw/log; gh repo create "$STR" --private > /dev/null
  [ "${2:-auto}" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
  [ "${3:-separate}" = separate ] || { sed 's/^layout: .*/layout: one/' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; }
  G lock-take s1; [ "$RC" = 0 ] && G state-save && [ "$RC" = 0 ] || fail 'the toy could not save'; }
hm_name() { RC=0; sh "$CHECKS/planner.sh" setup spec-home "${1:-$HOM}" --words 'yes, there' > "$T/out" 2>&1 || RC=$?; }
hm_home() { hm_name; [ "$RC" = 0 ] || fail 'the home could not be named'; G home-setup; [ "$RC" = 0 ] || fail 'the home could not be made'; G state-save; [ "$RC" = 0 ] || fail 'the first save to the home failed'; }
hm_edit() { echo "$1" >> PRD.md; git -c core.hooksPath=/dev/null commit -qam "$1"; }
hm_ref() { git update-ref "refs/vid/$1" "$(git commit-tree 'HEAD^{tree}' -p "$(git rev-parse -q --verify "refs/vid/$1" || git rev-parse HEAD)" -m "$2")"; }
hm_h() { rr_head "$HOM" "${1:-main}"; }
hm_ls() { git --git-dir="$(rr_at "${1:-$HOM}")" for-each-ref --format='%(objectname) %(refname:lstrip=2)' refs/heads/; }
hm_zero() { : > "$T/gh/log"; : > "$T/gh/writes"; rm -f "$T/atomic.n"; }
hm_calls() { cat "$T/gh/log" "$T/gh/writes" | grep -c "$HOM" || :; }
hm_no() { printf '#!/bin/sh\necho "GH013: a rule protects this repository" >&2\nexit 1\n' > "$(rr_at "$1")/hooks/pre-receive"; chmod +x "$(rr_at "$1")/hooks/pre-receive"; }
hm_yes() { rm -f "$(rr_at "$1")/hooks/pre-receive"; }
hm_git() { _rg=$(command -v git); mkdir -p "$T/hmbin"; cat > "$T/hmbin/git" <<EOF
#!/bin/sh
case " \$* " in *' push '*' --atomic '*) n=\$((\$(cat "$T/atomic.n" 2>/dev/null || echo 0) + 1)); echo \$n > "$T/atomic.n"; [ ! -f "$T/onpush" ] || PATH="$(dirname "$_rg"):\$PATH" sh "$T/onpush" \$n > "$T/onpush.out" 2>&1 ;;
  *' ls-remote '*) [ ! -f "$T/onls" ] || { mv "$T/onls" "$T/onls.run"; PATH="$(dirname "$_rg"):\$PATH" sh "$T/onls.run" > "$T/onls.out" 2>&1; } ;; esac
exec "$_rg" "\$@"
EOF
  chmod +x "$T/hmbin/git"; PATH="$T/hmbin:$PATH"; export PATH; }
as() { _as=$1; shift; FAKE_GH_LOGIN=$_as; export FAKE_GH_LOGIN; "$@"; unset FAKE_GH_LOGIN; }
