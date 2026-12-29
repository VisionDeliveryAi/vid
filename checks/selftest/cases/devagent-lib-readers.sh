#!/bin/sh
# Purpose: selftest case — the shared readers of PARALLEL-DEVAGENTS (PD §0, §2.1, §5, §9.1) in checks/lib.sh, on invented settings.
# dtoken: lower-cased, every other character a dash, cut at 40, refused when empty or with no letter or digit. lanealias: <team> and <team>-1 one lane, <team> for a
# team of one, <team>-1 for a larger one, other lanes as they are; with no team: line the default devagent. devagents: one tab-separated
# line a DevAgent, in the owner's order, empty fields -, the limits defaulted, the lanes as lanealias reads them; nothing with no registry.
# steplane: a step's lane from the plan block, aliased; a step with no lane in the setup's one lane, else -; nothing for an unknown step.
# The token of a non-ASCII name the same under LC_ALL=C and a UTF-8 locale, each byte one - (77 with no UTF-8 locale).
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "devagent-lib-readers: $*" >&2; exit 1; }
HERE=$CHECKS; . "$CHECKS/lib.sh"
command -v dtoken > /dev/null 2>&1 && command -v lanealias > /dev/null 2>&1 && command -v devagents > /dev/null 2>&1 && command -v steplane > /dev/null 2>&1 || fail 'lib.sh has no dtoken, lanealias, devagents or steplane'
TAB=$(printf '\t')
# the token
[ "$(dtoken 'RMS A')" = rms-a ] || fail "the token of 'RMS A' is $(dtoken 'RMS A'), not rms-a"
[ "$(dtoken 'rms a')" = "$(dtoken 'RMS-A')" ] || fail 'rms a and RMS-A have different tokens'
[ "$(dtoken 'Shop_B.2')" = shop-b-2 ] || fail "the token of Shop_B.2 is $(dtoken 'Shop_B.2')"
L41=abcdefghijklmnopqrstuvwxyzabcdefghijklmno; [ "$(dtoken "$L41")" = abcdefghijklmnopqrstuvwxyzabcdefghijklmn ] || fail "a name of 41 characters is not cut to 40: $(dtoken "$L41")"
if dtoken '' > "$T/o"; then fail 'an empty name has a token'; fi; [ ! -s "$T/o" ] || fail 'an empty name printed a token'
# PD §0: a token with no letter or digit is refused too, so `-`, no one's, is never a name's token
for x in - -- '_ .' 'Ü'; do if dtoken "$x" > "$T/o"; then fail "the name '$x' has a token, $(cat "$T/o"), with no letter or digit"; fi; [ ! -s "$T/o" ] || fail "the name '$x' printed a token"; done
[ "$(dtoken 'a-')" = a- ] || fail "the token of a- is $(dtoken 'a-')"
cd "$T"; mkdir -p .vid/tw
# the lanes, with no team: line: the default devagent of one
[ "$(lanealias devagent-1)" = devagent ] || fail "devagent-1 reads $(lanealias devagent-1) with no team line"
printf 'layout: separate\nteam: web | the pages | strict | 1\nteam: Api | the service | core | 2\nopen-tickets: 3\n' > .vid/tw/settings
for x in web=web web-1=web WEB=web api=api-1 api-1=api-1 api-2=api-2 API=api-1 api-3=api-3 other=other -=-; do
  [ "$(lanealias "${x%=*}")" = "${x#*=}" ] || fail "lane ${x%=*} reads $(lanealias "${x%=*}"), not ${x#*=}"; done
# the registry: nothing without one
[ -z "$(devagents)" ] || fail "devagents printed lines with no registry: $(devagents)"
{ cat .vid/tw/settings; printf 'devagent: Shop A | lanes: web-1 api | stage | engineer: eng-one\n'
  printf 'devagent:  shop b  | engineer: eng-two | lanes: api-2 | model: claude-opus-5-5 | time-limit: 3600 | agent-time-limit: 600 | agent-turn-limit: 40 | deploy: local\n'
  printf 'devagent: shop c | lanes: - | engineer: eng-three\n'; } > "$T/st"; cp "$T/st" .vid/tw/settings
devagents > "$T/d"
printf 'Shop A\tshop-a\tweb api-1\t1\teng-one\t-\t604800\t10800\t500\t-\nshop b\tshop-b\tapi-2\t0\teng-two\tclaude-opus-5-5\t3600\t600\t40\tlocal\nshop c\tshop-c\t-\t0\teng-three\t-\t604800\t10800\t500\t-\n' > "$T/want"
cmp -s "$T/d" "$T/want" || { diff "$T/want" "$T/d" >&2 || :; fail 'devagents did not print the registry as the interface says'; }
[ "$(awk -F"$TAB" '{ print NF }' "$T/d" | sort -u)" = 10 ] || fail 'a devagents line has not 10 fields'
# a step's lane
mkdir -p .vid; printf '# Run state\n\n## The plan\n\n```vid-plan\nstep S01 | name: pages | modules: web | builds-on: - | rows: R-1 | lane: web-1\nstep S02 | name: service | modules: api | builds-on: S01 | rows: R-2 | lane: API\nstep S03 | name: more | modules: api | builds-on: - | rows: R-3\nstep S04 | name: last | modules: api | builds-on: - | rows: R-4 | lane: -\n```\n\n## Next\n' > .vid/RUN-STATE.md
for x in S01=web S02=api-1 S03=- S04=-; do [ "$(steplane "${x%=*}")" = "${x#*=}" ] || fail "step ${x%=*} reads lane $(steplane "${x%=*}"), not ${x#*=}"; done
[ -z "$(steplane S09)" ] || fail 'a step the block does not hold has a lane'
printf 'team: web | the pages | strict | 1\n' > .vid/tw/settings
[ "$(steplane S03)" = web ] && [ "$(steplane S04)" = web ] || fail "with one lane a step with none is not in it: $(steplane S03) $(steplane S04)"
: > .vid/tw/settings; [ "$(steplane S03)" = devagent ] || fail "with no team line a step with no lane is not in devagent: $(steplane S03)"
# PD §0, the master's ruling: the token is machine-neutral, each byte of a non-ASCII name one -, alike under LC_ALL=C and a UTF-8 locale
U=$(locale -a 2>/dev/null | grep -ixE '(en_US|C)\.utf-?8' | head -n 1 || true)
[ -n "$U" ] || { echo 'devagent-lib-readers: no UTF-8 locale (en_US.UTF-8 or C.UTF-8) on this machine to derive a token under'; exit 77; }
for x in 'Zoë-A=zo---a' 'Ärger Bö=--rger-b--' 'Ünïcødé-Ägent-with-a-very-long-name-past-forty=--n--c--d-----gent-with-a-very-long-name'; do n=${x%=*}
  c=$(LC_ALL=C; export LC_ALL; dtoken "$n"); u=$(LC_ALL=$U; export LC_ALL; dtoken "$n")
  [ "$c" = "$u" ] || fail "the token of $n is $c under LC_ALL=C but $u under $U: not the same on every machine"
  [ "$c" = "${x#*=}" ] || fail "the token of $n is $c, not ${x#*=}: each byte of a letter outside a-z is one -"; done
echo 'devagent-lib-readers: ok'
