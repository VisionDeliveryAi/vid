#!/bin/sh
# Purpose: selftest case — what people said in chat leaves in no share and in no export's records, in either GitHub mode, whatever
# slack-direct says. A toy project and a made-up Claude projects folder. By the conversations: a chat tool's call and its result in every
# place a line keeps it (the message and toolUseResult), with escaped quotes; a search's words; the result saved to a file, by that
# file's name, by a chat link in it and by a search's line in it that names one of those folders; a later read of that file; a read, a write and a grep of .vid/round/said, look and decide, and of the look.new a look cut off leaves;
# a file shown as an attachment; a command run inside the folder of a decision; a helper given that folder, whole, whose own saved
# result too; a search of the whole project; one message of several calls, the others' kept. By the records: .vid/next/slack, looked and slack-send, the restore's copy too; an item of the owner's list made from a message, its
# words in the sort, a page, a kept older copy of the list and a conversation; an older share in an export; a message's link anywhere. Convicts unless each is gone, a marker stands in a conversation's place with every
# line still there and still JSON, what stands beside them is as it was (another tool's result, a text that names the folder, the times, an item of GitHub), the share
# says in one line that chat was left out, a share with none of it says nothing, the bundle passes its own scan, and the
# project's own files are as they were. Env: CHECKS.
# selftest-reads: the files skills/vid-share/SKILL.md — its words on what stays of a chat message, where the tree holds skills/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "share-chat: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
export CLAUDE_CONFIG_DIR="$T/claude"; PR=$CLAUDE_CONFIG_DIR/projects; TAB=$(printf '\t')
P=$T/proj; mkdir -p "$P/checks" "$P/.vid"; cp "$CHECKS/share.sh" "$CHECKS/export.sh" "$P/checks/"; cd "$P"; git init -q; P=$(pwd -P)
git -c user.email=vid@selftest -c user.name=vid commit -q --allow-empty -m root
E=$PR/$(printf '%s' "$P" | sed 's/[^A-Za-z0-9]/-/g'); mkdir -p "$E/S-1/subagents" "$E/S-1/tool-results"
L=https://toy.slack.com/archives/D01/p1700000000000100; GL=https://github.com/o/r/issues/4#issuecomment-1
# u <id> <tool> <input>: a call; r <id> <content> [<toolUseResult>]: its result, as Claude Code writes them; every line numbered by its time
n=0; ln() { n=$((n + 1)); printf '{"parentUuid":null,"isSidechain":false,"type":"%s",%s,"cwd":"%s","sessionId":"S-1","timestamp":"2026-12-01T09:00:%02dZ"}\n' "$1" "$2" "${CW:-$P}" "$n" >> "$F"; }
u() { ln assistant "\"message\":{\"role\":\"assistant\",\"content\":[{\"type\":\"tool_use\",\"id\":\"$1\",\"name\":\"$2\",\"input\":$3}],\"usage\":{\"output_tokens\":7}}"; }
r() { ln user "\"message\":{\"role\":\"user\",\"content\":[{\"tool_use_id\":\"$1\",\"type\":\"tool_result\",\"content\":[{\"type\":\"text\",\"text\":\"$2\"}]}]},\"toolUseResult\":${3:-\"$2\"}"; }
F=$E/S-1.jsonl
ln user '"message":{"role":"user","content":"typed-kept please go on"}'
u toolu_1 mcp__aa-bb__slack_read_channel '{"channel_id":"said-W0"}'
r toolu_1 'she wrote \"said-W1\", then {said-W2}, \\' '[{"name":"said-W3","n":3,"text":"a \"b\" said-W4"}]'
u toolu_2 mcp__aa-bb__slack_search_public '{"query":"said-W5"}'
r toolu_2 "Output too large. Full output saved to: $E/S-1/tool-results/big-1.txt said-W6"
u toolu_3 Read "{\"file_path\":\"$E/S-1/tool-results/big-1.txt\"}"; r toolu_3 'said-W7'
u toolu_4 Bash '{"command":"cat .vid/round/said/1.md"}'; r toolu_4 'said-W8' '{"stdout":"said-W9","stderr":"","interrupted":false}'
u toolu_5 Write "{\"file_path\":\"$P/.vid/round/look/chat\",\"content\":\"said-W10\"}"; r toolu_5 'said-W11'
ln attachment "\"attachment\":{\"type\":\"edited_text_file\",\"filename\":\"$P/.vid/round/look/chat\",\"snippet\":\"said-W12\"}"
CW=$P/.vid/round/decide/B1/record; u toolu_6 Bash '{"command":"cat question"}'; CW=; r toolu_6 'said-W13'
ln user '"message":{"role":"user","content":"<task-notification><tool-use-id>toolu_4</tool-use-id><result>said-W14</result></task-notification>"}'
u toolu_9 Bash '{"command":"cd .vid/round && cat said/1.md"}'; r toolu_9 'said-W20'; u toolu_10 Bash '{"command":"grep -r Ana .vid"}'; r toolu_10 'said-W21'
u toolu_7 Bash '{"command":"cat .vid/round/read .vid/next/moves"}'; r toolu_7 'result-kept with a \"quote\"'
ln assistant '"message":{"role":"assistant","content":[{"type":"text","text":"text-kept: the words are in .vid/round/said/1.md"}],"stop_reason":"tool_use"}'
ln assistant '"message":{"role":"assistant","content":[{"type":"text","text":"on your list: Ana asks which \"shade\" & size, '$L'"}]}'
u toolu_11 Grep '{"pattern":"Ana"}'; r toolu_11 './.vid/round/said/1.md:said-W22'
u toolu_14 Grep '{"pattern":"Ana"}'; r toolu_14 './.vid/round/look.new/chat:said-W25'
# one message with several calls, and their results in one: a chat tool's and another's
printf '{"type":"api-request-blob","message":{"role":"assistant","content":[{"type":"text","text":"batch-kept .vid/round/said/"},{"type":"tool_use","id":"toolu_12","name":"mcp__s__slack_read_thread","input":{"q":"said-W23 }{ \\""}},{"type":"tool_use","id":"toolu_13","name":"Bash","input":{"command":"call-kept"}}]}}\n' >> "$F"
printf '{"type":"api-request-blob","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"toolu_12","content":"said-W24"},{"type":"tool_result","tool_use_id":"toolu_13","content":"both-kept"}]}}\n' >> "$F"; n=$((n + 2)); r toolu_13 alone-kept
NL=$n; printf 'said-W15\n' > "$E/S-1/tool-results/big-1.txt"; printf 'found: %s said-W16\n' "$L" > "$E/S-1/tool-results/big-2.txt"; printf 'file-kept\n' > "$E/S-1/tool-results/big-3.txt"; printf './.vid/round/look.new/chat:said-W26\n' > "$E/S-1/tool-results/big-4.txt"
F=$E/S-1/subagents/agent-a1.jsonl; n=0
ln user "\"message\":{\"role\":\"user\",\"content\":\"Advise: $P/.vid/round/decide/B1/record\"}"; u toolu_8 Grep '{"pattern":"said-W17"}'; r toolu_8 'said-W18'
ln assistant '"message":{"role":"assistant","content":[{"type":"text","text":"answer: said-W19"}]}'
F=$E/S-1/subagents/agent-a2.jsonl; n=0; ln user '"message":{"role":"user","content":"helper-kept"}'
printf 'session id=S-1 source=startup transcript=%s vid=9.9.9 at=2026-12-01T09:00:00Z\n' "$E/S-1.jsonl" > .vid/metrics-events
# the records
Q=.vid/decide/queue; mkdir -p "$Q" .vid/plan .vid/tw .vid/face .vid/next/slack-send .vid/replaced/x/next; printf 'labels-prefix: vid-\n' > .vid/tw/settings
row() { printf '%s\town:%s\tto do\tyou\t%s\t%s\t%s\t2026-12-01T09:00:00Z\t-\n' "$1" "$1" "$2" "$3" "$4"; }
{ row B1 'Ana asks which "shade" & size' "answer it: $L" "from the look, $L"; row B2 'item-kept from GitHub' "answer it: $GL" "from the look, $GL"; } > "$Q/backlog"
printf '%s\tB1\t2026-12-01T09:00:00Z\n%s\tB2\t2026-12-01T09:00:00Z\n' "$L" "$GL" > .vid/next/looked
mkdir -p .vid/replaced/x/decide/queue .vid/shares/old; printf 'an older share: said-R3\n' > .vid/shares/old/x; printf 'B3\town:B3\tdone\tyou\tThe older shade is wrong\t%s\t-\tx\tx\n' "$L" > .vid/replaced/x/decide/queue/backlog
printf '{"on":true,"words":"The older shade is wrong"}\n' > .vid/face/old.json
printf 'at 2026-12-01T09:00:00Z\n\nline todo B1\ntitle Settle the shade with Ana\ndo pick the darker one of the two\n\nline todo B2\ntitle sort-kept title\n' > "$Q/sorted"
printf '{"title":"Settle the shade with Ana","words":"Ana asks which \\"shade\\" & size"}\n' > .vid/face/list.json
printf '<p>Ana asks which &quot;shade&quot; &amp; size</p><p>page-kept</p>\n' > .vid/face/page.html
printf '%s\tunmatched\tsaid-R1\n' "$L" | tee .vid/next/slack > .vid/replaced/x/next/slack; printf 'first: said-R2\n' > .vid/next/slack-send/S-1; printf '7\n' > .vid/next/slack-send/log
mkdir -p .vid/round/look.new .vid/replaced/x/round/look.new; printf 'said-R4\n' | tee .vid/round/look.new/chat > .vid/replaced/x/round/look.new/chat; printf 'next-kept, see %s?thread_ts=1\n' "$L" > .vid/next/notes
( cd "$T" && find proj/.vid claude -type f -exec cksum {} + | sort ) > "$T/before"
gone() { grep -rnE 'said-[WR][0-9]|shade|[.]slack[.]com/archives' "$1" > "$T/out" 2>/dev/null && fail "$2" || :; }
open_() { rm -rf "$T/open"; cp -R "$1" "$T/open"; find "$T/open" -name '*.gz' -exec gzip -d {} +; }
for m in auto:off auto:on manual:off manual:on; do
  printf 'run: active\nsession: S-1\nmode: tickets\n' > .vid/RUN-STATE.md; printf 'setup-answered key=github-mode value="%s" at=x\n' "${m%:*}" > .vid/plan/setup; printf 'labels-prefix: vid-\nslack-channels: #toy\nslack-direct: %s\n' "${m#*:}" > .vid/tw/settings
  sh checks/share.sh build --run 2026-12-c > "$T/out" 2>&1 || fail "$m: the build failed"
  B=.vid/shares/2026-12-c; open_ "$B"; C=$T/open/conversations/S-1
  gone "$C" "$m: a word of chat leaves by the conversations"; gone "$T/open/records" "$m: a word of chat leaves by the records"; gone "$T/open" "$m: a word of chat is in the bundle"
  # what stands there: every line, still JSON (each quote closed, the outer braces there), a marker, and all else as it was
  [ "$(grep -c '^{.*}$' "$C/S-1.jsonl")" = "$NL" ] || fail "$m: lines of the conversation are gone"
  if command -v python3 > /dev/null 2>&1; then find "$C" -name '*.jsonl' -exec python3 -c 'import json,sys
for f in sys.argv[1:]:
  for l in open(f): json.loads(l)' {} + > "$T/out" 2>&1 || fail "$m: a line is no JSON any more"; fi
  grep -q '"tool_use_id":"toolu_1","type":"tool_result","content":\[{"type":"[^"]*","text":"\[REDACTED:chat\]"' "$C/S-1.jsonl" || { cp "$C/S-1.jsonl" "$T/out"; fail "$m: no marker in the place of a chat result"; }
  grep -q '"name":"mcp__aa-bb__slack_read_channel"' "$C/S-1.jsonl" && grep -q '09:00:03Z' "$C/S-1.jsonl" || fail "$m: which tool was called, or when, is gone"
  for w in typed-kept 'result-kept with a' text-kept batch-kept call-kept both-kept alone-kept; do grep -q "$w" "$C/S-1.jsonl" || { cp "$C/S-1.jsonl" "$T/out"; fail "$m: $w is gone from the conversation"; }; done
  grep -q '^\[REDACTED:chat\]$' "$C/tool-results/big-1.txt" && grep -q file-kept "$C/tool-results/big-3.txt" && grep -q helper-kept "$C/subagents/agent-a2.jsonl" || fail "$m: a saved result, or a helper's conversation, is not as it should be"
  for w in decide/queue/backlog:item-kept decide/queue/sorted:sort-kept face/page.html:page-kept next/notes:next-kept; do grep -q "${w#*:}" "$T/open/records/.vid/${w%%:*}" || fail "$m: ${w#*:} is gone from the records"; done
  for f in next/slack next/looked next/slack-send round/look.new replaced/x/next/slack; do grep -q "^left-out${TAB}records/.vid/$f$TAB" "$B.summary" || { cp "$B.summary" "$T/out"; fail "$m: $f is not listed as left out"; }; done
  [ "$(grep -c "^left-out${TAB}chat$TAB" "$B.summary")" = 1 ] && [ "$(grep -c '^- chat: what people said' "$B/MANIFEST.md")" = 1 ] || { cat "$B.summary" "$B/MANIFEST.md" > "$T/out"; fail "$m: the share does not say in one line that chat was left out"; }
  sh checks/share.sh scan "$B" > "$T/out" 2>&1 || fail "$m: the bundle does not pass its own scan"
  rm -rf .vid/exports; sh checks/export.sh > "$T/out" 2>&1 || fail "$m: the export failed"; gone .vid/exports/*/vid "$m: a word of chat leaves by an export's records"
  for w in decide/queue/backlog:item-kept decide/queue/sorted:sort-kept face/page.html:page-kept next/notes:next-kept; do grep -q "${w#*:}" .vid/exports/*/vid/home/"${w%%:*}" || fail "$m: ${w#*:} is gone from the export"; done
  grep -q '"on":true,"words":"\[REDACTED:chat\]"' .vid/exports/*/vid/home/face/old.json || fail "$m: a record is no JSON any more, or its words stay"
  rm -rf .vid/exports "$B"*
done
printf 'labels-prefix: vid-\n' > .vid/tw/settings
( cd "$T" && find proj/.vid claude -type f -exec cksum {} + | sort ) | grep -v 'RUN-STATE\|plan/setup' > "$T/after"; cmp -s "$T/before" "$T/after" || { diff "$T/before" "$T/after" > "$T/out"; fail "the project's own files changed"; }
# nothing of chat: nothing said of it
rm -rf .vid/next .vid/round .vid/replaced "$Q" .vid/face "$E/S-1" "$E/S-1.jsonl"; F=$E/S-1.jsonl; ln user '"message":{"role":"user","content":"hello"}'
sh checks/share.sh build --run 2026-12-c > "$T/out" 2>&1 || fail 'the build with no chat failed'
! grep -v '^not-caught' .vid/shares/2026-12-c.summary | grep -q 'chat' || { cp .vid/shares/2026-12-c.summary "$T/out"; fail 'a share with no chat speaks of it'; }
R=$CHECKS/../skills/vid-share/SKILL.md; [ ! -f "$R" ] || tr '\n' ' ' < "$R" | grep -q "ViD's own sentences" || fail "vid-share does not say what ViD's own sentences may repeat"
echo 'share-chat: ok'
