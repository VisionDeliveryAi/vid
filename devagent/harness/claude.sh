# Purpose: DevAgent on Claude Code: all that is this tool's own, sourced by dm.sh, whose head says what each function is for. Never run alone.
# serves: dev side
BACKUP1=claude-opus-5-5 BACKUP2=claude-sonnet-5-5   # who takes over what the model before did not do; agents/devagent-backup-1.md and -2.md name the same two
MP=${CLAUDE_PID:-}; MS=${CLAUDE_CODE_SESSION_ID:--}   # this conversation's process and session
WAKES=yes   # a wait left in the background begins the conversation's next turn at its end
SV=/vid:vid-devagent   # what a person types to start DevAgent
h_model() { case $1 in *[!a-z0-9.-]*) return 1 ;; claude-[a-z0-9]*) ;; *) return 1 ;; esac; }
h_open() { echo "claude --model $1 --effort $2"; }
h_loop() { return 0; }
h_runs() {
  echo "DevAgent's conversation and its helpers run on $(mdl), effort $EFFORT0; one opened on anything else is closed, then opened again with: cd $(sq "$W") && $(h_open "$(mdl)" "$EFFORT0")"
  h_b=$(order | sed 1d | paste -sd ',' - | sed 's/,/, then /'); [ -z "$h_b" ] || echo "if that model will not do a step of this conversation's own, or is cut off: the next is $h_b. A helper goes there by itself; this conversation does not: tell your user. It runs on $(mfix "${h_b%%,*}"); then it is opened again as above, with that name"; }
# what a helper is told and how it is run are in the shared files, which are written for this tool. A backup is told its model, which its role file does not name, and,
# in a conversation, is a helper type of the plugin's, as the Agent tool takes no full model name; the order's first model is the conversation's own
h_brief() { [ "$MD" = "$(mdl)" ] || printf '\nYou run on %s, whatever model your role file names.\n' "$MD" >> "$1/note"; }
h_how() { h_k=''; [ "$MD" = "$(mdl)" ] || case $MD in "$BACKUP1") h_k=1 ;; "$BACKUP2") h_k=2 ;; esac; [ -z "$h_k" ] || echo "how: with the Agent tool, the helper type vid:devagent-backup-$h_k, which runs on $MD: give it no model, and that effort"; }
# the words of an agent that ended early: its result line's, else the last line of what it said beside its log
h_words() { h_t=$(grep '"type":"result"' "$1/log" 2>/dev/null | tail -n 1 | decoded); [ -n "$h_t" ] || h_t=$(grep . "$1/err" 2>/dev/null | tail -n 1 || true); printf '%s' "$h_t"; }
h_turned() { grep '"type":"result"' "$1/log" 2>/dev/null | tail -n 1 | grep -q '"subtype":"error_max_turns"'; }
h_waits() { h_t=$(printf '%s' "$1" | tr 'A-Z' 'a-z'); ! printf '%s' "$h_t" | grep -qE "(opus|sonnet|haiku|claude-[a-z0-9.-]+)( [0-9.]+)?( weekly| usage| 5-hour)? limit|content.filter|flagged|usage policy|policy violation|violat|invalid prompt|safety|cybersecurity|limit (for|on) (opus|sonnet|haiku|claude)|(another|different|switch) model|switch models|selected model" || return 1
  printf '%s' "$h_t" | grep -qE "(usage|session|weekly|5-hour|hourly|daily|monthly|spend|spending|account|rate)[ _]limit|hit your limit|credit balance|out of (extra )?usage|rate_limit|overloaded|service unavailable|internal server error|(error|status)[: (]*(401|429|500|502|503|504|529)|unable to connect|connection (error|refused|reset|closed|timed out)|network (error|connection|timeout|is unreachable)|internet connection|econn|enotfound|etimedout|eai_again|getaddrinfo|fetch failed|request timed out|not logged in|/login|signed out|oauth token|invalid api key|invalid authentication|authentication_error"; }
h_ready() {
  if [ "$1" = conversation ]; then :   # the conversation runs the agents, so claude and its sign-in are not needed
  elif ! command -v claude > /dev/null 2>&1; then miss 'claude on the PATH'
  elif claude auth --help 2>/dev/null | grep -q '^ *status'; then claude auth status --json 2>/dev/null | grep -q '"loggedIn": *true' || miss 'claude signed in (claude auth status)'
  else echo "unchecked: claude's sign-in, which this claude cannot show without a model turn"; fi; }
h_here() {
  if [ ! -e "$W/.claude/settings.json" ]; then if { mkdir -p "$W/.claude" && printf '{\n  "model": "%s",\n  "effortLevel": "%s",\n  "autoCompactWindow": 300000\n}\n' "$(mdl)" "$EFFORT0" > "$W/.claude/settings.json"; } 2>/dev/null; then echo "the work folder's compaction point is set (autoCompactWindow 300000, $W/.claude/settings.json): it takes effect when this conversation is opened again"; else echo "the work folder's compaction point could not be set: $W/.claude/settings.json"; fi; fi; }
# DM_AGENT_CLAUDE, the self-test's stand-in, is every role's but the dev manager's; CLAUDE_CODE_EFFORT_LEVEL would outrank --effort
h_start() { unset CLAUDE_CODE_EFFORT_LEVEL; B=${DM_AGENT_CLAUDE:-claude}; [ "$R" != dev-manager ] || B=claude; _t='Bash Read Edit Write Grep Glob'; [ "$T" = edit ] || _t='Bash Read Write Grep Glob'
  become "$B" -p "Read $F whole, then your job note, $A/note, and do as they say." --model "$MD" --effort "$EFFORT0" --settings '{"enabledPlugins":{"vid@vid":false}}' \
      --output-format stream-json --verbose --max-turns "$TU" --add-dir "$W" "$ROOT" --allowedTools $_t; }
h_turns() { sumof num_turns "$1"; }
# h_end: the hand-back from the log's result line, s its seconds and u its turns
h_end() {
  r=$(grep '"type":"result"' "$1/log" 2>/dev/null | tail -n 1 || true); printf '%s\n' "$r" | decoded > "$1/handback"; ms=$(sumof duration_ms "$1"); u=$(sumof num_turns "$1")
  case $r in *'"is_error":true'*) : > "$1/handback" ;; esac; grep -q '[^[:space:]]' "$1/handback" || : > "$1/handback"
  [ -n "$ms" ] && s=$((${ms%.*} / 1000)) || s=$(($(date +%s) - $(cat "$1/start"))); }
modelof() { grep -m 1 '"subtype":"init"' "$1/log" 2>/dev/null | awk 'match($0, /"model":"[^"]*"/) { print substr($0, RSTART + 9, RLENGTH - 10) }' || true; }
num() { printf '%s' "$2" | awk -v k="$1" 'match($0, "\"" k "\":[0-9.]+") { print substr($0, RSTART + length(k) + 3, RLENGTH - length(k) - 3) }'; }
# sumof <key> <agent folder>: over every result line: a second turn writes a second, each counting its own time and turns
sumof() { grep '"type":"result"' "$2/log" 2>/dev/null | while IFS= read -r l; do num "$1" "$l"; done | awk '{ s += $1; n++ } END { if (n) printf "%d", s }'; }
# the result line's "result" string, decoded; nothing when it holds none
decoded() { LC_ALL=C awk 'BEGIN { ORS = "" } { i = index($0, "\"result\":\""); if (!i) exit; s = substr($0, i + 10)
    while (match(s, /["\\]/)) { o = o substr(s, 1, RSTART - 1); c = substr(s, RSTART, 1); e = substr(s, RSTART + 1, 1); s = substr(s, RSTART + 2)
      if (c == "\"") { print o "\n"; exit } o = o ((e == "n") ? "\n" : (e == "t") ? "\t" : e) } }'; }
