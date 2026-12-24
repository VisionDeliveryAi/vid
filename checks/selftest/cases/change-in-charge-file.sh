#!/bin/sh
# Purpose: selftest case — the file that says who is in charge (SPEC-ON-GITHUB part 2, R8): with the home in use it ends with the contract's number and the stages closed or deployed, `-` with
# none. A stage closed by its line, one whose candidate passed on the staged product (withdrawn by its tooling alone counts, withdrawn else does not) and one in
# production are each there after the next save, which nothing else made due. The readers of part 1 judge as before: the same who, since when and where, and a
# file without the two lines, an older ViD's, is written anew by the next save. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — the number of the contract between the spec side and the planner
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-in-charge-file: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_project auto; ff() { git --git-dir="$HOMR" show vid/in-charge:in-charge; }
printf 'in-charge toy since=2026-11-19T09:00:00Z by=toy\nstate-repo: %s\nspec-contract: %s\nstages-closed: -\n' "$STR" "$(sed -n 's/^SPECCONTRACT=\([0-9]*\).*/\1/p' "$CHECKS/lib.sh")" > "$T/w"; ff | cmp -s - "$T/w" || fail "the file is other: $(ff)"
D=.vid/decide/stage; for k in 2 3 4; do mkdir -p "$D/$k/c1/d1"; : > "$D/$k/c1/d1/passed"; done; echo 'tooling the staged product was rebuilt' > "$D/3/c1/withdrawn"; echo 'the landing 0123 changed rows' > "$D/4/c1/withdrawn"; echo 'stage-closed 5 | at=2026-12-01' >> .vid/tw/handed; echo 'stage-closed 5 | at=2026-12-02' >> .vid/tw/handed
H0=$(hm_h); G state-save; [ "$RC" = 0 ] || fail 'not saved'; [ "$(ff | tail -n 1)" = 'stages-closed: 2 3 5' ] || fail "the closed stages are other: $(ff | tail -n 1)"; [ "$(hm_h)" = "$H0" ] || fail 'main moved'
hm_zero; G state-save; [ "$RC" = 0 ] && ! grep -q "$HOM" "$T/gh/writes" || fail 'a save with nothing new writes to the home'
echo 'production 1 0123456789ab | at=2026-12-03' >> .vid/tw/handed; G state-save; ff | tail -n 1 | grep -qE '^stages-closed: (0 )?1 2 3 5$' || fail "production is not counted: $(ff | tail -n 1)"
# part 1's readers
mkdir "$T/e"; cd "$T/e"; G home-open $HOM --words 'I plan it'; [ "$RC" = 1 ] && grep -q "toy runs the delivery since 2026-11-19: ask them for your change, or go on with it by /vid:vid-run $STR" "$T/out" && [ -z "$(ls -A)" ] || fail 'home-open judges otherwise'
ch_p; git clone -q "$HOMR" "$T/o" 2>/dev/null; cd "$T/o"; git checkout -q --orphan old; git rm -rfq . ; head -n 2 "$T/w" > in-charge; git add in-charge; git commit -qm old; git push -qf origin old:vid/in-charge 2>/dev/null; ch_p; rm -f .vid/home-at; G state-save; [ "$RC" = 0 ] && ff | grep -q '^stages-closed: ' || fail "an older ViD's file is not written anew (exit $RC)"
