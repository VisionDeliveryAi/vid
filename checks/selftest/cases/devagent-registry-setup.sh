#!/bin/sh
# Purpose: selftest case — the registry written at the plan's setup (PD §2.1): `planner.sh setup devagent "<line>…" --words`, on a toy
# setup of two teams and three lanes. A whole registry is written, one line a DevAgent, and read back by lib.sh's devagents; a second
# answer replaces the first whole; a drop is taken and its name recorded in .vid/tw/devagents-dropped. Refused, each with nothing
# written: a name holding |; a name whose token holds no letter or digit (- and _.); rms a beside RMS-A; two names of 41 characters cut to one token (one alone is taken, cut to 40); a lane held
# twice; a lane held by none; a lane the setup does not have; no stage holder; two; a model not of the form dm.sh accepts; a limit not a
# whole number; stage moved after a deploy okay was asked (the log's asked … deploy, or a staging okay's ask); RMS-A after rms a was
# dropped; a stage holder whose name holds a backslash keeps stage after the ask. planner.sh check flags a devagent: line out of form with `setup`. Under a UTF-8 locale, two names of one length differing only in one
# accented letter are refused in one answer naming both (77 with no UTF-8 locale). Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "devagent-registry-setup: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
PS=$CHECKS/planner.sh; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }
pl() { RC=0; sh "$PS" "$@" > "$T/out" 2>&1 || RC=$?; }
mkdir -p "$T/p" && cd "$T/p" && git init -q . && mkdir -p .vid/tw .vid/plan
printf 'layout: separate\nlabels-prefix:\nrepo: owner/shop-code\nteam: web | the pages | strict | 1\nteam: api | the service | core | 2\nopen-tickets: 3\n' > .vid/tw/settings
# refused <why pattern> <the answer>: refused, the settings and the dropped names unchanged
refused() { cp .vid/tw/settings "$T/before"; cp .vid/tw/devagents-dropped "$T/dbefore" 2>/dev/null || : > "$T/dbefore"
  pl setup devagent "$2" --words 'these DevAgents'; [ "$RC" != 0 ] || fail "taken, not refused ($1): $2"; ok "$1"
  cmp -s .vid/tw/settings "$T/before" || fail "a refused answer ($1) changed the settings"
  { cat .vid/tw/devagents-dropped 2>/dev/null || :; } | cmp -s - "$T/dbefore" || fail "a refused answer ($1) changed the dropped names"; }
A1='Shop A | lanes: web api | stage | engineer: eng-one'
B1='shop b | lanes: api-2 | engineer: eng-two | model: claude-opus-5-5 | time-limit: 7200'
pl setup devagent "$A1
$B1" --words 'two DevAgents, as you say'; [ "$RC" = 0 ] || fail "a whole registry was refused ($RC)"
[ "$(grep -c '^devagent:' .vid/tw/settings)" = 2 ] && grep -qxF "devagent: $A1" .vid/tw/settings && grep -qxF "devagent: $B1" .vid/tw/settings || fail "the registry is not written as given: $(grep '^devagent' .vid/tw/settings)"
grep -qF 'setup-answered key=devagent value="Shop A | lanes: web api | stage | engineer: eng-one ; shop b | lanes: api-2' .vid/plan/setup || fail 'no setup-answered line holding the registry joined by " ; "'
HERE=$CHECKS; . "$CHECKS/lib.sh"; devagents | cut -f1-4 > "$T/d"; printf 'Shop A\tshop-a\tweb api-1\t1\nshop b\tshop-b\tapi-2\t0\n' | cmp -s - "$T/d" || fail "the registry does not read back: $(cat "$T/d")"
# refusals, each with nothing written
refused 'holds |' "Shop|A | lanes: web api | stage | engineer: eng-one
$B1"
refused 'shop-a' "$A1
shop-a | lanes: api-2 | engineer: eng-two"
refused 'rms-a' "rms a | lanes: web api | stage | engineer: eng-one
RMS-A | lanes: api-2 | engineer: eng-two"
N40=abcdefghijklmnopqrstuvwxyzabcdefghijklmn
refused "$N40" "${N40}x | lanes: web api | stage | engineer: eng-one
${N40}y | lanes: api-2 | engineer: eng-two"
refused 'api-1' "$A1
shop b | lanes: api-1 api-2 | engineer: eng-two"
refused 'api-2' "$A1"
refused 'api-3' "$A1
shop b | lanes: api-2 api-3 | engineer: eng-two"
refused 'stage' 'Shop A | lanes: web api | engineer: eng-one
shop b | lanes: api-2 | engineer: eng-two'
refused 'stage' "$A1
shop b | lanes: api-2 | stage | engineer: eng-two"
refused 'model' "$A1
shop b | lanes: api-2 | engineer: eng-two | model: opus"
refused 'time-limit' "$A1
shop b | lanes: api-2 | engineer: eng-two | agent-time-limit: two hours"
refused 'engineer' "$A1
shop b | lanes: api-2"
refused 'letter or a digit' "$A1
- | lanes: api-2 | engineer: eng-two"
refused 'letter or a digit' "$A1
_. | lanes: api-2 | engineer: eng-two"
# a second answer replaces the first whole; a drop is taken and recorded
C1='shop c | lanes: api-2 | engineer: eng-three'
pl setup devagent "$A1
$C1" --words 'shop c in place of shop b'; [ "$RC" = 0 ] || fail "a drop was refused ($RC)"
[ "$(grep -c '^devagent:' .vid/tw/settings)" = 2 ] && grep -qxF "devagent: $C1" .vid/tw/settings && ! grep -q '^devagent: shop b' .vid/tw/settings || fail "the second answer did not replace the first whole: $(grep '^devagent' .vid/tw/settings)"
grep -qx "shop b$(printf '\t')shop-b" .vid/tw/devagents-dropped || fail "the dropped name is not recorded: $(cat .vid/tw/devagents-dropped 2>/dev/null)"
# a token is its first name's for good: a new name for a dropped token is refused, the old name itself taken back
refused 'shop-b' "$A1
Shop-B | lanes: api-2 | engineer: eng-two"
pl setup devagent "$A1
$B1" --words 'shop b back'; [ "$RC" = 0 ] || fail "the dropped name itself was refused ($RC)"
[ "$(grep -c . .vid/tw/devagents-dropped)" -ge 2 ] && grep -qx "shop c$(printf '\t')shop-c" .vid/tw/devagents-dropped || fail "the dropped names were shortened or shop c not added: $(cat .vid/tw/devagents-dropped)"
# rms a, dropped, and RMS-A after it
pl setup devagent "$A1
rms a | lanes: api-2 | engineer: eng-two" --words 'rms a'; [ "$RC" = 0 ] || fail "rms a was refused ($RC)"
pl setup devagent "$A1
$B1" --words 'rms a goes'; [ "$RC" = 0 ] || fail "the drop of rms a was refused ($RC)"
refused 'rms-a' "$A1
RMS-A | lanes: api-2 | engineer: eng-two"
# one name of 41 characters is taken, its token cut to 40
pl setup devagent "${N40}x | lanes: web api | stage | engineer: eng-one
$B1" --words 'a long name'; [ "$RC" = 0 ] || fail "a name of 41 characters was refused ($RC)"
[ "$(devagents | cut -f2 | head -n 1)" = "$N40" ] || fail "the long name's token is not cut to 40: $(devagents | cut -f2 | head -n 1)"
pl setup devagent "$A1
$B1" --words 'back to Shop A'; [ "$RC" = 0 ] || fail "the registry could not be set back ($RC)"
# stage fixed once a deploy okay was asked: the log's line, then a staging okay's ask alone
printf 'asked 12 deploy stage=1 commit=0123456789ab at=2026-11-20T10:00:00Z\n' > .vid/tw/log
refused 'stage' 'Shop A | lanes: web api | engineer: eng-one
shop b | lanes: api-2 | stage | engineer: eng-two'
pl setup devagent "Shop A | lanes: web | stage | engineer: eng-one
shop b | lanes: api api-2 | engineer: eng-two" --words 'lanes moved, stage kept'; [ "$RC" = 0 ] || fail "a lane move with stage kept was refused ($RC)"
rm -f .vid/tw/log; mkdir -p .vid/decide/stage/1/c1/d1; printf 'issue\t12\n' > .vid/decide/stage/1/c1/d1/ask
refused 'stage' 'Shop A | lanes: web | engineer: eng-one
shop b | lanes: api api-2 | stage | engineer: eng-two'
# PD §0: a stage holder whose name holds a backslash, ops\night, keeps stage once a deploy okay was asked: an answer moving its lanes is taken
rm -rf .vid/decide/stage; pl setup devagent 'ops\night | lanes: web | stage | engineer: eng-one
shop b | lanes: api api-2 | engineer: eng-two' --words 'ops night does stage work'; [ "$RC" = 0 ] || fail "a name holding a backslash was refused ($RC)"
mkdir -p .vid/decide/stage/1/c1/d1; printf 'issue\t12\n' > .vid/decide/stage/1/c1/d1/ask
pl setup devagent 'ops\night | lanes: web api | stage | engineer: eng-one
shop b | lanes: api-2 | engineer: eng-two' --words 'lanes moved, stage kept with ops night'; [ "$RC" = 0 ] || fail "a lane move with stage kept by the name holding a backslash was refused ($RC)"
grep -qxF 'devagent: ops\night | lanes: web api | stage | engineer: eng-one' .vid/tw/settings || fail "the name holding a backslash is not written as given"
# planner.sh check: a devagent: line out of form is a setup flag
cd /; . "$CHECKS/selftest/fixtures/planner-toy.sh"; pt_toy "$T/toy" > /dev/null 2>&1; mkdir -p .vid/tw
printf 'layout: separate\nlabels-prefix:\nrepo: owner/shop-code\nspec-repo: owner/shop-spec\nsplit: journey\ngithub-mode: auto\nteam: devagent | the whole product | core | 1\ndevagent: shop a | lanes: devagent | stage | engineer: eng-one | colour: blue\n' > .vid/tw/settings
pl check; ok '^setup "devagent: shop a'
grep '^setup "devagent' "$T/out" | grep -q 'colour' || fail 'the setup flag does not say why'
printf 'devagent: shop a | lanes: devagent | stage | engineer: eng-one\n' >> .vid/tw/settings; grep -v 'colour' .vid/tw/settings > "$T/st"; cp "$T/st" .vid/tw/settings
pl check; ! grep -q '^setup "devagent' "$T/out" || fail "a devagent: line in form is flagged: $(grep '^setup "devagent' "$T/out")"
# PD §0, the master's ruling: under a UTF-8 locale, two names of one length that differ only in one accented letter are one token, refused
# in one answer that names both
U=$(locale -a 2>/dev/null | grep -ixE '(en_US|C)\.utf-?8' | head -n 1 || true)
[ -n "$U" ] || { echo 'devagent-registry-setup: no UTF-8 locale (en_US.UTF-8 or C.UTF-8) on this machine to run the setup under'; exit 77; }
mkdir -p "$T/z" && cd "$T/z" && git init -q . && mkdir -p .vid/tw .vid/plan
printf 'layout: separate\nlabels-prefix:\nrepo: owner/shop-code\nteam: web | the pages | strict | 1\nteam: api | the service | core | 2\nopen-tickets: 3\n' > .vid/tw/settings
(LC_ALL=$U; export LC_ALL; refused 'Zoé A' 'Zoë A | lanes: web api | stage | engineer: eng-one
Zoé A | lanes: api-2 | engineer: eng-two'; ok 'Zoë A'
  [ "$(grep -c '^ViD planner: refused' "$T/out")" = 1 ] || fail "two names that differ in one accented letter are not refused in one line naming both, under $U")
echo 'devagent-registry-setup: ok'
