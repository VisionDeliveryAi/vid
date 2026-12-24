# Purpose: DevAgent on Codex: all that is this tool's own, sourced by dm.sh, whose head says what each function is for. Never run alone.
# Its agents run in a Codex conversation alone (agents: conversation), so h_start and the log's readers are not here.
# serves: dev side
MODEL0=gpt-6.2-sol   # for a note with no model:
MODEL2=gpt-6.3-astra   # the second model: one more helper, for the rows the first declined or left out
MP=''; [ -z "${CODEX_THREAD_ID:-}" ] || MP=codex; MS=${CODEX_THREAD_ID:--}   # Codex names the conversation and no process of it
h_model() { case $1 in *[!a-z0-9.-]*) return 1 ;; gpt-[a-z0-9]*) ;; *) return 1 ;; esac; }
h_second() { [ "$1" = "$MODEL2" ]; }
h_open() { echo "codex -m $1 -c model_reasoning_effort=$2 -s danger-full-access"; }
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
# the roles that answer row by row: their job note says which
rowed_() { case $1 in test-author|builder|fixer|grader|stage-grader|second-reviewer) ;; *) return 1 ;; esac; }
h_note() { ! rowed_ "$1" || grep -q '^rows: *[^ ]' "$2" || die "no $1 started: on Codex its job note has a line of its own, rows: <each row's id, a space between>, or rows: none, so that a row the helper leaves out is seen"; }
# h_brief <agent folder> <role>: what the helper itself must know here, at its job note's end
h_brief() { sed -n 's/^rows: *//p' "$1/note" | head -n 1 | tr ' ,' '\n\n' | grep -E '^[A-Z][A-Za-z]*-[0-9A-Za-z-]+$' | awk '!s[$0]++' > "$1/rows" || true; rowed_ "$2" || : > "$1/rows"
  { printf '\nOn this tool, Codex:\n- You run on %s, whatever model your role file names.\n' "$MD"
    echo '- A command shows you only part of a long output. Read a long file in parts of at most 200 lines, one after another, to its last line.'
    echo '- A command that takes long is polled until it exits: never end your turn, nor start it again, while it runs.'
    [ "$T" = edit ] || echo '- You judge, and change no file of the clone that git tracks.'
    [ ! -s "$1/rows" ] || { echo "- End your final message with these lines, for the rows $(tr '\n' ' ' < "$1/rows" | sed 's/ $//'), each row in one of them:"; echo '  did: <the ids you did, a space between, or none>'; echo '  not done: <id> | <why, in a few words>   (a line for each row you declined, left out or did in part; no such line when there is none)'; }; } >> "$1/note"; }
# h_how <agent folder>: how the conversation runs the helper start named
h_how() { echo "how: spawn one agent with that prompt, whole and alone, none of this conversation's history, that model and that effort both given exactly. Wait until it ends; its last message is the hand-back. Close it once the hand-back is written. Two at once are both spawned before you wait. $ROOT/devagent/harness/codex.md says the rest"
  [ ! -s "$1/rows" ] || echo 'before done: its last lines are did: and not done:, a row each; if they are not there, ask that same helper for them once'; }
# h_left <agent folder>: at done, each row its job note asked that the hand-back does not say it did, then what comes next
h_left() { [ -s "$1/rows" ] && [ -s "$1/handback" ] || return 0
  l_=$(awk -v RF="$1/rows" 'BEGIN { while ((getline l < RF) > 0) { o[++n] = l; A[l] = 1 } }
      { gsub(/[`*\r]/, ""); sub(/^[ \t>-]*/, "") } tolower($0) ~ /^did:/ { sub(/^[^:]*:/, ""); k = split($0, w, /[ ,;\t]+/); for (i = 1; i <= k; i++) { sub(/\.$/, "", w[i]); D[w[i]] = 1 } h = 1; next }
      tolower($0) ~ /^not done:/ { sub(/^[^:]*:[ \t]*/, ""); y = $0; if (index(y, "|")) sub(/^[^|]*[|][ \t]*/, "", y); else y = ""; x = $0; sub(/[|].*/, "", x); k = split(x, w, /[ ,;\t]+/); for (i = 1; i <= k; i++) if (w[i] in A) { N[w[i]] = 1; Y[w[i]] = y } }
      END { for (i = 1; i <= n; i++) { r = o[i]; if (r in N) print r " | " (Y[r] == "" ? "no reason given" : Y[r]); else if (!(r in D)) print r " | " (h ? "its did: and not done: lines do not name it" : "the hand-back has no did: line") } }' "$1/handback")
  [ -n "$l_" ] || { echo "rows: all $(wc -l < "$1/rows" | tr -d ' ') done, by its own word"; return 0; }
  printf '%s\n' "$l_" | sed 's/^/left out: /'; r_=$(printf '%s\n' "$l_" | sed 's/ |.*//' | paste -sd ' ' -); g_=${1##*/}
  if [ "$(amdl "$1")" = "$MODEL2" ]; then echo "tell your user now, each row and its reason: $MODEL2 left out $r_ too. The row stays open: no report, comment or record says it is done"
    printf '%s\n' "$l_" | while IFS= read -r x_; do echo "$(now) $g_ on $MODEL2 left a row of #$(cat "$1/ticket") open: $x_" >> "$W/dm-report.txt"; done
  else echo "next: unless a row's reason is a question, a refuses: or a dispute:, which goes by its own route, these rows go to one fresh ${g_%-*} on the second model: a job note whose rows: line names them alone, then dm.sh start ${g_%-*} <job note> $(sq "$(cat "$1/clone")") $MODEL2"; fi; }
h_end() { : > "$1/handback"; s=$(($(date +%s) - $(cat "$1/start"))); u=; }
h_turns() { :; }
modelof() { :; }
