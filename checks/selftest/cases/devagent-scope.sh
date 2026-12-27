#!/bin/sh
# Purpose: selftest case — what DevAgent and the contract may name (v0.26.10.24.1 R1, R2, R7).
# contract/CONTRACT.md is titled ViD contract and its number, holds the forms of a claim, a pull request's ticket line, the
# decision ask and a started run, and its prose (its fenced blocks and the messages it quotes in code marks left out) holds no version number,
# no .sh name, no .vid/ path, no "refus", no "owner" and no section sign; DevAgent's files name no ViD checks script and no .vid/ path, but for one (0.26.12.12.0, LIVE-PANELS
# §5): dm.sh alone runs its plugin's watch.sh, as `views --only` its own token; planted lines show the rest refused; the test author's agent file
# names no product-code path to write; the test manager's rules give a comment in a format's form its role on the second line, and the
# test author is told the setup: word and where the format is; on this line of versions agents/ and skills/ are the base's.
# v0.26.10.24.2 R1, R7: the builder's file holds its Role: and Decisions: lines and its own runs; the test author's its correction line.
# v0.26.10.24.3 R1: the fixer's file names the builder's and its Role: line.
# v0.26.10.24.4: the grader's file reads its pass, names its six checks, runs nothing; the builder's, the test author's and the writer's lines are there; the format says a passed case's children mean nothing.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the whole tree — every file of devagent/, and contract/CONTRACT.md
set -eu
R=$CHECKS/..
[ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "devagent-scope: $*" >&2; exit 1; }
F=$R/contract/CONTRACT.md
[ -f "$F" ] || fail 'no contract/CONTRACT.md'
head -n 1 "$F" | grep -qxE '# ViD contract [0-9]+' || fail 'the contract is not titled by its name and number'
for s in 'vid: claimed' 'ticket: #<n>' 'vid: decide <the head' 'vid: started'; do grep -qF "$s" "$F" || fail "the format lacks: $s"; done
# prose <file>: its text, line for line, less its fenced blocks and each code-marked text that opens like a message
prose() { awk '/^[ \t]*```/ { f = !f; t = t "\n"; next } { t = t (f ? "" : $0) "\n" }
  END { n = split(t, a, /`/); for (i = 1; i <= n; i++) { if (i % 2 == 0 && a[i] ~ /^((vid|okay|close|grade|request|fact|ticket): |request |[A-Z][A-Z]: |Question: |Production|Ticket #|ViD |Read |Read: |No report that can be read |The newest recovery comment )/) gsub(/[^\n]/, "", a[i]); printf "%s", a[i] } }' "$1"; }
inside() { prose "$1" | grep -nE '[0-9]+\.[0-9]+|\.sh\b|\.vid/|[Rr]efus|[Oo]wner|§' || true; }
H=$(inside "$F"); [ -z "$H" ] || fail "a version number or an internal word: $H"
for s in 'The owner says yes.' 'since 1.12.3' 'see `checks/lib.sh`' 'it is refused'; do { cat "$F"; printf '%s\n' "$s"; } > "$T/pf"; [ -n "$(inside "$T/pf")" ] || fail "planted in the contract and not found: $s"; done
# named <devagent folder>: each line of it that names ViD's checks or records, or a script of ViD's by name; run.sh and net.sh are DevAgent's own names too, net.sh
# one file in two places (byte for byte). In dm.sh alone the look for a newer version (update.sh look and newest, SELF-UPDATE) is no such name, and the three texts of its view's read are no such name: the script is there, its one call, its one message
named() { rm -rf "$T/d"; cp -R "$1" "$T/d"; sed -e 's#\[ -f "\$ROOT/checks/watch\.sh" \]#-#g' -e 's#sh "\$ROOT/checks/watch\.sh" views --only "\$v_tk" \$v_o#-#g' \
    -e 's#{v_w:-watch\.sh ended early}#-#g' \
    -e 's#(checks/update\.sh look, once a day at most)#-#' -e 's#\[ \(! \)*-f "\$ROOT/checks/update\.sh" \]#-#g' -e 's#sh "\$ROOT/checks/update\.sh" look 2> /dev/null#-#g' -e 's#sh "\$ROOT/checks/update\.sh" newest 2> /dev/null#-#g' "$1/dev-manager/dm.sh" > "$T/d/dev-manager/dm.sh"
  for c in "$CHECKS"/*.sh; do n=${c##*/}; case $n in run.sh) continue ;; net.sh) ! cmp -s "$c" "$T/d/net.sh" || continue ;; esac; echo "$n"; done > "$T/names"
  (cd "$T/d"; grep -rnE 'checks/|\.vid/' . --exclude=README.md || true; grep -rnF -f "$T/names" . --exclude=README.md || true); }
H=$(named "$R/devagent"); [ -z "$H" ] || fail "DevAgent names ViD's checks or records: $H"
# planted, each in a copy: another script, the allowed one with another verb or another token, the allowed call in another file, a record
pl() { rm -rf "$T/p"; cp -R "$R/devagent" "$T/p"; printf '%s\n' "$2" >> "$T/p/$1"; [ -n "$(named "$T/p")" ] || fail "a planted line in $1 is not found: $2"; }
pl dev-manager/dm.sh 'sh "$ROOT/checks/queue.sh" sync'; pl dev-manager/dm.sh 'sh "$C/queue.sh" sync'; pl dev-manager/dm.sh 'sh "$ROOT/checks/watch.sh" refresh'; pl dev-manager/dm.sh 'sh "$C/watch.sh" views'
pl dev-manager/dm.sh 'sh "$ROOT/checks/watch.sh" views --only "$other"'; pl test-manager/run.sh 'sh "$ROOT/checks/watch.sh" views --only "$v_tk" $v_o'; pl dev-manager/dm.sh 'sh "$ROOT/checks/update.sh" install 2> /dev/null'; pl test-manager/run.sh 'sh "$ROOT/checks/update.sh" look 2> /dev/null'; pl dev-manager/dm.sh 'cat .vid/RUN-STATE.md'; pl dev-manager/dm.sh '. "$ROOT/checks/net.sh"'
# 0.26.10.28.8 (R12): the dev side's verb is DevAgent's too, though it lives under skills/; missing, it fails
V=$R/skills/vid-devagent/SKILL.md; [ ! -d "$R/skills" ] || { [ -f "$V" ] || fail 'no skills/vid-devagent/SKILL.md'; H=$(sed 's#`sh "${CLAUDE_PLUGIN_ROOT}/checks/update\.sh" look`#-#' "$V" | grep -nE 'checks/|\.vid/' || true); [ -z "$H" ] || fail "the dev side's verb names ViD's checks or records: $H"; }
H=$(grep -nE '(^|[ `(])(app|src|lib|product|server)/' "$R/devagent/agents/test-author.md" || true); [ -z "$H" ] || fail "a product-code path: $H"
grep -qF 'on the second, `by: <label>`' "$R/devagent/test-manager/SKILL.md" || fail 'a comment in a form of the format has no way to name its role'
grep -q 'beginning `setup:`' "$R/devagent/agents/test-author.md" && grep -qF contract/CONTRACT.md "$R/devagent/agents/test-author.md" || fail 'the test author is not told the setup: word'
for l in 'Role: BU' 'Decisions:' 'never rebase' '--here'; do grep -qF -- "$l" "$R/devagent/agents/builder.md" || fail "the builder's file lacks: $l"; done
grep -q 'correction after the red run.*commit of its own' "$R/devagent/agents/test-author.md" || fail 'the test author has no correction line'
for l in devagent/agents/builder.md 'Role: FX' 'Decisions:'; do grep -qF -- "$l" "$R/devagent/agents/fixer.md" || fail "the fixer's file lacks: $l"; done
for l in skills/vid-verify/passes/grader.md 'You run nothing' 'one commit' '`protection`' 'clause by clause' 'with no row, decision or `stand-in:` line'; do grep -qF -- "$l" "$R/devagent/agents/grader.md" || fail "the grader's file lacks: $l"; done
for l in 'never that it was fixed' "the ticket's Further reading is the index" 'with neither behind it'; do grep -qF -- "$l" "$R/devagent/agents/builder.md" || fail "the builder's file lacks: $l"; done
for l in 'every clause of the row' 'a question, never a decision' 'however it is worded' "the ticket's Further reading is the index"; do grep -qF -- "$l" "$R/devagent/agents/test-author.md" || fail "the test author's file lacks: $l"; done
grep -qF 'A protection row names something that must never happen' "$CHECKS/writer.sh" || fail "the writer's ask lacks its sentence"
! grep -qF 'with no child' "$F" && grep -qF '`system-out`, `system-err` and `properties` may appear' "$F" || fail 'the format still says a passed case has no child'
# v0.26.10.24.7: the dev manager's never-list, its MR line and its once; the test author's requests and difference lines; the builder's; setup's measured:; J12's lines
for l in '**You never:**' 'Role: MR' 'once' 'ticket: accepted' 'known-limits.txt' 'requests-<ticket>.txt' 'route table'; do grep -qF -- "$l" "$R/devagent/agents/dev-manager.md" || fail "the dev manager's file lacks: $l"; done
for l in 'test it' 'note it' 'drop it' 'neither to find problems nor to clear them' 'You read nothing else' 'one reader'; do grep -qF -- "$l" "$R/devagent/agents/second-reviewer.md" || fail "the second reviewer's file lacks: $l"; done
for l in 'requests-<ticket>.txt' 'difference:' 'never by a set flag' 'Provenance: regression' 'outside its table'; do grep -qF -- "$l" "$R/devagent/agents/test-author.md" || fail "the test author's file lacks: $l"; done
grep -qF 'the engines cover every browser the spec names' "$R/devagent/test-manager/setup.md" && grep -qF 'never a choice made for speed' "$R/devagent/test-manager/setup.md" || fail "setup.md lets the setup drop a browser the spec names"   # 0.26.10.29.1 (R3)
grep -qF 'difference:' "$R/devagent/agents/builder.md" || fail "the builder's file lacks difference:"; grep -qF 'measured:' "$R/devagent/test-manager/setup.md" && grep -qF 'no restart policy' "$R/devagent/test-manager/setup.md" || fail "setup.md lacks measured: or a final stop"
grep -qF 'nothing outside the harm the rows name' "$R/devagent/agents/fixer.md" || fail "the fixer's file lacks J12's line"; grep -qF 'another path to the same harm' "$R/devagent/agents/grader.md" || fail "the grader's file lacks J12's line"; grep -qF 'Role: MR' "$R/devagent/test-manager/SKILL.md" || fail "SKILL.md lacks the one merge"
# v0.26.10.25.1 R1: the weak-test split
for l in 'A weak-test line,' 'skips the sort' 'the weak-test lines step 5 took' 'but for a weak-test line'; do grep -qF -- "$l" "$R/devagent/test-manager/SKILL.md" || fail "SKILL.md lacks: $l"; done
grep -qF "a list row's reason in its own break's job note alone excepted" "$R/devagent/agents/dev-manager.md" && grep -qF 'stands apart, and replaces no fault folder' "$F" || fail 'the weak-test split is not in the dev manager or the format'
# v0.26.10.24.8: R1, R3, R4, R7, R11
for l in 'its test could not run' 'never the fixer' "A read door's first use" 'with the Write tool' 'read it back before' '`retested:` line for any row'; do grep -qF -- "$l" "$R/devagent/agents/dev-manager.md" || fail "the dev manager's file lacks: $l"; done
for l in 'every reached row, whatever its red' 'or reads back' 'only adds cases' 'less the rows of `known-limits.txt`'; do grep -qF -- "$l" "$R/devagent/test-manager/SKILL.md" || fail "SKILL.md lacks: $l"; done
grep -qF 'adding a case' "$R/devagent/agents/test-author.md" || fail "the test author's file lacks R11"; for l in 'its test could not run' 'no case of its own passed under the fault' 'A proven fault stands' 'leaves out known-limit rows'; do grep -qF -- "$l" "$F" || fail "the format lacks: $l"; done
# v0.26.10.25.3 R3, R8: the close run, and a question's Question: form in place of a role's prefix
for l in '## A close run' 'req-<n>-<chunk>' 'vid: reported <chunk>-<k>' 'vid: again <chunk>' 'vid: started' 'lost <chunk> <k>' "phase 1's" 'Question:' 'cannot go on without the answer'; do grep -qF -- "$l" "$R/devagent/agents/dev-manager.md" || fail "the dev manager's file lacks: $l"; done
# TEST-RUN-OPT (24, 23): a close's chunks side by side, never one twice, a deployed site's one at a time; the rest chunk given no --select
J=$(tr '\n' ' ' < "$R/devagent/agents/dev-manager.md" | tr -s ' ')
for l in 'then phase 2'"'"'s, a rest chunk last:' '**Chunks go side by side.** Start the next one whenever `sh dm.sh list` shows fewer `run` lines than the record'"'"'s `environments:`, every run counted' 'A chunk whose newest `run` line'"'"'s run has not ended is never started again' 'start none until those running have ended and the setup pass is done' \
  'It has no rest chunk. Its chunks go one at a time, whatever `environments:` says: they share one deployed site.' 'No `--select`: run.sh tells the runner itself, by the record'"'"'s `leave-form:`.' '`setup.md`'"'"'s step 10, once the chunks that run have ended'; do printf '%s' "$J" | grep -qF -- "$l" || fail "the dev manager's file lacks: $l"; done
for l in 'calls for work, one at a time' 'in the record, then `wait`' 'A `--select` there is'; do ! printf '%s' "$J" | grep -qF -- "$l" || fail "the dev manager's file still says: $l"; done
! grep -qF 'Each comment begins with the role that asked' "$R/devagent/agents/dev-manager.md" && ! grep -qF 'begun `TA:`, with no label' "$R/devagent/agents/dev-manager.md" || fail "the dev manager's file keeps a role-prefixed question"
for l in 'req-<issue>-<chunk>-<k>' 'vid: reported <chunk>-<k>' "a pull request's head runs" 'Question:'; do grep -qF -- "$l" "$R/devagent/test-manager/SKILL.md" || fail "SKILL.md lacks: $l"; done
grep -qF 'begins `Question:`' "$R/devagent/agents/test-author.md" || fail "the test author's file has no Question: form"
case $(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$R/.claude-plugin/plugin.json") in
  0.26.10.24.*) ! git -C "$R" cat-file -e 4ad92b0 2> /dev/null || git -C "$R" diff --quiet 4ad92b0 -- agents skills || fail 'agents/ or skills/ changed' ;;
esac
exit 0
