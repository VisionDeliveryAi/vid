# Purpose: the reader of the per-item lint court (call-cost design §10.3, "No per-item process"; cases/call-cost-loops.sh): it reads
# shell scripts as text and prints each `while read` or `for` loop whose body starts a ViD script or gh. Nothing is run.
#   awk -f call-cost-loops.awk <checks folder>/*.sh      one line a loop, tab-separated:
#     checks/<file>  <function, or - outside one>  <the loop's first line>  <what it starts>
#   the first three are the loop's key: the first line from the loop's own word on, its comment left out, its blanks made one, cut at
#   120 bytes; a second loop of the same key in the file gets ` [2]`. No line number is in it.
#   `lost <TAB> checks/<file> <TAB> <lines>`: the reader could not follow the file's quotes or blocks to its end, so it vouches for none of it
# A start: gh as a command's own word; sh (bash, dash, zsh, ksh) given a file of the folder read, or "$0", or a variable the file sets to
# one; such a file as the command's own word; a name built from a variable (`$HERE/$x.sh`). `exec`, `command`, `env`, `timeout`, `nice`,
# `nohup`, `xargs` and assignments before it are passed over. `.` is no start (no process).
# Functions: a body's calls are followed to any depth, through the file's own functions, those of the ViD files it sources, and, for a
# file that is itself sourced, those of the files that source it and what they source; a function that runs its arguments ("$@") is
# followed into the command it is given.
# Text is no code: comments, quoted text and here-documents, but the $( ) and ` ` the shell runs inside double quotes and an unquoted
# here-document are read. Not seen: a program in quotes (sh -c, eval, trap, awk's system), a script named by a variable the file does
# not set to one (a project's own scripts), and loops of another form (while [ … ], while :, until).
# One stack holds the open blocks and quotes: T the file, L loop, C case, F function, G { }, Q ( ), S $( ), K ` `, D " ", P ${ }, A (( )), H a
# here-document's text, \047 a single quote left open at a line's end.
function bn(p) { sub(/.*\//, "", p); return p }
# vid: the name of the folder's script path p names, else nothing: its folder is checks, `..`, `.` or a variable's, never one under checks/
function vid(p,   a) { a = p; gsub(/[$][{][^}]*[}]/, "$", a); p = a; if (a !~ /\.sh$/) return ""; sub(/\/*[^\/]*$/, "", a); a = bn(a); if (a !~ /[$]/ && a !~ /^(checks|[.]*)$/) return ""; p = bn(p); return (p in NAME || p ~ /[$]/) ? p : "" }
function isname(w) { return w ~ /^[A-Za-z_][A-Za-z0-9_]*$/ }
function isvar(p) { return p ~ /^\$\{?[A-Za-z_][A-Za-z0-9_]*\}?$/ }
function opn(t) { SP++; ST[SP] = t; NW[SP] = 0; AC[SP] = 0; WB[SP] = ""; WS[SP] = 0; WQ[SP] = 0; RD[SP] = 0; PE[SP] = 0; PH[SP] = ""; FN[SP] = ""; CF[SP] = 0; OL[SP] = LN }
function shut() { if (SP > 0) SP-- }
# a block closed: what follows on its line is a redirect, or a word that closes or goes on the block around it
function after(d) { NW[d] = 1; W[d, 1] = "}"; AC[d] = 1 }
# the block of one of these kinds, popped to; a block left open above it, or none, means the reader lost its place
function upto(set,   d) { for (d = SP; d > 0; d--) if (index(set, ST[d])) break; if (d != SP) LOST[FILE] = LOST[FILE] " " LN; if (d) SP = d; return d }
function addw(c, q,   d) { for (d = SP; ST[d] == "D" || ST[d] == "P" || ST[d] == "\047"; d--) ; if (!WS[d]) { WS[d] = 1; WC[d] = AT } if (q) WQ[d] = 1; WB[d] = WB[d] c }
function endw(   w, q) { if (!WS[SP]) return; w = WB[SP]; q = WQ[SP]; WB[SP] = ""; WS[SP] = 0; WQ[SP] = 0; word(w, q, WC[SP]) }
function word(w, q, c,   d, e) { d = SP
  if (RD[d]) { RD[d] = 0; return }
  if (ST[d] == "L" && PH[d] == "list") { if (w == "do" && !q) PH[d] = "body"; return }
  if (ST[d] == "C" && PH[d] == "of") { if (w == "in" && !q) PH[d] = "pat"; return }
  if (ST[d] == "C" && PH[d] == "pat") { if (w == "esac" && !q) { shut(); after(SP) } return }
  if (PF != "" && w != "{") PF = ""
  if (AC[d]) { AC[d] = 0; if (!q && w ~ /^(then|elif|else|fi|do|done|esac|[}])$/) NW[d] = 0 }
  if (!NW[d] && !q) {
    if (w ~ /^(if|then|elif|else|!|time)$/) return
    if (w == "fi") { after(d); return }
    if (w ~ /^(for|while|until)$/) { opn("L"); d = SP; LI[d] = ++LID; LK[LID] = w; LF[LID] = FILE; LL[LID] = LN; LC[LID] = c; PH[d] = (w == "for" ? "list" : "test"); CF[d] = 1
      LFN[LID] = "-"; for (e = d; e > 0; e--) if (ST[e] == "F") { LFN[LID] = FN[e]; break } return }
    if (w == "do") { if (ST[d] == "L") PH[d] = "body"; return }
    if (w == "done") { if (upto("L")) { shut(); after(SP) } return }
    if (w == "case") { opn("C"); PH[SP] = "of"; return }
    if (w == "esac") { if (upto("C")) { shut(); after(SP) } return }
    if (w == "{") { if (PF != "") func_("}"); else opn("G"); return }
    if (w == "}") { if (upto("GF")) { shut(); after(SP) } return } }
  W[d, ++NW[d]] = w; QW[d, NW[d]] = q }
function func_(end) { opn("F"); FN[SP] = PF; FE[SP] = end; DEF[FILE, PF] = 1; PF = "" }
function sepr(op,   d) { d = SP
  if ((ST[d] == "L" && PH[d] == "list") || (ST[d] == "C" && PH[d] != "cmd")) return
  if (op != "\n") PF = ""
  cmd(d); if (ST[d] == "C" && op == ";;") PH[d] = "pat" }
# cmd: the simple command gathered in block d, at its end
function cmd(d,   n, i, j, a) { n = NW[d]; NW[d] = 0; PE[d] = 0; if (AC[d]) { AC[d] = 0; return } if (!n) return
  for (i = 1; i <= n && W[d, i] ~ /^[A-Za-z_][A-Za-z0-9_]*=/; i++) { a = W[d, i]; j = index(a, "="); if (vid(substr(a, j + 1)) != "") SV[FILE, substr(a, 1, j - 1)] = vid(substr(a, j + 1)) }
  run(d, i, n, "") }
# run: the command at words i to n; by, the wrappers it is given to
function run(d, i, n, by,   w, j) {
  for (;; i++) { if (i > n) return; w = W[d, i]
    if (w ~ /^(exec|nohup|builtin)$/) continue
    if (w == "command") { if (W[d, i + 1] ~ /^-[vV]/ && i < n) return; continue }
    if (w == "env") { while (i < n && W[d, i + 1] ~ /^(-|[A-Za-z_][A-Za-z0-9_]*=)/) i++; continue }
    if (w == "nice") { while (i < n && W[d, i + 1] ~ /^-/) if (W[d, ++i] == "-n") i++; continue }
    if (w == "timeout") { while (i < n && W[d, i + 1] ~ /^-/) if (W[d, ++i] ~ /^-[sk]$/) i++; i++; continue }
    if (w == "xargs") { while (i < n && W[d, i + 1] ~ /^-/) if (W[d, ++i] ~ /^-[nLIPsdEa]$/) i++; continue }
    break }
  if (ST[d] == "L" && PH[d] == "test" && CF[d]) { CF[d] = 0; if (w == "read" && LK[LI[d]] == "while") LR[LI[d]] = 1 }
  if (w == "gh") { note(d, by "s:gh"); return }
  if (w == ".") { if (i < n && vid(W[d, i + 1]) in NAME) SRC[FILE] = SRC[FILE] " " bn(W[d, i + 1]); return }
  if (w == "$@") { for (j = d; j > 0; j--) if (ST[j] == "F") { WRAP[FILE, FN[j]] = 1; break } return }
  if (bn(w) ~ /^(sh|bash|dash|zsh|ksh)$/) { for (j = i + 1; j <= n && W[d, j] ~ /^-/; j++) { if (W[d, j] ~ /^-[A-Za-z]*c/) return; if (W[d, j] == "-o") j++ } if (j <= n) file(d, W[d, j], by); return }
  if (isvar(w) || w ~ /\/[^\/]*\.sh$/) { file(d, w, by); return }
  if (!isname(w) || w ~ /^(echo|printf|read|test|cd|set|shift|return|exit|export|unset|eval|trap|wait|local|grep|sed|awk|cat|cut|tr|sort|head|tail|git|rm|mv|cp|mkdir|ls|find|jq|date|wc|touch|comm|join|paste|diff|cmp)$/) return
  note(d, by "c:" w)
  # what a function that runs its arguments may be given: the first start among them, and the names before it
  for (j = i + 1; j <= n; j++) if (!QW[d, j]) { if (W[d, j] ~ /^(gh|sh|bash|dash|exec|env|command|timeout)$/ || W[d, j] ~ /\/[^\/]*\.sh$/) { run(d, j, n, by "w:" w "\001"); return } if (isname(W[d, j])) note(d, by "w:" w "\001c:" W[d, j]) } }
function file(d, p, by) { if (p == "$0") note(d, by "s:" FILE); else if (isvar(p)) { gsub(/[${}]/, "", p); note(d, by "v:" p) } else if (vid(p) != "") note(d, by "s:" vid(p)) }
# note: what the command starts or calls, kept for each loop whose turns run it (its body, a while's own test) and for its function
function note(d, v,   e) { for (e = d; e > 0; e--) { if (ST[e] == "F") { FEV[FILE, FN[e]] = FEV[FILE, FN[e]] "\002" v; return }
    if (ST[e] == "L" && PH[e] != "list") LEV[LI[e]] = LEV[LI[e]] "\002" v } }
function dollar(s, j,   c) { c = substr(s, j + 1, 1)
  if (c == "(" && substr(s, j + 2, 1) == "(") { addw("$(())"); opn("A"); NP[SP] = 2; return j + 2 }
  if (c == "(") { addw("$()"); opn("S"); return j + 1 }
  if (c == "{") { addw("${"); opn("P"); return j + 1 }
  addw("$"); return j }
function tick() { if (ST[SP] == "K") { endw(); cmd(SP); shut() } else { addw("``"); opn("K") } }
function single(s, j,   k) { k = index(substr(s, j + 1), "\047"); if (k) { addw(substr(s, j + 1, k - 1), 1); return j + k } addw(substr(s, j + 1), 1); opn("\047"); return length(s) }
function open_(s, j,   d) { endw(); d = SP; if (ST[d] == "C" && PH[d] == "pat") return j
  if (!NW[d] && substr(s, j + 1, 1) == "(") { W[d, NW[d] = 1] = "(("; opn("A"); NP[SP] = 2; return j + 1 }
  if (NW[d] == 1 && isname(W[d, 1])) { PF = W[d, 1]; NW[d] = 0; PE[d] = 1; return j }
  if (PF != "") func_(")"); else opn("Q"); return j }
function close_(   d) { endw(); d = SP
  if (ST[d] == "C" && PH[d] == "pat") { PH[d] = "cmd"; return }
  if (PE[d]) { PE[d] = 0; return }
  cmd(d); if (ST[d] == "S") { shut(); return } if (ST[d] == "F" && FE[d] == ")") { shut(); after(SP); return }
  if ((d = upto("SQ"))) { shut(); if (ST[d] == "Q") after(SP) } }
# delim: a here-document's end word from j on, taken as written, its quotes off (nothing in it is run); the place of its last character
function delim(s, j,   n, c, q) { n = length(s); HT[++HN] = (substr(s, j, 1) == "-"); HQ[HN] = 0; HW[HN] = ""; if (HT[HN]) j++; while (substr(s, j, 1) ~ /[ \t]/) j++
  for (q = ""; j <= n; j++) { c = substr(s, j, 1)
    if (q != "") { if (c == q) q = ""; else HW[HN] = HW[HN] c; continue }
    if (c == "\"" || c == "\047") { q = c; HQ[HN] = 1 } else if (c == "\\") { HQ[HN] = 1; HW[HN] = HW[HN] substr(s, ++j, 1) } else if (c ~ /[ \t;&|()<>]/) break; else HW[HN] = HW[HN] c }
  return j - 1 }
function redir(s, j,   c, e) { if (WS[SP] && !WQ[SP] && WB[SP] ~ /^[0-9]+$/) { WB[SP] = ""; WS[SP] = 0 } else endw()
  c = substr(s, j, 2); RD[SP] = 1; if (substr(s, j, 3) == "<<<") return j + 2
  if (c == "<<") { RD[SP] = 0; return delim(s, j + 2) }
  return j + (c ~ /^([<>]&|>>|>[|]|<>)$/) }
function line(s,   j, n, c, t, k) { n = length(s)
  for (j = 1; j <= n; j++) { AT = j; c = substr(s, j, 1); t = ST[SP]
    if (t == "\047") { k = index(substr(s, j), "\047"); if (!k) return; shut(); j += k - 1; continue }
    if (t == "D" || t == "H" || t == "P") {
      if (c == "\"" && t != "H") { if (t == "D") shut(); else { addw("", 1); opn("D") } }
      else if (c == "\\") { if (j < n) addw(substr(s, ++j, 1), 1); else return }
      else if (c == "$") j = dollar(s, j)
      else if (c == "`") tick()
      else if (c == "}" && t == "P") { addw(c); shut() }
      else if (c == "\047" && t == "P") { for (k = SP; k > 0 && ST[k] == "P"; k--) ; if (ST[k] == "D" || ST[k] == "H") addw(c); else j = single(s, j) }
      else { match(substr(s, j + 1), /^[^"\\$`}\047]*/); addw(substr(s, j, RLENGTH + 1)); j += RLENGTH }
      continue }
    if (t == "A") { if (c == "(") NP[SP]++; else if (c == ")") { if (!--NP[SP]) shut() } else if (c == "$") j = dollar(s, j); else if (c == "`") tick(); else if (c == "\\") j++; continue }
    if (c == " " || c == "\t") endw()
    else if (c == "#" && !WS[SP]) { CM[FILE, LN] = j; break }
    else if (c == "\047") j = single(s, j)
    else if (c == "\"") { addw("", 1); opn("D") }
    else if (c == "\\") { if (j == n) return; addw(substr(s, ++j, 1), 1) }
    else if (c == "$") j = dollar(s, j)
    else if (c == "`") tick()
    else if (c == ";") { endw(); if (substr(s, j + 1, 1) ~ /[;&]/) { sepr(";;"); j++; if (substr(s, j + 1, 1) == "&") j++ } else sepr(c) }
    else if (c == "&" || c == "|") { endw(); if (substr(s, j + 1, 1) == c) j++; sepr(c) }
    else if (c == "(") j = open_(s, j)
    else if (c == ")") close_()
    else if (c == "<" || c == ">") j = redir(s, j)
    else { match(substr(s, j + 1), /^[^ \t\047"\\$`;&|()<>]*/); addw(substr(s, j, RLENGTH + 1)); j += RLENGTH } }
  if (ST[SP] !~ /[DPHA\047]/) { endw(); sepr("\n") } }
function eof(   d) { if (FILE == "") return; if (SP || HN) { LOST[FILE] = LOST[FILE] " the end"; for (d = 1; d <= SP; d++) LOST[FILE] = LOST[FILE] ", " ST[d] " open from line " OL[d] } }
BEGIN { for (i = 1; i < ARGC; i++) NAME[bn(ARGV[i])] = 1 }
FNR == 1 { eof(); FILE = bn(FILENAME); SP = -1; opn("T"); HN = 0; HI = 0; PF = "" }
{ sub(/\r$/, ""); LN = FNR
  if (HI) { t = $0; if (HT[HI]) sub(/^\t+/, "", t); if (t == HW[HI]) { SP = HB; if (++HI > HN) HI = HN = 0; else opn("H") } else if (!HQ[HI]) line($0); next }
  k = LID; line($0); for (k++; k <= LID; k++) LT[k] = (CM[FILE, LN] > LC[k] ? substr($0, LC[k], CM[FILE, LN] - LC[k]) : substr($0, LC[k]))
  if (HN && ST[SP] !~ /[DPA\047]/) { HI = 1; HB = SP; opn("H") } }
# add: the list s with t's names added once each, a name a line; what(file, note): the scripts it comes to
function add(s, t,   m, z, A) { m = split(t, A, "\n"); for (z = 1; z <= m; z++) if (A[z] != "" && !index("\n" s, "\n" A[z] "\n")) s = s A[z] "\n"; return s }
function homes(f, v,   m, z, A, s) { s = home(f, v); if (s != "" || !(f in UP)) return s; m = split(UP[f], A, " "); for (z = 1; z <= m; z++) if ((s = home(A[z], v)) != "") { if (!index(" " HS " ", " " s " ")) HS = HS " " s } s = HS; HS = ""; return s }
function home(f, v,   m, z, A) { if ((f, v) in DEF) return f; m = split(SL[f], A, " "); for (z = 1; z <= m; z++) if ((A[z], v) in DEF) return A[z]; return "" }
function what(f, v,   k, g, j, w, A, m, z, s) { k = substr(v, 1, 1); v = substr(v, 3)
  if (k == "s") return v "\n"
  if (k == "v") return ((f, v) in SV ? SV[f, v] "\n" : "")
  if (k == "w") { j = index(v, "\001"); w = substr(v, 1, j - 1); m = split(homes(f, w), A, " "); for (z = 1; z <= m; z++) if ((A[z], w) in WRAP) return what(f, substr(v, j + 1)); return "" }
  m = split(homes(f, v), A, " "); s = ""; for (z = 1; z <= m; z++) s = add(s, CL[A[z], v] ""); return s }
function via(v) { sub(/.*\001/, "", v); return substr(v, 1, 1) == "c" ? substr(v, 3) : "" }
END { eof()
  for (f in NAME) { s = " " f " "; n = split(SRC[f], A, " "); for (i = 1; i <= n; i++) if (!index(s, " " A[i] " ")) { s = s A[i] " "; SL[f] = SL[f] " " A[i]; m = split(SRC[A[i]], B, " "); for (j = 1; j <= m; j++) A[++n] = B[j] } }
  for (f in NAME) { n = split(SL[f], A, " "); for (i = 1; i <= n; i++) UP[A[i]] = UP[A[i]] " " f }
  do { more = 0; for (k in FEV) { split(k, K, SUBSEP); s = CL[k]; m = split(FEV[k], E, "\002"); for (z = 2; z <= m; z++) s = add(s, what(K[1], E[z])); if (s != CL[k]) { CL[k] = s; more = 1 } } } while (more)
  for (i = 1; i <= LID; i++) { if (LK[i] != "for" && !LR[i]) continue
    s = ""; m = split(LEV[i], E, "\002"); for (z = 2; z <= m; z++) if (via(E[z]) == "") s = add(s, what(LF[i], E[z]))
    gsub(/\n/, ", ", s); sub(/, $/, "", s); split("", V)
    for (z = 2; z <= m; z++) { v = via(E[z]); if (v == "" || v in V) continue; t = what(LF[i], E[z]); if (t == "") continue; V[v] = 1; gsub(/\n/, ", ", t); sub(/, $/, "", t); s = s (s == "" ? "" : "; ") t " (through " v ")" }
    if (s == "") continue
    t = LT[i]; gsub(/[ \t]+/, " ", t); t = substr(t, 1, 120); sub(/[\200-\377]+$/, "", t); sub(/ $/, "", t)
    key = "checks/" LF[i] "\t" LFN[i] "\t" t; if (++N[key] > 1) key = key " [" N[key] "]"
    print key "\t" s (at ? "\t" LF[i] ":" LL[i] : "") }
  for (f in LOST) print "lost\tchecks/" f "\t" LOST[f] }
