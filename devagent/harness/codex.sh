# Purpose: DevAgent on Codex: all that is this tool's own, sourced by dm.sh, whose head says what each function is for. Never run alone.
# Its agents run in a Codex conversation alone (agents: conversation), so h_start and the log's readers are not here.
# serves: dev side
MODEL0=gpt-6-astra   # for a note with no model:
h_model() { case $1 in *[!a-z0-9.-]*) return 1 ;; gpt-[a-z0-9]*) ;; *) return 1 ;; esac; }
h_open() { echo "codex -m $1 -c model_reasoning_effort=$2 -s danger-full-access"; }
h_ready() { [ "$1" != command ] || miss 'agents: conversation: on Codex, DevAgent runs in its conversation alone'
  [ -z "${CODEX_SANDBOX:-}${CODEX_SANDBOX_NETWORK_DISABLED:-}" ] || miss 'full access for this Codex conversation: its sandbox stops git commits, GitHub and Docker'; }
h_here() { echo "Codex: read $ROOT/devagent/harness/codex.md whole now; it says what to use where a file names a tool of Claude Code"; }
h_start() { echo 'on Codex an agent is a helper of the conversation: agents: conversation' >&2; exit 1; }
h_end() { : > "$1/handback"; s=$(($(date +%s) - $(cat "$1/start"))); u=; }
h_turns() { :; }
modelof() { :; }
