# Purpose: ViD's guard on a helper's deletions (INIT-FIXES-6, part 1) — read by hooks/waits.sh, never run alone. A helper once cleaned up
# in the computer's shared folder by a pattern of three characters, and nobody could say what else went; a deletion cannot be taken back.
#   vid_guarded   after kread and vid_near: exit 0 when the call is in a ViD project, a worktree of its run, or a DevAgent work folder
#                 (dm-note.txt); no process.
#   vid_deletes   after vid_guarded, with the command in $C: prints the documented deny output, exit 0, when a helper's command
#                 deletes outside its project; exit 1 for anything else, an error or an unreadable place among it.
# DELS prints the places a command deletes, one a line, a relative one as seen from the call's cwd: the operands of rm, rmdir and unlink
# where each is a simple command's word, and the places of a find with -delete, -exec rm or a pipe into xargs rm; so docker rm, git rm,
# a comment, quoted data, a redirection and an option are none. It reads into $( ), ( ), backticks, eval, a shell's -c text and a
# here-document a shell runs. A place is taken from the last literal cd before it. ~, $HOME and $TMPDIR are read; a place with another
# variable or a substitution in it is not printed: the guard claims no more than what it can read.
# Allowed: the project, the run's home, its worktrees, a DevAgent work folder, Claude Code's own scratch folder, and the two folders ViD
# makes for a helper in the temporary folder, vid-walk.* and vid-ask.*. A link on the way is followed, the link itself is not.
DELS='
function bn(w) { sub(/.*\//, "", w); return w }
function isrm(w) { w = bn(w); return w == "rm" || w == "rmdir" || w == "unlink" }
function take(v, t) { V = V v; T = T t; HW = 1 }
function at(p) { if (p == "" || index(p, U)) return U; if (p ~ /^\//) return p; return index(CD, U) ? U : (CD == "" ? p : CD "/" p) }
function out(p) { p = at(p); if (index(p, U)) return; gsub(/[\001-\037]/, "?", p); print p }
function assign(w,   k) { if (!index(w, "=")) return; k = w; sub(/=.*/, "", k); if (k in E) E[k] = substr(w, length(k) + 2) }
function text(s,   a, b, c) { a = S; b = I; c = N; S = s; I = 1; N = length(s); run(""); S = a; I = b; N = c }
function ops(W, i,   o) { for (; i <= NW; i++) { if (!o && W[i] == "--") o = 1; else if (o || W[i] !~ /^-./) out(W[i]) } }
function dollar(dq,   c, j, n) { c = substr(S, I + 1, 1)
  if (c == "(") { I += 2; j = I; run(")"); take(U, "$(" substr(S, j, I - j)); return }
  if (c == "\047" && !dq) { for (j = I + 2; j <= N && substr(S, j, 1) != c; j++) if (substr(S, j, 1) == "\\") j++; I = j + 1; take(U, U); return }
  if (c == "{") { j = index(substr(S, I, 4096), "}"); if (!j) j = 2; n = substr(S, I + 2, j - 3) }
  else { n = substr(S, I + 1, 256); if (match(n, /^[A-Za-z_][A-Za-z0-9_]*/)) { n = substr(n, 1, RLENGTH); j = RLENGTH + 1 } else if (c ~ /[0-9@*#?$!-]/) j = 2; else { take("$", "$"); I++; return } }
  take((n in E) ? E[n] : U, substr(S, I, j)); I += j }
function endw(W, X) { if (!HW) return; if (SK > 1) { H[++NH] = V; HC[NH] = CN; HT[NH] = SK } else if (!SK) { W[++NW] = V; X[NW] = T } SK = 0; V = T = ""; HW = 0 }
# one simple command ended: what it deletes, where it goes, what it runs
function endc(W, X, pipe,   i, j, w, d, s) {
  if (PT && NW && W[1] == "esac") PT = 0
  if (PT || MUTE) { NW = 0; return }
  for (i = 1; i <= NW; i++) { w = W[i]; if (w == "function") { FD = 1; i++; continue } if (w == "{") { BS[++NB] = FD ? CD : ""; BF[NB] = FD; FD = 0 } else if (w == "}" && NB) { if (BF[NB]) CD = BS[NB]; NB-- }
    if (w ~ /^[A-Za-z_][A-Za-z0-9_]*=/) continue; else if (bn(w) in PRE) { while (W[i + 1] ~ /^-|^[0-9.]+[smhd]?$/ && i < NW) i++ } else if (!(w in LEAD)) break }
  if (i > NW) for (j = 1; j <= NW; j++) assign(W[j])   # with a command after it, an assignment holds for it alone
  w = i > NW ? "" : bn(W[i]); i++
  if (isrm(w)) ops(W, i)
  else if (w == "case") PT = 1
  else if (w == "cd" || w == "pushd" || w == "popd") { while (i <= NW && W[i] ~ /^-./) i++; CD = i <= NW ? (W[i] == "-" ? U : at(W[i])) : (w == "cd" ? E["HOME"] : U) }
  else if (w == "export" || w == "readonly" || w == "local" || w == "declare" || w == "typeset") { for (; i <= NW; i++) assign(W[i]) }
  else if (w == "eval") { s = ""; for (; i <= NW; i++) s = s " " X[i]; text(s) }
  else if (w ~ /^(ba|z|da)?sh$/) { s = 1
    for (; i <= NW; i++) { if (W[i] ~ /^-[A-Za-z]*c$/) { s = 0; if (i < NW) text(X[i + 1]); break } if (W[i] ~ /^[-+][A-Za-z]*o$/) i++; else if (W[i] !~ /^[-+]/) { s = 0; break } else if (W[i] ~ /^-[a-z]*s/) break }
    if (s) for (j = PL; j <= CN; j++) SH[j] = 1 }
  else if (w == "find") { d = ""; while (i <= NW && W[i] ~ /^-[HLPEXdsx]+$/) if (W[i++] ~ /[HL]/) d = "/"; s = ""   # -L, -H: into a link
    for (; i <= NW && W[i] !~ /^[-(!]/; i++) s = s at(W[i]) d "\n"
    if (s == "") s = at(".") "\n"
    d = 0; for (; i <= NW; i++) if (W[i] ~ /^-(i?(name|path|regex|wholename|lname)|newer.*|samefile)$/) i++; else if (W[i] == "-delete" || (i < NW && W[i] ~ /^-(exec|ok)(dir)?$/ && isrm(W[i + 1]))) d = 1
    if (d) places(s); PF = PF s }
  else if (w == "xargs") { while (i <= NW && W[i] ~ /^-/) { if (W[i] ~ /^-[EIJLPRSadns]$/) i++; i++ }
    if (i <= NW && isrm(W[i])) { places(PF); ops(W, i + 1) } }
  NW = 0; CN++; if (!pipe) { PF = ""; PL = CN } }
function inpat(W,   k) { for (k = 1; k <= NW; k++) if (W[k] == "case") return 1; return 0 }
function places(s,   A, n, i) { n = split(s, A, "\n"); for (i = 1; i < n; i++) if (!index(A[i], U)) { gsub(/[\001-\037]/, "?", A[i]); print A[i] } }
# the shell text from I on, to its end or to the closing sign of a substitution
function run(end,   W, X, CS, ES, ET, c, d, j, k, l, b, np, nb, lc, v0, t0, h0, n0, s0, c0, p0, e0, f0, q0) { nb = NH; e0 = E["HOME"]; f0 = E["TMPDIR"]; q0 = PT; PT = 0; lc = CD
  v0 = V; t0 = T; h0 = HW; n0 = NW; s0 = SK; c0 = CD; p0 = PF; V = T = PF = ""; HW = NW = SK = 0
  while (I <= N) { c = substr(S, I, 1); d = substr(S, I + 1, 1)
    if (c ~ /[()]/ && (PT || inpat(W)) && (NW ? W[1] : V) != "esac") { V = T = ""; HW = NW = 0; PT = c == "("; I++; continue }
    if (c == end && !np) { I++; break }
    if (c == "\\") { I += 2; if (d != "\n") take(d, d) }
    else if (c == "\047") { j = index(substr(S, I + 1), c); if (!j) j = N; b = substr(S, I + 1, j - 1); take(b, b); I += j + 1 }
    else if (c == "\"") { take("", ""); I++
      while (I <= N && (c = substr(S, I, 1)) != "\"") { d = substr(S, I + 1, 1)
        if (c == "\\") { I += 2; if (index("$`\"\\", d)) take(d, d); else if (d != "\n") take(c d, c d) }
        else if (c == "$") dollar(1); else if (c == "`") { I++; run(c); take(U, U) } else { match(substr(S, I, 1024), /^[^"\\$`]+/); b = substr(S, I, RLENGTH); take(b, b); I += RLENGTH } }
      I++ }
    else if (c == "$") dollar(0)
    else if (c == "`") { I++; run(c); take(U, U) }
    else if (c == "~" && !HW && d ~ /^[\/ \t\n;&|)]?$/) { take(E["HOME"], c); I++ }
    else if (c == "~" && !HW) { take(U, c); I++ }
    else if (c == "#" && !HW) { while (I <= N && substr(S, I, 1) != "\n") I++ }
    else if (c ~ /[ \t\r]/) { endw(W, X); I++ }
    else if (c == "\n") { endw(W, X); endc(W, X, 0); lc = CD; I++
      for (k = nb + 1; k <= NH; k++) { b = ""
        while (I <= N) { j = index(substr(S, I, 1024), "\n"); if (!j) j = index(substr(S, I), "\n"); if (!j) j = N - I + 2; l = substr(S, I, j - 1); I += j; if (HT[k] == 3) sub(/^\t+/, "", l); if (l == H[k]) break; if (HC[k] in SH) b = b l "\n" }
        if (b != "") text(b) }
      NH = nb }
    else if (c == "&" && d == ">") { endw(W, X); I++ }
    else if (c ~ /[;&|]/) { endw(W, X); endc(W, X, c == "|" && d != "|"); if (c == "&" && d != "&") CD = lc; if (c == ";" || (c == "&" && d != "&")) lc = CD; if (c == ";" && d == ";") PT = 1; I += (d == c || (c == "|" && d == "&")) ? 2 : 1 }
    else if (c == "(" && V ~ /[=]$/) { I++; j = MUTE; MUTE = 1; run(")"); MUTE = j; take(U, U) }
    else if (c == "(" && d == "(" && !HW && (j = index(substr(S, I), "))"))) I += j + 1
    else if (c == "(" && substr(S, I, 16) ~ /^\([ \t]*\)/) { V = T = ""; HW = NW = 0; FD = 1; I += index(substr(S, I, 16), ")") }
    else if (c == "(") { endw(W, X); endc(W, X, 0); CS[++np] = CD; ES[np] = E["HOME"]; ET[np] = E["TMPDIR"]; I++ }
    else if (c == ")") { endw(W, X); endc(W, X, 0); if (np) { CD = CS[np]; E["HOME"] = ES[np]; E["TMPDIR"] = ET[np--] } I++ }
    else if (c ~ /[<>]/) { if (V ~ /^[0-9]+$/) { V = T = ""; HW = 0 } else endw(W, X)
      if (d == "(") { I += 2; run(")"); take(U, U) }
      else if (c == "<" && d == "<" && substr(S, I + 2, 1) != "<") { I += 2; SK = 2; if (substr(S, I, 1) == "-") { I++; SK = 3 } }
      else { I++; while (substr(S, I, 1) ~ /[<>&|]/ && I <= N) I++; SK = 1 } }
    else { take(c, c); I++ } }
  endw(W, X); endc(W, X, 0); V = v0; T = t0; HW = h0; NW = n0; SK = s0; CD = c0; PF = p0; NH = nb; E["HOME"] = e0; E["TMPDIR"] = f0; PT = q0 }
BEGIN { RS = "\001"; U = "\002"; E["HOME"] = ENVIRON["HOME"]; E["TMPDIR"] = ENVIRON["TMPDIR"]; for (k in E) if (E[k] == "") E[k] = U; CN = PL = 1
  n = split("nohup exec command builtin env sudo time nice timeout", A, " "); for (i = 1; i <= n; i++) PRE[A[i]] = 1
  n = split("! { } if then elif else while until do", A, " "); for (i = 1; i <= n; i++) LEAD[A[i]] = 1 }
{ S = $0; I = 1; N = length(S); run("") }'

# vid_real <path>: the path with each link on the way followed and each .. taken, a last name kept as it is; no process
vid_real() { ( set -f; _e=''; case $1 in */|*/.|*/..) _e=1 ;; esac; IFS=/; set -- $1; _d=''
  while [ $# -gt 0 ]; do _c=$1; shift
    case $_c in ''|.) continue ;; ..) _d=${_d%/*}; continue ;; esac
    _d=$_d/$_c; if [ -L "$_d" ] && { [ $# -gt 0 ] || [ -n "$_e" ]; }; then _d=$(cd "$_d" && pwd -P || printf %s "$_d"); [ "$_d" != / ] || _d=''; fi
  done; printf '%s\n' "${_d:-/}" ); }
vid_in() { while IFS= read -r _r; do case $_r in ''|/) ;; *) case "$1/" in "$_r"/*) return 0 ;; esac ;; esac; done <<EOF
$ROOTS
EOF
  return 1; }
vid_guarded() {
  _dm=''; _w=$VID_CW; while [ -n "$_w" ]; do [ ! -f "$_w/dm-note.txt" ] || _dm=$_w; [ ! -d "$_w/.vid" ] || break; _w=${_w%/*}; done
  [ -n "$_dm" ] || [ ! -f "${CLAUDE_PROJECT_DIR:-/}/dm-note.txt" ] || _dm=$(cd "$CLAUDE_PROJECT_DIR" && pwd -P)
  [ -n "$_dm" ] || vid_reach "$VID_CW"; }
vid_deletes() {
  _l=$(printf '%s' "$C" | awk "$DELS") && [ -n "$_l" ] || return 1
  _t=$(vid_real "${TMPDIR:-/tmp}/"); _wt=$(vid_real "${VID_WALK_TMP:-/tmp}/"); _pj=''; [ ! -d "${CLAUDE_PROJECT_DIR:-/}/.vid" ] || _pj=$(cd "$CLAUDE_PROJECT_DIR" && pwd -P)
  ROOTS="$_dm
$_w
$_pj
$(vid_real "${J_scratchpad_dir:-/}/")"; _all=''
  while IFS= read -r _o; do
    case $_o in /*) _p=$(vid_real "$_o") ;; *) _p=$(vid_real "$VID_CW/$_o") ;; esac; [ -n "$_p" ] || continue
    case $_p in "$_t"/vid-walk.*|"$_wt"/vid-walk.*|"$_t"/vid-ask.*|/tmp/vid-walk.*|/tmp/vid-ask.*|/private/tmp/vid-walk.*|/private/tmp/vid-ask.*) continue ;; esac
    [ -n "${J_scratchpad_dir:-}" ] || case $_p in /tmp/claude-*/scratchpad/*|/private/tmp/claude-*/scratchpad/*) continue ;; esac
    vid_in "$_p" && continue
    # not beside the call: the run's home and every worktree of it, asked once
    if [ -z "$_all" ]; then _all=1; _h=$(vid_home "$VID_CW"); ROOTS="$ROOTS
$_h
$(for _r in "$_h" "$VID_CW"; do [ -z "$_r" ] || git -C "$_r" worktree list --porcelain 2>/dev/null; done | sed -n 's/^worktree //p')"; vid_in "$_p" && continue; fi
    _s="$_dm/agents/<your id>/tmp"; [ -n "$_dm" ] || { vid_tree "${_h:-$_w}"; _s=$VID_T/.vid/tmp/$J_agent_id; }
    _m="ViD: refused — $_o lies outside the project. A helper deletes in the project or worktree it works in, in its own folder, $_s/, and in a folder its task gave it, nowhere else. Leave the rest as it is, and say in your return what is left there."
    printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$(jesc "$_m")"; return 0
  done <<EOF
$_l
EOF
  return 1
}
