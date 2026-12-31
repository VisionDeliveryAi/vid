# Purpose: the watch board's one parse (BL-B5, from ENGINEERS-WATCH EW-4.7 and EW-6), awk functions read by every program that turns
# the board's body (`next-page.sh board`, the form line for line) into the consoles' `board` JSON: checks/watch.sh's build (the DevAgent
# console, .vid-watch/console.json) and checks/next-page.sh console (ViD's console, .vid/face/console.json). Each prepends this file to
# its own program text; neither defines these functions again. bdparse(<body, its lines joined by \036>) sets the board's globals, line
# for line (watcher, team-lead, run, as-of, counts, now, next, item, stage, step — its DevAgent and its wait at its end —, question, done), which watch.sh's own cards read too;
# bdjson(<title>) gives the board's object, its title the caller's; a stage whose name is no number has "n":null. Helpers here too, the same in both programs: tr, hasw, addw, js
# (a value on one line), jb, jarr, mon, dayof, timeof; staysopen(<ViD's words of a question>), whether it was answered and stays open on purpose (queue.sh's own
# words, p_items: a production yes declined), so that it waits for nobody: not among the words of what waits, nor the first of it, though the board has it open.
# serves: both
function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function hasw(l, x) { return index(" " l " ", " " x " ") > 0 }
function addw(l, x) { if (x == "" || hasw(l, x)) return l; return (l == "" ? x : l " " x) }
function js(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/[\t\036\037\r\n]/, " ", s); gsub(/[\001-\010\013\014\016-\035]/, "", s); return "\"" s "\"" }
function jb(x) { return x ? "true" : "false" }
function jarr(s, sep,   a, n, i, o) { if (s == "") return "[]"; n = split(s, a, sep); o = ""; for (i = 1; i <= n; i++) o = o (i > 1 ? "," : "") js(a[i]); return "[" o "]" }
function mon(m) { return substr("JanFebMarAprMayJunJulAugSepOctNovDec", (m - 1) * 3 + 1, 3) }
function dayof(t) { return (t == "") ? "" : ((substr(t, 9, 2) + 0) " " mon(substr(t, 6, 2) + 0)) }
function staysopen(w) { return index(w, "declined: the owner may still say yes") > 0 }
function timeof(t) { return substr(t, 12, 5) }
# the board (EW-4.7): its lines, line for line
function bdparse(body,   n, a, i, x, k, v, m, g, lg, j, id) {
  NBQ = 0; NBS = 0; NBST = 0; NBD = 0; NBN = 0; NBX = 0; NBI = 0
  n = split(body, a, "\036"); for (i = 1; i <= n; i++) { x = a[i]; k = x; sub(/:.*/, "", k); v = substr(x, length(k) + 3)
    if (k == "watcher") { m = split(v, g, / [|] /); lg = tr(g[1]); WL[lg] = 1; for (j = 2; j <= m; j++) { if (g[j] ~ /^devagent: /) WDV[lg] = substr(g[j], 11); if (g[j] ~ /^modules: /) WMD[lg] = tr(substr(g[j], 10)); if (tr(g[j]) == "project: yes") WPJ[lg] = 1 } }
    else if (k == "team-lead") LEAD = tr(v); else if (k == "run") BRUN = v; else if (k == "as-of") BASOF = v; else if (k == "counts") BCNT = v
    else if (k == "now") BNOW[++NBN] = v; else if (k == "next") BNX[++NBX] = v; else if (k == "item") BIT[++NBI] = v
    else if (k == "stage") { m = split(v, g, / [|] /); NBST++; BSN[NBST] = tr(g[1]); BSNM[NBST] = tr(g[2]); BSS[NBST] = tr(g[3]); BSR[NBST] = tr(g[4]); BSF[NBST] = tr(g[5]) }
    else if (k == "step") { m = split(v, g, / [|] /); id = tr(g[1]); NBS++; BSI[NBS] = id; BSTG[id] = tr(g[2]); sub(/^stage /, "", BSTG[id]); BSNA[id] = tr(g[3])
      x = tr(g[4]); sub(/^modules: */, "", x); STMOD[id] = x; x = tr(g[5]); sub(/^builds-on: */, "", x); gsub(/,/, " ", x); if (x != "-") BO[id] = tr(x); else BO[id] = ""
      x = tr(g[6]); sub(/^wave /, "", x); BSW[id] = x; BSSt[id] = tr(g[7]); x = tr(g[8]); sub(/^#/, "", x); BST[id] = (x == "-" ? "" : x); x = tr(g[9]); sub(/^#/, "", x); BSP[id] = (x == "-" ? "" : x)
      x = tr(g[10]); sub(/^devagent: */, "", x); BSDV[id] = (x == "-" ? "" : x); x = tr(g[11]); sub(/^waits: */, "", x); BSWT[id] = (x == "-" ? "" : x) }
    else if (k == "question") { m = split(v, g, / [|] /); NBQ++; BQ[NBQ] = tr(g[1]); BQA[NBQ] = tr(g[2]); BQR[NBQ] = tr(g[3]) }
    else if (k == "done") { m = split(v, g, / [|] /); NBD++; BDT[NBD] = tr(g[1]); BDW[NBD] = tr(g[2]) } } }
# the board's object, after bdparse, its title the caller's
function bdjson(title,   i, j, k, n, a, g, s, y, o, w, ws, ow, wf, R) {
  n = split(BCNT, a, / [|] /); for (i = 1; i <= n; i++) { y = tr(a[i])
    if (y ~ /^stage /) { split(y, g, " "); BC["stage"] = g[2]; BC["stageOf"] = g[4]; sub(/-/, "–", BC["stageOf"]) }
    else if (y ~ /^stages closed /) { split(y, g, " "); BC["stagesClosed"] = g[3]; BC["stages"] = g[5] } else if (y ~ /^steps closed /) { split(y, g, " "); BC["stepsClosed"] = g[3]; BC["steps"] = g[5] }
    else if (y ~ /^tickets /) { split(y, g, /[ ()]+/); BC["tickets"] = g[2]; BC["ticketsOpen"] = g[3] } else if (y ~ /^merged /) BC["merged"] = substr(y, 8); else if (y ~ /^rows accepted /) BC["rowsAccepted"] = substr(y, 15)
    else if (y ~ /^waiting /) BC["waiting"] = substr(y, 9); else if (y ~ /^devagents /) BC["devagents"] = substr(y, 11) }
  wf = ""; for (i = 1; i <= NBQ; i++) if (BQR[i] == "waiting" && wf == "" && !staysopen(BQA[i])) wf = BQ[i]
  R = "{\"title\":" js(title) ",\"run\":" js(BRUN) ",\"asOf\":" js(BASOF) ",\"counts\":{\"stage\":" js(BC["stage"]) ",\"stageOf\":" js(BC["stageOf"])
  for (k = 1; k <= 8; k++) { split("stagesClosed stages stepsClosed steps tickets ticketsOpen merged rowsAccepted waiting", g, " "); R = R ",\"" g[k] "\":" (BC[g[k]] + 0) }
  R = R ",\"waiting\":" (BC["waiting"] + 0) ",\"waitingFirst\":" js(wf) ",\"devagents\":" jarr(BC["devagents"], " ") "}"
  o = ""; for (i = 1; i <= NBN; i++) o = o (i > 1 ? "\001" : "") BNOW[i]; R = R ",\"now\":" jarr(o, "\001"); o = ""; for (i = 1; i <= NBX; i++) o = o (i > 1 ? "\001" : "") BNX[i]; R = R ",\"next\":" jarr(o, "\001")
  o = ""; for (i = 1; i <= NBQ; i++) if (BQR[i] == "waiting" && !staysopen(BQA[i])) o = o (o == "" ? "" : "\001") BQ[i] " " BQA[i]; for (i = 1; i <= NBI; i++) { split(BIT[i], g, / [|] /); o = o (o == "" ? "" : "\001") tr(g[3]) } R = R ",\"waitingWords\":" jarr(o, "\001")
  R = R ",\"stages\":["; for (i = 1; i <= NBST; i++) { s = BSN[i]; k = 0; for (j = 1; j <= NBS; j++) if (BSTG[BSI[j]] == s) k++
    w = BSS[i]; R = R (i > 1 ? "," : "") "{\"n\":" (s ~ /^[0-9]+$/ ? s + 0 : "null") ",\"name\":" js(BSNM[i]) ",\"state\":" js(w) ",\"steps\":" k ",\"rung\":" (BSR[i] + 0) ",\"facts\":" jarr(BSF[i], "; ") ",\"waves\":["
    ws = ""; for (j = 1; j <= NBS; j++) if (BSTG[BSI[j]] == s && !hasw(ws, BSW[BSI[j]])) ws = addw(ws, BSW[BSI[j]]); n = split(ws, a, " ")
    for (k = 1; k <= n; k++) { R = R (k > 1 ? "," : "") "{\"wave\":" (a[k] + 0) ",\"steps\":["; ow = 0
      for (j = 1; j <= NBS; j++) { y = BSI[j]; if (BSTG[y] != s || BSW[y] != a[k]) continue
        R = R (ow++ ? "," : "") "{\"id\":" js(y) ",\"name\":" js(BSNA[y]) ",\"ticket\":" (BST[y] == "" ? "null" : BST[y]) ",\"state\":" js(BSSt[y]) ",\"after\":" js(BSWT[y] ~ /^after / ? substr(BSWT[y], 7) : "")
        R = R ",\"group\":" js(BSSt[y] ~ /^(closed|merged)$/ ? "done" : BSSt[y] ~ /^(building|asking)$/ ? "ongoing" : "not started") ",\"devagent\":" js(BSDV[y]) ",\"waits\":" js(BSWT[y]) "}" } R = R "]}" } R = R "]}" } R = R "]"
  R = R ",\"questions\":["; for (i = 1; i <= NBQ; i++) R = R (i > 1 ? "," : "") "{\"q\":" js(BQ[i]) ",\"asked\":" js(BQA[i]) ",\"ruling\":" js(BQR[i]) ",\"open\":" jb(BQR[i] == "waiting") "}"
  R = R "],\"done\":["; for (i = NBD; i >= 1; i--) R = R (i < NBD ? "," : "") "{\"day\":" js(dayof(BDT[i])) ",\"time\":" js(timeof(BDT[i])) ",\"text\":" js(BDW[i]) "}"; R = R "],\"doneMore\":0}"
  return R }
