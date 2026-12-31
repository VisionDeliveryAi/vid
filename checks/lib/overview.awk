# Purpose: overview.sh's one reading of the facts and of OVERVIEW.md (docs/specs/INIT-PHASES-SPEC.md, R1, R3, R6, R14, R15). DO=data prints
# the page's object (templates/overview-page/DATA.md says its form), DO=owed a line for each text missing or out of date, DO=check a line
# for each fault of form. Each input is a file with K=<what it is> before it on the command line; tabs between fields. A text whose source
# changed goes out as `again`, never as itself. It writes no words of its own: labels are the page's.
function ws(s) { gsub(/[ \t\r]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }
function rep(s, c, n,   p, m, i, o) { if (!index(s, c)) return s; m = split(s, p, c == "\\" ? "\\\\" : c); o = p[1]; for (i = 2; i <= m; i++) o = o n p[i]; return o }
function j(s) { s = rep(s, "\\", "\\\\"); s = rep(s, "\"", "\\\""); s = rep(s, "<", "\\u003c"); gsub(/[\001-\037]/, " ", s); return "\"" s "\"" }
function put(s) { ORS = ""; print s; ORS = "\n" }
function kv(k, v) { put((COM ? "," : "") j(k) ":" j(v)); COM = 1 }
function kn(k, v) { put((COM ? "," : "") j(k) ":" (v + 0)); COM = 1 }
function op(k, c) { put((COM ? "," : "") (k == "" ? "" : j(k) ":") c); COM = 0 }
function cl(c) { put(c); COM = 1 }
function val(n, k, i) { return V[n, k, i ? i : 1] }
function opt(n, k, as) { if (C[n, k]) kv(as == "" ? k : as, val(n, k)) }
function hash(v) { n_ = split(v, h_, " "); return (length(h_[n_]) == 12 && h_[n_] !~ /[^0-9a-f]/) ? h_[n_] : "" }
function src(v,   h) { h = hash(v); return h == "" ? v : ws(substr(v, 1, length(v) - 12)) }
# fit: 1 when entry n names what it was written from and each still stands as it did
function fit(n,   i) { if (!C[n, "of"]) return 0; for (i = 1; i <= C[n, "of"]; i++) if (!(EK[n] == "feature" && isview(src(val(n, "of", i)))) && (H[src(val(n, "of", i))] == "" || H[src(val(n, "of", i))] != hash(val(n, "of", i)))) return 0; return 1 }
# viewfit: the same for what is written from a drawn view: a walk's entry, a feature's note (its other sources are FEAT- ids)
function isview(s) { return index(s, " / ") > 0 }
function viewfit(n,   i, h, s) { s = val(n, "screen"); if (ns && !(s in scr)) return 0; for (i = 1; i <= C[n, "of"]; i++) { h = src(val(n, "of", i)); if (isview(h)) return h == s && H[h] != "" && H[h] == hash(val(n, "of", i)) } return H[s] == "" }
function num(s) { sub(/^[^0-9]*/, "", s); return s + 0 }
function reqs(id) { sub(/ #[0-9]+$/, "", id); return id }
function whose(a) { return aw[a] == "human" ? (adl[a] == "yes" ? "for" : "you") : "vid" }
function bad(n, s) { print (n ? "overview: " EN[n] " (line " EL[n] "): " s : "overview: " s); BAD++ }
function owe(what, why, of) { print "owed " what " — " why (of == "" ? "" : " | of: " of " " H[of]) }
function isreq(id) { return id in inq }

K == "words" { if ($1 == "NAME") NAME = $2; else if ($1 == "ASK") ASK = $2; next }
K == "points" { POINTS = $0; next }
K == "own" { OK[++nown] = $1; OQ[nown] = $2; OA[nown] = $3; next }
K == "hash" { H[$1] = $2; next }
K == "mod" { mod[++nmod] = $1; next }
K == "items" { type[$1] = $2; tier[$1] = $3; st[$1] = $4; fi[$1] = $5; ta[$1] = $6; pl[$1] = $7; fe[$1] = $8; lat[$1] = $9
  if ($1 ~ /^(REQ|INV)-/) { if ($9) later[++nl] = $1; else { q[++nq] = $1; inq[$1] = 1} } next }
K == "ans" { aw[$1] = $2; ad[$1] = $3; aq[$1] = $4; at[$1] = $5; adl[$1] = $6; next }
K == "feat" { fn[$1] = $3; next }
K == "oq" { oq[++no] = $2; next }
K == "seq" { if ($1 == "B") base = $2; else if ($1 == "A") { na++; ref[na] = $3; rno[$3] = na; adt[na] = $4; anr[na] = $5; Tn[na] = 0 }
  else if ($1 == "T") { x = ++Tn[$2]; Ti[$2, x] = $3; Tb[$2, x] = $4; Ta[$2, x] = $5; Tw[$2, x] = $6 "\t" $7 "\t" $8; Tx[$2, x] = $9 "\t" $10 "\t" $11 }
  else if ($1 == "R") { nr++; rh[nr] = $2; rc[nr] = $3; rp[nr] = $4 } next }
K == "dec" { x = $0; if (match(x, /D-[0-9]+/)) { d = substr(x, RSTART, RLENGTH); sub(/^[^*]*\*\*D-[0-9]+\*\*[ \t]*/, "", x); sub(/ *\| why:.*/, "", x); dt[d] = ws(x) } next }
K == "man" { nm = split($0, m, "|"); if (nm > 2) { s = ws(m[1]) " / " ws(m[2]); scr[s] = 1; if (s !~ /^C00 /) ns++ } next }
K == "pic" { pi[$1] = $2; pp[$1] = $3; pz[$1] = $4; next }
K == "counts" { if (/^stage /) { x = index($0, " | "); l = substr($0, 1, x - 1); split(l, c, /[ =]/); k = c[2] + 0; if (!(k in cr)) so[++nk] = k; cr[k] = c[4]; ct[k] = tests($0); cj[k] = c[8]; cn[k] = substr($0, x + 3); tot += ct[k] } next }
K == "table" { split($0, c, " "); if (c[1] == "obl") { os[c[2]] = c[3]; if (c[3] ~ /^[0-9]+$/ && c[4] ~ /^(ROW|RULE|HOS)$/) { if (!(c[4] in kd)) ko[++nkd] = c[4]; kd[c[4]]++ } } next }
K == "cards" { if (/^```/) { lb = ""; inc = /^```vid-stages[ \t]*$/; next } if (inc) { if (/^[ \t]*STAGE-[0-9]+[ \t]*\|/) cut[++ncut] = num($0); next } if (/^## Stage [0-9]+/) { cs = num($0); lb = ""; next } if (/^## /) { cs = -1; next } if (cs == "" || cs < 0) next
  if (match($0, /^- \*\*[^*]+[:.]\*\*/)) { lb = substr($0, 5, RLENGTH - 7); card[cs, lb] = ws(substr($0, RLENGTH + 1)) } else if (/^[ \t]+[^ \t]/ && lb != "") card[cs, lb] = card[cs, lb] " " ws($0); else lb = ""; next }
K == "plan" { if (!/^[ \t]*step[ \t]/) next; n = split($0, m, "|"); x = ws(m[1]); sub(/^step /, "", x); np++; pid[np] = x; pno[x] = np
  for (i = 2; i <= n; i++) { v = ws(m[i]); if (v ~ /^name:/) pn[np] = ws(substr(v, 6)); else if (v ~ /^builds-on:/) pb[np] = ws(substr(v, 11)); else if (v ~ /^rows:/) prw[np] = ws(substr(v, 6)) } next }
K == "dif" { split($0, m, "|"); if (ws(m[3]) == "knob" && ws(m[4]) == "test-value") next; nd++; dw[nd] = ws(m[3]); da[nd] = ws(m[4]); db[nd] = ws(m[5]); next }
K == "ov" { l = $0; sub(/\r$/, "", l)
  if (l ~ /^[ \t]*<!--/) co = 1
  if (co) { if (l ~ /-->/) co = 0; next }
  if (l ~ /^## /) { ne++; EN[ne] = ws(substr(l, 4)); EL[ne] = FNR; x = index(EN[ne], " "); EK[ne] = x ? substr(EN[ne], 1, x - 1) : EN[ne]; EI[ne] = x ? substr(EN[ne], x + 1) : ""; next }
  if (!ne || l ~ /^[ \t]*$/) next
  x = index(l, ":"); k = x ? substr(l, 1, x - 1) : ""; if (k == "" || k ~ /[^a-z-]/) { ol[++nod] = FNR; next }
  V[ne, k, ++C[ne, k]] = ws(substr(l, x + 1)); KL[ne] = KL[ne] " " k; next }

function has(kind,   n) { for (n = 1; n <= ne; n++) if (EK[n] == kind) return n; return 0 }
# --- the versions: each entry's appends, and each append with requirements that no entry names -----------------------------------------
function versions(   n, i, k, x, y, t) {
  # OVERVIEW.md is the working tree's: a version whose append is not in the spec as read, or that names none yet, is not shown
  for (n = 1; n <= ne; n++) if (EK[n] == "version") { if (DO == "data") { y = C[n, "appends"]; for (i = 1; i <= C[n, "appends"]; i++) if (val(n, "appends", i) != "none" && !(val(n, "appends", i) in rno)) y = 0; if (!y) continue }
    x = ++nv; while (x > 1 && num(EI[vs[x - 1]]) > num(EI[n])) { vs[x] = vs[x - 1]; x-- } vs[x] = n }
  for (i = 1; i <= nv; i++) { n = vs[i]; for (y = 1; y <= C[n, "appends"]; y++) { k = val(n, "appends", y); k = (k in rno) ? rno[k] : 0; if (k) { if (!(k in owner)) owner[k] = n; if (!vlo[n] || k < vlo[n]) vlo[n] = k; if (k > vhi[n]) vhi[n] = k } } }
  k = 1
  for (i = 1; i <= nv; i++) { n = vs[i]; if (vlo[n]) for (; k < vlo[n]; k++) if (!(k in owner) && anr[k]) { L[++nL] = -k } L[++nL] = n }
  for (; k <= na; k++) if (!(k in owner) && anr[k]) L[++nL] = -k
  # an append left between two versions already passed
  for (t = 1; t <= na; t++) if (!(t in owner) && anr[t]) { y = 0; for (i = 1; i <= nL; i++) if (L[i] == -t) y = 1; if (!y) L[++nL] = -t } }
function three(k, w,   p) { split(w, p, "\t"); op(k, "{"); kv("rule", p[1]); if (p[2] != "") kv("fail", p[2]); if (p[3] != "") kv("table", p[3]); cl("}") }
function changes(n,   k, x, id, i, nn, lt) { split("", b1); split("", s1); split("", b2); split("", s2); nn = 0; split("", ord)
  for (k = 1; k <= na; k++) if ((n < 0 && k == -n) || (n > 0 && owner[k] == n)) for (x = 1; x <= Tn[k]; x++) { id = Ti[k, x]; if (id !~ /^(REQ|INV)-/) continue
    if (!(id in s1)) { ord[++nn] = id; s1[id] = Tb[k, x]; b1[id] = Tw[k, x] } s2[id] = Ta[k, x]; b2[id] = Tx[k, x] }
  op("changes", "[")
  for (i = 1; i <= nn; i++) { id = ord[i]; lt = (!s1[id] && !s2[id]); if (s1[id] == s2[id] && b1[id] == b2[id]) continue
    op("", "{"); kv("req", id)
    if (lt && b1[id] != "\t\t") { three("before", b1[id]); three("after", b2[id]) } else if (!s1[id]) { kn("new", 1); if (lt) kn("later", 1); three("after", b2[id]) } else if (!s2[id]) { kn("gone", 1); three("before", b1[id]) } else { three("before", b1[id]); three("after", b2[id]) }
    cl("}") }
  cl("]") }
function answer(a) { op("", "{"); kv("id", a); kv("q", aq[a]); kv("a", at[a]); kv("by", whose(a)); kv("date", ad[a]); cl("}") }
function picture(n,   s) { s = val(n, "screen"); if (s == "") return; op("screen", "{"); kv("name", s); if (s in pp) kv("path", pp[s]); if (pi[s] != "") { kv("img", pi[s]); if (pz[s] != "") { op("at", "[" pz[s]); cl("]") } } cl("}") }
function trade(n) { op("", "{"); kv("req", reqs(EI[n])); opt(n, "question", "q"); opt(n, "planned", "now"); opt(n, "gives"); opt(n, "other"); opt(n, "better"); opt(n, "wrong"); kv("harm", val(n, "harm")); kv("undo", val(n, "undo")); kv("often", val(n, "often")); opt(n, "readers"); cl("}") }
function rank(n) { return (HA[val(n, "harm")] * 100 + UN[val(n, "undo")] * 10 + OF[val(n, "often")]) + 0 }
function harm(n, id) { return val(n, "harm") != "" ? val(n, "harm") : tier[id] == "T0" ? "serious" : tier[id] == "T1" ? "annoying" : "small" }
# feature: the requirements of the FEAT ids in fs, their choices sorted: how bad, how hard to undo, how often
function feature(fs,   i, id, n, a, x, y, nt, nc, ng, tl, cll, ag) { nt = nc = ng = 0; split("", tl); split("", cll); split("", ag)
  for (i = 1; i <= nq; i++) { id = q[i]; if (!index(fs, " " fe[id] " ")) continue; a = 0
    for (y = 1; y <= chn[id]; y++) { n = chl[id, y]; if (!fit(n)) continue; a = 1
      if (val(n, "kind") == "trade") { x = ++nt; while (x > 1 && rank(tl[x - 1]) > rank(n)) { tl[x] = tl[x - 1]; x-- } tl[x] = n }
      else { x = ++nc; while (x > 1 && HA[harm(cll[x - 1], reqs(EI[cll[x - 1]]))] > HA[harm(n, id)]) { cll[x] = cll[x - 1]; x-- } cll[x] = n } }
    if (!a) ag[++ng] = id }
  op("trade", "["); for (i = 1; i <= nt; i++) trade(tl[i]); cl("]")
  op("clear", "["); for (i = 1; i <= nc; i++) { id = reqs(EI[cll[i]]); op("", "{"); kv("req", id); kv("harm", harm(cll[i], id)); cl("}") } cl("]")
  op("again", "["); for (i = 1; i <= ng; i++) { put((COM ? "," : "") j(ag[i])); COM = 1 } cl("]") }
# istest: a row, a rule or an attack, not put off until later; a step's other ids only say which stage it is in
function istest(id) { return id ~ /^(ROW|RULE|HOS)-/ && os[id] != "later" }
function steps(   i, p, s, n, r, m, a, b, x, pre) { for (i = 1; i <= np; i++) { n = 0; s = -1; m = split(prw[i], r, /[ ,]+/)
    for (p = 1; p <= m; p++) { if (r[p] == "") continue
      if (index(r[p], "..")) { split(r[p], x, /\.\./); pre = x[1]; sub(/[0-9]+$/, "", pre); a = num(x[1]); b = num(x[2]); for (; a <= b; a++) { y = pre sprintf("%0" (length(x[1]) - length(pre)) "d", a); n += istest(y); if (os[y] ~ /^[0-9]+$/ && os[y] + 0 > s) s = os[y] + 0 } }
      else { n += istest(r[p]); if (os[r[p]] ~ /^[0-9]+$/ && os[r[p]] + 0 > s) s = os[r[p]] + 0 } }
    ps[i] = (s < 0 ? 1 : s); pc[i] = n; pi_[i] = ++pst[ps[i]] } }
BEGIN { FS = "\t"; HA["serious"] = 1; HA["annoying"] = 2; HA["small"] = 3; UN["no"] = 1; UN["hard"] = 2; UN["easy"] = 3; OF["daily"] = 1; OF["monthly"] = 2; OF["yearly"] = 3; OF["rarely"] = 4
  KEYS["product"] = "name! line!"; KEYS["decision"] = "question! short! planned! gives! other! better! shapes! was was-by from of"; KEYS["feature"] = "name! says! screen note of!"
  KEYS["choice"] = "kind! question planned gives other better wrong harm undo often readers of!"; KEYS["system"] = "layer! box! outside of"; KEYS["technical"] = "question! planned! other! why! of!"
  KEYS["walk"] = "part says name! text! screen! press of"; KEYS["order"] = "name! lead gains! loses! why! stage!"; KEYS["version"] = "date! name! says! came answers yes! appends! phases steps"
  KEYS["stage-group"] = "name! of!"; KEYS["stage-decision"] = "question! planned! other! why! of!"; KEYS["gap"] = "says! of!"; ONE["product"] = ONE["system"] = 1; MANY = " of layer box outside stage appends says " }
END { for (n = 1; n <= ne; n++) if (EK[n] == "choice") { id = reqs(EI[n]); chl[id, ++chn[id]] = n }
  versions(); steps(); if (DO == "check") check(); else if (DO == "owed") owed(); else data() }

# tests: a stage's tests on a line of `stages.sh counts`; one written before the script gave tests= has its rows= (INIT-TRY-FIXES T1)
function tests(l,   a) { sub(/ \| .*/, "", l); if (!match(l, / tests=[0-9]+/) && !match(l, / rows=[0-9]+/)) return 0; a = substr(l, RSTART, RLENGTH); sub(/.*=/, "", a); return a + 0 }

# --- owed (R3) ----------------------------------------------------------------------------------------------------------------------
function owedof(n, what,   i, s, h) { s = EK[n] (EI[n] == "" ? "" : " " EI[n]); if (!C[n, "of"] && index(KEYS[EK[n]], "of!")) { if (EK[n] == "choice") owe(s, "it names no source", reqs(EI[n])); else owe(s, "it names no source"); return }
  for (i = 1; i <= C[n, "of"]; i++) { h = src(val(n, "of", i)); if (H[h] == "") owe(s, h " is no longer there"); else if (hash(val(n, "of", i)) == "") owe(s, "its source has no hash yet", h); else if (hash(val(n, "of", i)) != H[h]) owe(s, (EK[n] == "choice" ? "the requirement" : h) " changed", h) } }
function owed(   n, i, id, k, p, x, m, r, y) {
  if (!has("product")) owe("product", "none yet"); if (!has("decision")) owe("decision", "none yet")
  for (n = 1; n <= ne; n++) { if (EK[n] == "choice" && !isreq(reqs(EI[n]))) { owe("choice " EI[n], "the requirement is not in force: take the entry out"); continue }
    if (EK[n] in KEYS) owedof(n)
    if (EK[n] == "feature") for (i = 1; i <= C[n, "of"]; i++) if (!isview(val(n, "of", i))) inf[src(val(n, "of", i))] = 1
    if ((EK[n] == "walk" || EK[n] == "feature") && ns && C[n, "screen"] && !(val(n, "screen") in scr)) owe(EN[n], "the design has no " val(n, "screen"))
    if ((EK[n] == "walk" || EK[n] == "feature" && C[n, "note"]) && H[val(n, "screen")] != "") { x = 0; for (i = 1; i <= C[n, "of"]; i++) if (src(val(n, "of", i)) == val(n, "screen")) x = 1; if (!x) owe(EN[n], "it names no source for " val(n, "screen"), val(n, "screen")) } }
  for (i = 1; i <= nq; i++) { id = fe[q[i]]; if (id != "" && !(id in inf)) { inf[id] = 1; owe("feature", id " (" fn[id] ") is in none", id) } }
  for (i = 1; i <= nq; i++) if (!chn[q[i]]) owe("choice " q[i], "none yet", q[i])
  if (ENDED && ARCH && !has("system")) owe("system", "none yet")
  if (ENDED && ns && !has("walk")) owe("walk", "none yet")
  if (n = has("system")) { for (x = 1; x <= C[n, "of"]; x++) sof[src(val(n, "of", x))] = 1
    for (y = 1; y <= 2; y++) for (i = 1; i <= C[n, y == 1 ? "box" : "outside"]; i++) { m = split(rowsof(val(n, y == 1 ? "box" : "outside", i)), r, ";"); for (p = 1; p <= m; p++) { k = ws(r[p]); inbox[k] = 1; if (k != "" && !(k in sof)) { sof[k] = 1; if (H[k] == "") owe("system", "ARCHITECTURE.md has no row " k); else owe("system", "it names " k " and not its source", k) } } }
    for (i = 1; i <= nmod; i++) if (!(mod[i] in inbox)) owe("system", "the module " mod[i] " stands in no box", mod[i]) }
  for (k = 1; k <= na; k++) if (!(k in owner) && anr[k]) owe("version", "no version names the append: " ref[k])
  # a plan being chosen: what its cards do not say for the person (PA3-FIXES R10)
  if (ASKED && ncut > 1) for (i = 1; i <= ncut; i++) { k = cut[i]; x = k ? "Outcome" : "The thin journey"; if (card[k, x] == "") owe("stage " k, "its card in the recommended plan\047s STAGES.md has no line `- **" x ":** …`, so its page says nothing of it: write it there, and make the page again") }
  if (nd && !has("gap")) owe("gap", "none yet, and the tests use something else in " nd (nd == 1 ? " place" : " places"))
  if (np) { x = 0; for (i = 1; i <= nv; i++) if (C[vs[i], "steps"]) x = 1; if (!x) owe("version", "no version says steps: planned, and the plan has " np " steps") } }
function rowsof(v,   m, a, i) { a = split(v, m, "|"); for (i = 2; i <= a; i++) if (ws(m[i]) ~ /^rows:/) return substr(ws(m[i]), 6); return "" }

# --- check (R3) ---------------------------------------------------------------------------------------------------------------------
function oneof(n, k, l) { if (C[n, k] && !index(" " l " ", " " val(n, k) " ")) bad(n, k ": '" val(n, k) "' is none of " l) }
function check(   n, i, k, x, m, id, r, y, lay, bx, seen, a, w, want) {
  for (i = 1; i <= nod; i++) { print "overview: line " ol[i] ": not a `key: value` line"; BAD++ }
  for (n = 1; n <= ne; n++) { k = EK[n]; if (!(k in KEYS)) { bad(n, "no such entry; the entries are product, decision, feature, choice, system, technical, walk, order, version, stage-group, stage-decision, gap"); continue }
    if (EN[n] in seen) bad(n, "it stands twice, first at line " EL[seen[EN[n]]]); else seen[EN[n]] = n
    if ((k in ONE) != (EI[n] == "")) bad(n, k in ONE ? "it takes no number" : "it has no number")
    m = split(KEYS[k], w, " "); want = " "; for (i = 1; i <= m; i++) { x = w[i]; if (sub(/!$/, "", x)) { if (!C[n, x] || val(n, x) == "") bad(n, "no " x ":") } want = want x " " }
    m = split(KL[n], w, " "); for (i = 1; i <= m; i++) { if (!index(want, " " w[i] " ")) bad(n, "it has no key " w[i] ":"); else if (C[n, w[i]] > 1 && !index(MANY, " " w[i] " ")) { bad(n, w[i] ": stands " C[n, w[i]] " times"); C[n, w[i]] = 1 } 
      for (y = 1; y <= C[n, w[i]]; y++) if (length(val(n, w[i], y)) > 40) for (x = 1; x <= nq; x++) if (length(st[q[x]]) > 40 && index(val(n, w[i], y), st[q[x]])) bad(n, w[i] ": repeats the wording of " q[x]) }
    for (i = 1; i <= C[n, "of"]; i++) if (H[src(val(n, "of", i))] == "") bad(n, "of: " src(val(n, "of", i)) " is not in the spec")
    if (k == "decision" && !C[n, "of"] && val(n, "from") != "description") bad(n, "no answer behind it (of: A-…), and not from: description")
    if (k == "decision" && C[n, "was-by"] && !(val(n, "was-by") in aw)) bad(n, "was-by: " val(n, "was-by") " is no answer")
    if (k == "feature") { nfe++; for (i = 1; i <= C[n, "of"]; i++) { x = src(val(n, "of", i)); if (isview(x)) { if (x != val(n, "screen")) bad(n, "of: " x " is not its screen:") } else if (inf2[x]) bad(n, x " is in " EN[inf2[x]] " already"); else inf2[x] = n } }
    if (k == "choice") { id = reqs(EI[n]); if (!isreq(id)) bad(n, id " is no requirement in force"); else if (src(val(n, "of")) != id || C[n, "of"] != 1) bad(n, "its of: names " id " alone"); oneof(n, "kind", "trade clear")
      if (val(n, "kind") == "clear" && (EI[n] != id || chn[id] > 1)) bad(n, "a clear one stands alone, and " id " has more than one entry")
      if (val(n, "kind") == "trade") { m = split("question planned gives other better wrong harm undo often readers", w, " "); for (i = 1; i <= m; i++) if (val(n, w[i]) == "") bad(n, "no " w[i] ":") }
      oneof(n, "harm", "serious annoying small"); oneof(n, "undo", "no hard easy"); oneof(n, "often", "daily monthly yearly rarely"); oneof(n, "readers", "both one") }
    if (k == "system") { lay = C[n, "layer"]; if (lay < 3 || lay > 5) bad(n, lay " layers; it takes three to five"); m = split(KL[n], w, " "); x = 0; bx = 0; for (i = 1; i <= m + 1; i++) { if (i > m || w[i] == "layer") { if (x && (bx < 2 || bx > 4)) bad(n, "layer " x " has " bx " boxes; it takes two to four"); x++; bx = 0 } else if (w[i] == "box") { if (!x) bad(n, "a box before the first layer"); bx++ } }
      for (y = 1; y <= 2; y++) { a = y == 1 ? "box" : "outside"; for (i = 1; i <= C[n, a]; i++) { m = split(val(n, a, i), w, "|"); if (m < 2 || ws(w[2]) == "") bad(n, a " " ws(w[1]) ": it does not say what it does"); if (y == 1 && rowsof(val(n, a, i)) == "") bad(n, "box " ws(w[1]) ": no rows: of ARCHITECTURE.md")
        for (x = 3; x <= m; x++) if (ws(w[x]) ~ /^T[0-9]/) { r = split(ws(w[x]), Z, /[ ,]+/); for (r = r; r > 0; r--) if (!hasid("technical", Z[r])) bad(n, a " " ws(w[1]) ": there is no technical " Z[r]) } } } }
    if (k == "gap") { if (C[n, "says"] > 1) bad(n, "says: stands " C[n, "says"] " times; it takes one sentence"); for (i = 1; i <= C[n, "of"]; i++) if (src(val(n, "of", i)) !~ /^(DIF|D|A|REQ|INV)-[0-9]+$/) bad(n, "of: " src(val(n, "of", i)) " is no DIF- row, decision, answer or requirement") }
    if (k == "walk") for (i = 1; i <= C[n, "of"]; i++) if (src(val(n, "of", i)) != val(n, "screen")) bad(n, "of: " src(val(n, "of", i)) " is not its screen:")
    if (k == "stage-decision" && plainly(val(n, "why")) == plainly(val(n, "planned")) && C[n, "why"]) bad(n, "why: says what planned: says; it gives the reason")
    if (k == "stage-decision") for (i = 1; i <= C[n, "of"]; i++) if (src(val(n, "of", i)) !~ /^STAGE-[0-9]+$/) bad(n, "of: " src(val(n, "of", i)) " is no STAGE- line")
    if (k == "version") { if (num(EI[n]) < 2) bad(n, "version 1 is the final wording and has no entry"); if (val(n, "date") !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) bad(n, "date: is not a day (YYYY-MM-DD)")
      if (C[n, "says"] > 4) bad(n, "says: stands " C[n, "says"] " times; it takes one to four"); if (!index("|you|for you|by the spec|", "|" val(n, "yes") "|")) bad(n, "yes: '" val(n, "yes") "' is none of you, for you, by the spec")
      oneof(n, "steps", "planned"); for (i = 1; i <= C[n, "appends"]; i++) { x = val(n, "appends", i); if (x == "none") { if (C[n, "appends"] > 1) bad(n, "appends: none beside another") } else if (!(x in rno)) bad(n, "the spec has no append `" x "`"); else if (owner[rno[x]] != n) bad(n, "the append `" x "` is version " EI[owner[rno[x]]] "'s already") }
      m = split(val(n, "answers"), w, /[ ,]+/); for (i = 1; i <= m; i++) if (w[i] != "" && !(w[i] in aw)) bad(n, "answers: " w[i] " is no answer"); m = split(val(n, "phases"), w, /[ ,]+/); for (i = 1; i <= m; i++) if (w[i] != "" && w[i] !~ /^(decisions|features|design|architecture|final|stages)$/) bad(n, "phases: '" w[i] "' is no phase") }
    if (k == "order") for (i = 1; i <= C[n, "stage"]; i++) if (val(n, "stage", i) !~ /^stage [0-9]+ requirements=[0-9]+ rows=[0-9]+ journeys=[0-9]+( tests=[0-9]+)? \| ./) bad(n, "stage: is not a line of `stages.sh counts`") }
  for (i = 1; i <= nv; i++) if (num(EI[vs[i]]) != i + 1) { bad(vs[i], "the versions are not numbered 2, 3, 4 …"); break }
  if (nfe > 10) bad(0, nfe " features; it takes at most ten")
  for (i = 1; i <= nq; i++) { id = fe[q[i]]; if (id == "") bad(0, q[i] " has no feature: in PRD.md"); else if (!(id in inf2)) { inf2[id] = 0; bad(0, id " (" fn[id] ") is in no feature") } }
  for (i = 1; i <= nq; i++) if (!((("choice " q[i])) in seen)) bad(0, q[i] " has no choice") }
function plainly(s) { s = tolower(ws(s)); sub(/[ .]+$/, "", s); return s }
function hasid(k, id,   n) { for (n = 1; n <= ne; n++) if (EK[n] == k && EI[n] == id) return 1; return 0 }

# --- the page's object (R6) -----------------------------------------------------------------------------------------------------------
function strs(k, n, key,   i) { op(k, "["); for (i = 1; i <= C[n, key]; i++) { put((COM ? "," : "") j(val(n, key, i))); COM = 1 } cl("]") }
# whole: one stage has no name of its own; `stages.sh counts` gives it as "-"
function whole(s) { return s == "-" ? "The whole product" : s }
function bx1(v,   m, w, i, r, a, p, t) { m = split(v, w, "|"); op("", "{"); kv("name", ws(w[1])); t = ws(w[2]); a = split(rowsof(v), r, ";"); for (i = 1; i <= a; i++) { p = ws(r[i]); if (p != "" && (H[p] == "" || H[p] != SO[p])) t = "" }
  if (t == "") kn("again", 1); else kv("does", t); for (i = 3; i <= m; i++) if (ws(w[i]) ~ /^T[0-9]/) kv("mark", ws(w[i])); if (a) { op("rows", "["); for (i = 1; i <= a; i++) if (ws(r[i]) != "") { put((COM ? "," : "") j(ws(r[i]))); COM = 1 } cl("]") } cl("}") }
function data(   n, i, k, x, y, m, w, p, id, g, all, b, r, o) {
  put("{"); COM = 0; kn("format", 1); n = has("product"); op("product", "{"); kv("name", n && val(n, "name") != "" ? val(n, "name") : NAME); kv("line", n ? val(n, "line") : ""); cl("}")
  op("made", "{"); kv("at", AT); kn("stamp", STAMP); kv("from", FROM); if (COMMIT != "") { kv("commit", COMMIT); kv("date", CDATE) } if (TEAM != "") { kv("team", TEAM); kv("teamDate", TDATE) } cl("}")
  op("parts", "["); op("", "{"); kv("kind", "spec"); kn("version", FINAL ? nv + 1 : 0)
  op("phases", "["); m = split(PHASES, w, " "); for (i = 1; i <= m; i++) { put((COM ? "," : "") j(w[i])); COM = 1 } cl("]")
  if (ASK != "") { op("ask", "{"); kv("title", ASK); kn("count", ASKN); kn("phase", ASKP); if (POINTS != "") put(",\"points\":" POINTS); cl("}") }
  op("decisions", "["); for (n = 1; n <= ne; n++) if (EK[n] == "decision") { op("", "{"); kv("id", EI[n])
    if (C[n, "of"] && !fit(n)) kn("again", 1); else { kv("q", val(n, "question")); opt(n, "short"); opt(n, "planned", "now"); opt(n, "gives"); opt(n, "other"); opt(n, "better"); opt(n, "shapes"); if (C[n, "was"]) { op("was", "{"); kv("text", val(n, "was")); x = val(n, "was-by"); if (x in aw) { kv("date", ad[x]); kv("by", whose(x)) } cl("}") } }
    if (val(n, "from") != "") kv("from", val(n, "from")); op("answers", "["); for (i = 1; i <= C[n, "of"]; i++) { x = src(val(n, "of", i)); if (x in aw) answer(x) } cl("]"); cl("}") } cl("]")
  op("features", "["); all = " "; for (n = 1; n <= ne; n++) if (EK[n] == "feature") { op("", "{"); g = " "; x = ""; for (i = 1; i <= C[n, "of"]; i++) { id = src(val(n, "of", i)); if (index(all, " " id " ")) continue; g = g id " "; all = all id " "; x = x (x == "" ? "" : ", ") fn[id] }
    if (fit(n)) { kv("name", val(n, "name")); kv("says", val(n, "says")) } else { kv("name", x); kn("stale", 1) } feature(g); picture(n); if (C[n, "note"]) { if (fit(n) && viewfit(n)) kv("note", val(n, "note")); else kn("noteAgain", 1) } cl("}") }
  g = " "; for (i = 1; i <= nq; i++) if (!index(all, " " fe[q[i]] " ") && !index(g, " " fe[q[i]] " ")) g = g fe[q[i]] " "; if (g != " ") { op("", "{"); kv("name", ""); kn("loose", 1); feature(g); cl("}") } cl("]")
  op("req", "{"); for (id in st) if (id ~ /^(REQ|INV)-/) { op(id, "{"); kv("plain", pl[id] != "" ? pl[id] : st[id]); kv("rule", st[id]); if (fi[id] != "") kv("fail", fi[id]); if (ta[id] != "") kv("table", ta[id]); cl("}") } cl("}")
  op("later", "["); for (i = 1; i <= nl; i++) { put((COM ? "," : "") j(later[i])); COM = 1 } cl("]")
  op("walk", "["); y = 0; for (n = 1; n <= ne; n++) if (EK[n] == "walk") { if (!y || (C[n, "part"] && val(n, "part") != p)) { if (y) { cl("]"); cl("}") } y = 1; p = val(n, "part"); op("", "{"); kv("name", p); kv("says", val(n, "says")); op("list", "[") }
    op("", "{"); if (viewfit(n)) { kv("name", val(n, "name")); kv("text", val(n, "text")); picture(n); opt(n, "press") } else { kv("name", val(n, "screen")); kn("again", 1); if (!ns || val(n, "screen") in scr) picture(n) } cl("}") } if (y) { cl("]"); cl("}") } cl("]")
  kn("screens", ns)
  if (n = has("system")) { for (i = 1; i <= C[n, "of"]; i++) SO[src(val(n, "of", i))] = hash(val(n, "of", i))
    op("system", "{"); op("layers", "["); m = split(KL[n], w, " "); x = 0; y = 0; for (i = 1; i <= m; i++) { if (w[i] == "layer") { if (x) { cl("]"); cl("}") } split(val(n, "layer", ++x), r, "|"); op("", "{"); kv("name", ws(r[1])); kv("flow", ws(r[2])); op("boxes", "[") } else if (w[i] == "box" && x) bx1(val(n, "box", ++y)) } if (x) { cl("]"); cl("}") } cl("]")
    op("outside", "["); for (i = 1; i <= C[n, "outside"]; i++) bx1(val(n, "outside", i)); cl("]"); cl("}") }
  op("technical", "["); for (n = 1; n <= ne; n++) if (EK[n] == "technical") { op("", "{"); kv("id", EI[n]); if (fit(n)) { kv("q", val(n, "question")); kv("now", val(n, "planned")); kv("other", val(n, "other")); kv("why", val(n, "why")) } else { x = src(val(n, "of")); kn("again", 1); kv("q", x); kv("now", dt[x]) } cl("}") } cl("]")
  if (nk) { op("tests", "{"); kn("total", tot); for (i = 1; i <= nkd; i++) kn(ko[i], kd[ko[i]]); cl("}") }
  if (CUT) { if (!nk) kn("unread", 1); op("stages", "["); for (i = 1; i <= nk; i++) { k = so[i]; op("", "{"); kn("n", k); kv("name", whole(cn[k])); kn("requirements", cr[k]); kn("tests", ct[k]); kn("journeys", cj[k])
      # stage 0's card has other lines: its journey stands where an outcome does, what it needs from the person where the prerequisites do (INIT-LOOK-FIXES L9)
      if (!k && (k, "The thin journey") in card) kv("can", card[k, "The thin journey"]); if (!k && (k, "Setting staging up still needs from you") in card) kv("needs", card[k, "Setting staging up still needs from you"])
      if ((k, "Outcome") in card) kv("can", card[k, "Outcome"]); if ((k, "Demo") in card) kv("show", card[k, "Demo"]); else if ((k, "Walking skeleton") in card) kv("show", card[k, "Walking skeleton"]); if ((k, "Out") in card) kv("not", card[k, "Out"]); if ((k, "Why this order") in card) kv("why", card[k, "Why this order"]); if ((k, "Prerequisites") in card) kv("needs", card[k, "Prerequisites"])
      x = card[k, "Effort"]; if (x == "") x = card[k, "Effort (an estimate)"]; if (x != "") kv("size", x); cl("}") } cl("]")
    op("groups", "["); for (n = 1; n <= ne; n++) if (EK[n] == "stage-group" && fit(n)) { op("", "{"); kv("name", val(n, "name")); op("stages", "["); for (i = 1; i <= C[n, "of"]; i++) { put((COM ? "," : "") num(src(val(n, "of", i)))); COM = 1 } cl("]"); cl("}") } cl("]")
    op("order", "["); for (n = 1; n <= ne; n++) if (EK[n] == "stage-decision") { op("", "{"); if (!fit(n)) kn("again", 1); else { kv("q", val(n, "question")); kv("now", val(n, "planned")); kv("other", val(n, "other")); kv("why", val(n, "why")) } cl("}") } cl("]")
    op("others", "["); for (n = 1; n <= ne; n++) if (EK[n] == "order") { op("", "{"); kv("name", val(n, "name")); opt(n, "lead"); kv("gains", val(n, "gains")); kv("loses", val(n, "loses")); kv("why", val(n, "why")); op("stages", "["); for (i = 1; i <= C[n, "stage"]; i++) { x = val(n, "stage", i); split(x, r, /[ =]/); op("", "{"); kn("n", r[2]); kn("requirements", r[4]); kn("tests", tests(x)); kv("name", whole(substr(x, index(x, " | ") + 3))); cl("}") } cl("]"); cl("}") } cl("]") }
  o = PLANNED; for (i = 1; i <= nv; i++) if (C[vs[i], "steps"]) o = 1
  op("steps", "{"); kv("state", np ? "known" : o ? "elsewhere" : "none"); if (np) { if (PLANAT != "") kv("date", PLANAT); op("list", "["); for (i = 1; i <= np; i++) { op("", "{"); kn("stage", ps[i]); kn("n", pi_[i]); kv("name", pn[i]); kn("tests", pc[i]); op("needs", "["); m = split(pb[i], w, /[ ,]+/); for (x = 1; x <= m; x++) if (w[x] in pno) { op("", "{"); kn("stage", ps[pno[w[x]]]); kn("n", pi_[pno[w[x]]]); cl("}") } cl("]"); cl("}") } cl("]") } cl("}")
  if (FINAL) { op("first", "{"); kv("date", FINAL); kn("requirements", base); cl("}")
    op("versions", "["); for (x = 1; x <= nL; x++) { n = L[x]; op("", "{")
      if (n < 0) { kv("undescribed", ref[-n]); kv("date", adt[-n]) }
      else { kn("n", num(EI[n])); kv("date", val(n, "date")); kv("name", val(n, "name")); strs("says", n, "says"); opt(n, "came"); kv("yes", val(n, "yes")); if (C[n, "steps"]) kn("steps", 1); op("phases", "["); m = split(val(n, "phases"), w, /[ ,]+/); for (i = 1; i <= m; i++) if (w[i] != "") { put((COM ? "," : "") j(w[i])); COM = 1 } cl("]")
        op("answers", "["); m = split(val(n, "answers"), w, /[ ,]+/); for (i = 1; i <= m; i++) if (w[i] in aw) answer(w[i]); cl("]") }
      changes(n); cl("}") } cl("]") }
  # the full reading: the last under a heading `<date> — final review…` (INIT-LOOK-FIXES L2), else the last that an append answers, else the last one; `after` is how many of `versions`
  # it covered. No append answers it: the days before it, and `day` says that this is all that is known
  y = 0; for (i = 1; i <= nr; i++) if (rh[i] ~ /^[0-9][-0-9]* — final review/) y = i; if (!y) for (i = 1; i <= nr; i++) if (rp[i] != "-") { if (!y || rp[y] == "-" || rp[i] >= rp[y]) y = i } else if (!y || rp[y] == "-") y = i
  op("sure", "{"); if (y) { if (rp[y] == "-") { k = 0; for (i = 1; i <= na; i++) if (adt[i] != "" && adt[i] < substr(rh[y], 1, 10)) k = i } else k = rp[y]
      b = 0; for (x = 1; x <= nL; x++) { n = L[x]; i = n < 0 ? -n : vhi[n]; if (i <= k && (i || b == x - 1)) b = x; else break }
      op("read", "{"); kv("date", match(rh[y], /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) ? substr(rh[y], RSTART, 10) : ""); if (rc[y] != "-") kn("found", rc[y]); kn("after", b); if (rp[y] == "-" && rh[y] ~ /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) kn("day", 1); cl("}") }
  op("open", "["); for (i = 1; i <= no; i++) { put((COM ? "," : "") j(oq[i])); COM = 1 } cl("]"); op("gaps", "["); for (n = 1; n <= ne; n++) if (EK[n] == "gap") { op("", "{"); if (fit(n)) kv("text", val(n, "says")); else kn("again", 1); cl("}") } cl("]"); op("replaced", "["); for (i = 1; i <= nd; i++) { op("", "{"); kv("what", dw[i]); kv("test", da[i]); kv("real", db[i]); cl("}") } cl("]")
  op("own", "["); for (i = 1; i <= nown; i++) { op("", "{"); if (OK[i] == "t") kv("test", OQ[i]); else { if (OQ[i] != "") kv("q", OQ[i]); kv("a", OA[i]) } cl("}") } cl("]"); cl("}")
  cl("}"); cl("]"); cl("}"); print "" }
