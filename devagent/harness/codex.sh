# Purpose: DevAgent on Codex: all that is this tool's own, sourced by dm.sh, whose head says what each function is for. Never run alone.
# Its agents run in a Codex conversation alone (agents: conversation), so h_start and the log's readers are not here.
# serves: dev side
MODEL0=gpt-6.2-sol   # for a note with no model:
BACKUP1=gpt-6.3-astra BACKUP2=gpt-6.1-terra   # who takes over what the model before did not do
MP=''; [ -z "${CODEX_THREAD_ID:-}" ] || MP=codex; MS=${CODEX_THREAD_ID:--}   # Codex names the conversation and no process of it
WAKES=''   # nothing begins a turn here: a wait is polled to its end inside one
SV='$vid:vid-devagent'   # what a person types to start DevAgent
h_model() { case $1 in *[!a-z0-9.-]*) return 1 ;; gpt-[a-z0-9]*) ;; *) return 1 ;; esac; }
h_open() { echo "codex -m $1 -c model_reasoning_effort=$2 -s danger-full-access"; }
# h_runs: a manager's own model is changed by opening the conversation on the next name alone: model: would move every helper too
h_runs() {
  echo "DevAgent's conversation and its helpers run on $(mdl), effort $EFFORT0; one opened on anything else, but for that, is closed, then opened again with: cd $(sq "$W") && $(h_open "$(mdl)" "$EFFORT0")"
  h_b=$(order | sed -n 2p); h_c=$(order | sed -n 3p); [ -z "$h_b" ] || echo "if that model will not do a step, or start a helper for one, or is cut off: close this conversation and open it on $h_b, with: cd $(sq "$W") && $(h_open "$h_b" "$EFFORT0"), and change nothing else: its helpers still begin on $(mdl).${h_c:+ If that one will not either: $h_c, the same way.} A ticket that was left is reopened in ViD after that"; }
h_ready() { case $1 in conversation) ;; *) miss "agents: conversation: on Codex, DevAgent runs in its conversation alone. Write the line agents: conversation in the job note, or, for a named start, in the work folder's dm-note.txt (made with that line alone when there is none)" ;; esac
  [ -z "${CODEX_SANDBOX:-}${CODEX_SANDBOX_NETWORK_DISABLED:-}" ] || miss 'full access for this Codex conversation: its sandbox stops git commits, GitHub and Docker'
  h_t=$(trust_); h_w="in the Codex app, Settings, Hooks, Vid; in a terminal, /hooks"; case $h_t in
    trusted|managed) ;;
    untrusted|modified) miss "your user's trust of ViD's Stop hook, which keeps this conversation going (Codex says: $h_t): $h_w" ;;
    off) miss "ViD's Stop hook, turned off in Codex: $h_w" ;;
    none) miss "ViD's Stop hook in Codex, which keeps this conversation going: install or turn on ViD's plugin there" ;;
    *) echo "unchecked: whether Codex trusts ViD's Stop hook, which this Codex could not say: look $h_w" ;; esac; }
# codex_: the Codex this conversation runs on: the program its shell came from, else the one on the PATH, either only at the version Codex gives its
# shells (CODEX_VERSION, where it does). Another copy on the machine, an older one, may call trusted what this one does not. DM_CODEX: the self-test's stand-in
codex_() { [ -z "${DM_CODEX:-}" ] || { echo "$DM_CODEX"; return 0; }; c_p=$$; while [ "${c_p:-1}" -gt 1 ]; do c_x=$(readlink "/proc/$c_p/exe" 2> /dev/null || ps -o comm= -p "$c_p" 2> /dev/null) || break
    case $c_x in /*/codex) ! same_ "$c_x" || { echo "$c_x"; return 0; } ;; esac; c_p=$(ps -o ppid= -p "$c_p" 2> /dev/null | tr -d ' '); done
  c_x=$(command -v codex 2> /dev/null) && same_ "$c_x" && echo "$c_x"; }
same_() { [ -z "${CODEX_VERSION:-}" ] || case " $("$1" --version 2> /dev/null) " in *" $CODEX_VERSION "*) ;; *) return 1 ;; esac; }
# trust_: what Codex itself says of ViD's Stop hook (codex app-server, hooks/list; it reads and starts nothing): trusted, managed, untrusted, modified,
# off, or none; nothing when it could not say within 20 seconds. Where more than one copy is installed, the one that is not trusted is said
trust_() { t_x=$(codex_) || return 0; t_d=$(mktemp -d) || return 0; mkfifo "$t_d/in" || { rm -rf "$t_d"; return 0; }
  "$t_x" app-server < "$t_d/in" > "$t_d/out" 2> /dev/null 9>&- & t_p=$!; exec 8> "$t_d/in"
  t_c=$(printf %s "$PWD" | sed 's/[\\"]/\\&/g')
  { echo '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"vid-devagent","version":"1"},"capabilities":{"experimentalApi":true}}}' >&8; } 2> /dev/null || true
  t_n=0; t_s=1; while [ "$t_n" -lt 100 ] && kill -0 "$t_p" 2> /dev/null; do
    if grep -q "\"id\":$t_s[,}]" "$t_d/out"; then [ "$t_s" = 1 ] || break; t_s=2
      { printf '{"method":"initialized"}\n{"id":2,"method":"hooks/list","params":{"cwds":["%s"]}}\n' "$t_c" >&8; } 2> /dev/null || true; fi
    sleep 0.2; t_n=$((t_n + 1)); done
  exec 8>&-; kill "$t_p" 2> /dev/null || true; wait "$t_p" 2> /dev/null || true
  grep '"id":2[,}]' "$t_d/out" | grep '"hooks":\[' | awk '{ n = split($0, h, /"key":/); r = "none"; for (i = 2; i <= n; i++) { if (h[i] !~ /hooks\/devagent-stop\.sh/) continue
      s = "?"; if (match(h[i], /"trustStatus":"[a-z]*"/)) s = substr(h[i], RSTART + 15, RLENGTH - 16); if (h[i] ~ /"enabled":false/) s = "off"
      if (r == "none" || r == "trusted" || r == "managed") r = s } print r; exit }'
  rm -rf "$t_d"; }
h_here() { echo "Codex: read $ROOT/devagent/harness/codex.md whole now; it says what to use where a file names a tool of Claude Code"; }
h_loop() { echo 'on Codex there is no loop: agents: conversation, and dm.sh here in a Codex conversation'; return 1; }
h_start() { echo 'on Codex an agent is a helper of the conversation: agents: conversation' >&2; exit 1; }
# h_brief <agent folder> <role>: what the helper itself must know here, at its job note's end
h_brief() { { printf '\nOn this tool, Codex:\n- You run on %s, whatever model your role file names.\n' "$MD"
    echo '- A command shows you only part of a long output. Read a long file in parts of at most 200 lines, one after another, to its last line.'
    echo '- A command that takes long is polled until it exits, 5 minutes a poll: yield_time_ms 300000 on the empty poll and, where a script holds the poll, // @exec: {"yield_time_ms": 310000} as its first line, as the shorter of the two ends the wait. Never end your turn, nor start it again, while it runs.'
    [ "$T" = edit ] || echo '- You judge, and change no file of the clone that git tracks.'; } >> "$1/note"; }
# h_how <agent folder>: how the conversation runs the helper start named
h_how() { echo "how: spawn one agent with that prompt, whole and alone, none of this conversation's history, that model and that effort both given exactly. Wait until it ends; its last message is the hand-back. Close it once the hand-back is written. Two at once are both spawned before you wait. $ROOT/devagent/harness/codex.md says the rest"; }
# an agent here has no log: the conversation gives its words at done
h_words() { :; }
h_turned() { return 1; }
h_waits() { h_t=$(printf '%s' "$1" | tr 'A-Z' 'a-z'); ! printf '%s' "$h_t" | grep -qE "content.filter|flagged|usage policy|policy violation|violat|invalid prompt|safety|cybersecurity|(another|different|switch) model|switch models|at capacity|selected model|gpt-[a-z0-9.-]+( weekly| usage)? limit|limit for gpt-" || return 1
  printf '%s' "$h_t" | grep -qE "(usage|weekly|5-hour|hourly|daily|monthly|spend|account|rate)[ _]limit|hit your limit|out of credits|too many requests|overloaded|high demand|service unavailable|internal server error|(error|status)[: (]*(401|429|500|502|503|504|529)|unable to connect|connection (error|refused|reset|closed|timed out|failed)|network (error|connection|timeout|is unreachable)|internet connection|error sending request|stream disconnected|dns error|could not resolve|request timed out|not logged in|signed out|log in again|sign in again|refresh token|token (has )?expired|invalid api key"; }
h_end() { : > "$1/handback"; s=$(($(date +%s) - $(cat "$1/start"))); u=; }
h_turns() { :; }
modelof() { :; }
