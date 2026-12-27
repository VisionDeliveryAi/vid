#!/bin/sh
# Purpose: which tool this conversation runs in, asked in one place (docs/specs/SPEC-ON-CODEX-SPEC.md, R1, R13, R14). CLAUDECODE set is
# Claude Code, also where Codex's name is set too (a program Claude Code started is its own); else CODEX_THREAD_ID set is Codex; else none.
# A script sources it by a line of its own, `_t=${0%/*}/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"`, so one copied without it runs as before.
# Sourced, it sets vid_tool, claude, codex or none, and vid_wrote, the name in a change's `tool:` line, claude-code or other. In Codex it
# gives an empty CLAUDE_CODE_SESSION_ID the conversation's name, CODEX_THREAD_ID (a helper's own there, or the conversation's: helpers do
# not commit), and exports it. In Codex there is no address to ask about for private pages, the other company's reader is none, Claude
# Code's settings are not asked about, and a sitting gets its page; each script that asks says so where it does.
# Usage: sh checks/lib/tool.sh ready       in Codex, a line for each thing the spec part needs and is refused: the network, writing in .git
#        sh checks/lib/tool.sh spec-here   what this folder is for a change to the spec made in Codex: `spec-here: <empty|folder|own|
#                                          delivery|built|init> — <why, and what to do>`
# serves: both
if [ -n "${CLAUDECODE:-}" ]; then vid_tool=claude; vid_wrote=claude-code
elif [ -n "${CODEX_THREAD_ID:-}" ]; then vid_tool=codex; vid_wrote=other
  if [ -z "${CLAUDE_CODE_SESSION_ID:-}" ]; then CLAUDE_CODE_SESSION_ID=$CODEX_THREAD_ID; export CLAUDE_CODE_SESSION_ID; fi
else vid_tool=none; vid_wrote=other; fi
case ${0##*/}:${1:-} in
  tool.sh:ready) [ "$vid_tool" = codex ] || exit 0
    _tw='The questions can start now; allow it when Codex asks, or before the first approval. To allow it for good, in the file config.toml of Codex, under [sandbox_workspace_write]:'
    if command -v curl > /dev/null 2>&1 && ! curl -s -o /dev/null --max-time 8 https://api.github.com 2> /dev/null; then echo "Codex may not reach GitHub from this conversation. $_tw network_access = true"; fi
    # a folder with no repository yet: Codex guards the .git it would get as well
    if _tg=$(git rev-parse --absolute-git-dir 2> /dev/null); then ( : > "$_tg/vid-ready.$$" ) 2> /dev/null && rm -f "$_tg/vid-ready.$$" && _tg=''
    else _tg=$(pwd -P)/.git; mkdir "$_tg" 2> /dev/null && rmdir "$_tg" && _tg=''; fi
    [ -z "$_tg" ] || echo "Codex may not write in this project's .git folder, where each approval is kept. $_tw writable_roots = [\"$_tg\"]"
    exit 0 ;;
  tool.sh:spec-here) _ts() { echo "spec-here: $1"; exit 0; }
    cd "$(git rev-parse --show-toplevel 2> /dev/null || pwd -P)" || exit 1; _td=$(pwd -P)
    [ ! -f .vid/spec-folder ] || _ts 'folder — the spec opened from GitHub to change it: go on, up to handing the change in'
    ! grep -q '^mode:[[:space:]]*tickets[[:space:]]*$' .vid/RUN-STATE.md 2> /dev/null || _ts "delivery — this folder plans and delivers the product, in Claude Code. Make the change in an empty folder: type the same command there, with the spec's repository, <owner/name>"
    # an init not at its end: its own steps bring checks/, so nothing is refreshed, marked or committed before them
    ! awk '/^stage name=init .*state=start( |$)/ { o = 1 } /^stage name=init .*state=end( |$)/ { o = 0 } END { exit !o }' .vid/metrics-events 2> /dev/null || _ts "init — an init is under way here: go on inside it, or type \$vid:vid-init to go on with one that stopped; no refresh and no mark"
    [ -f PRD.md ] || _ts 'empty — no spec is here. To change one, type the command with its repository, <owner/name>, in an empty folder (checks/github.sh change-open opens it there); for a new product, $vid:vid-init'
    # code: a file under a product path of CLAUDE.md, or, with none named, any that a spec does not hold
    _tp=$(sed -n '/^```vid-placement/,/^```$/p' CLAUDE.md 2> /dev/null | sed '1d;$d; s/[[:space:]]*$//' | grep . || :)
    _tc=$(git ls-files --cached --others --exclude-standard 2> /dev/null | P=$_tp awk 'BEGIN { n = split(ENVIRON["P"], p, "\n") }
      /\.md$/ || /^(checks|design|tests\/golden)\// || /^\./ { next } n { for (i = 1; i <= n; i++) if (p[i] != "" && index($0, p[i]) == 1) { print; exit } next } { print; exit }')
    if [ -n "$_tc" ] || [ -f .vid/RUN-STATE.md ]; then _ts "built — this product is planned or built on this computer without GitHub, and a change here goes straight on into building: type the same command in Claude Code, in $_td"; fi
    _ts 'own — the spec was made here and is not planned: go on, up to the commit of the spec; no test and no code is written' ;;
  tool.sh:*) echo 'ViD tool: usage — sh checks/lib/tool.sh ready | spec-here' >&2; exit 2 ;;
esac
