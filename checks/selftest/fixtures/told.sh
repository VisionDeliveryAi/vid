# Purpose: selftest fixture — a post to the dev side comes after the save of the spec it tells of (SPEC-ON-GITHUB R5). Sourced after
# tw-toy.sh, in its toy (Env: CHECKS, T).
# ts_checks: where checks/github.sh has no `home-save` of its own, CHECKS set to a copy whose github.sh has a stand-in for it: refused while
#   $T/nosave is there, else HEAD kept in $T/saved; else CHECKS as it is, and the real one is used
# ts_home: the project given a home, HOM, in use, its records in STR, saved once. From here each comment on an issue is a line of $T/posted, `<n> yes`
#   when the spec's HEAD was saved at that moment, else `<n> no`; ts_spec <bare repository>: each push there the same, `push yes|no`
# ts_no: every save refused from now; ts_yes: taken again. ts_saves: how many were taken
HOM=owner/shop-vid-home; STR=owner/shop-state
ts_checks() { ! grep -q '^  home-save)' "$CHECKS/github.sh" || { TS=real; return 0; }; TS=stand-in; cp -R "$CHECKS" "$T/ck"
  cat > "$T/arm" <<ARM
  home-save) [ -n "\$(twkey spec-home)" ] || exit 0; [ ! -f "$T/nosave" ] || gref "the records could not be pushed to $STR"
    [ "\$(cat "$T/saved" 2>/dev/null)" = "\$(git rev-parse HEAD)" ] || { git rev-parse HEAD > "$T/saved"; echo x >> "$T/saves"; echo "ViD github: the records saved to $STR"; }; exit 0 ;;

ARM
  awk -v A="$T/arm" '/^  state-save\)/ { while ((getline l < A) > 0) print l } { print }' "$CHECKS/github.sh" > "$T/ck/github.sh"; CHECKS=$T/ck; export CHECKS; }
ts_at() { printf '%s\n' "$T/gh/repos/$(printf %s "$1" | tr / %)/remote.git"; }
ts_run() { sh "$CHECKS/github.sh" "$@" > "$T/ts" 2>&1 || { cat "$T/ts" >&2; fail "the toy: github.sh $1 failed"; }; }
ts_home() { TS_P=$(pwd); : > "$T/posted"; grep -v '^state-repo:' .vid/tw/settings > "$T/ts1"; { cat "$T/ts1"; echo "state-repo: $STR"; echo "spec-home: $HOM"; } > .vid/tw/settings
  if [ "$TS" = real ]; then echo "state-repo $STR exists at=2026-11-03T11:00:00Z" >> .vid/tw/log; gh repo create "$STR" --private > /dev/null; ts_run lock-take s1; ts_run home-setup; ts_run state-save
    printf '#!/bin/sh\ncd "%s"; unset $(git rev-parse --local-env-vars) GIT_QUARANTINE_PATH; h=$(git rev-parse HEAD)\n[ "$(git --git-dir="%s" show vid-state/records:home.head | head -n 1)" = "$h" ] && [ "$(git --git-dir="%s" rev-parse main)" = "$h" ] && echo yes || echo no\n' "$TS_P" "$(ts_at $STR)" "$(ts_at $HOM)" > "$T/held"
  else git rev-parse HEAD > "$T/saved"; printf '#!/bin/sh\ncd "%s"; unset $(git rev-parse --local-env-vars) GIT_QUARANTINE_PATH; [ "$(cat "%s")" = "$(git rev-parse HEAD)" ] && echo yes || echo no\n' "$TS_P" "$T/saved" > "$T/held"; fi
  _tg=$(command -v gh); mkdir -p "$T/tsbin"; printf '#!/bin/sh\n[ "$1 $2" != "issue comment" ] || echo "$3 $(sh "%s")" >> "%s"\nexec "%s" "$@"\n' "$T/held" "$T/posted" "$_tg" > "$T/tsbin/gh"; chmod +x "$T/tsbin/gh"; PATH="$T/tsbin:$PATH"; export PATH; }
ts_spec() { printf '#!/bin/sh\necho "push $(sh "%s")" >> "%s"\n' "$T/held" "$T/posted" > "$1/hooks/pre-receive"; chmod +x "$1/hooks/pre-receive"; }
ts_no() { if [ "$TS" = real ]; then printf '#!/bin/sh\nexit 1\n' > "$(ts_at $STR)/hooks/pre-receive"; chmod +x "$(ts_at $STR)/hooks/pre-receive"; else : > "$T/nosave"; fi; }
ts_yes() { if [ "$TS" = real ]; then rm -f "$(ts_at $STR)/hooks/pre-receive"; else rm -f "$T/nosave"; fi; }
ts_saves() { if [ "$TS" = real ]; then git --git-dir="$(ts_at $STR)" rev-list --count vid-state/records; else grep -c . "$T/saves" 2>/dev/null || :; fi; }
