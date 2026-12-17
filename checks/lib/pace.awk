# Purpose: PACE-TAB (docs/specs/PACE-TAB-SPEC.md §3, §4, §7): how many of the plan's tests were accepted by the end of each day, of how many,
# worked out from the records alone, printed as the one line `"pace":{…}` the panel's Progress tab reads. It reads no clock, writes nothing and
# holds no time, so the same records give the same bytes; nothing published, it prints nothing. checks/next-page.sh runs it, the awk function
# rng (lib.sh's RNG) before its text: awk "$RNG$(cat "$HERE/lib/pace.awk")" < /dev/null, at the top of ViD's repository, its inputs by name in the
# environment: PACE_LOG, .vid/tw/log or its `published` lines; PACE_EV, .vid/metrics-events or its plan-change, stage-paid, accepted-outside and
# close-failing lines; PACE_ST, the plan's steps as planner.sh steps prints them (id, name, release, rows, tab apart). The rest it reads
# where it stands: .vid/plans/<hash>.plan, .vid/tw/handed and to-place, .vid/decide/log, rulings, merges, accepted-at and pr-asks.
# The handed record keeps today's word alone, so each test's word is carried through its records by the rules the scripts wrote it with
# (decide.sh's hset and its callers, close-decide.sh's hfail, close-staging.sh's cs_paid, land.sh records): a change there comes here too.
# A day line: the date, accepted by its end, tests in the plan at its end, accepted that day, recorded as accepted outside ViD, added, taken out,
# opened again; a release's: the date, accepted by its end, in the plan at its end, accepted that day.
# serves: tickets
function day(t) { return substr(t, 1, 10) }
# fld <line> <name>: a field's value; lastat: an event's time, its last ` at=`, for its words may hold one
function fld(s, k,   v) { if (!match(s, "(^| )" k "=")) return ""; v = substr(s, RSTART + RLENGTH); sub(/ .*/, "", v); return v }
function lastat(s) { return sub(/.* at=/, "", s) ? s : "" }
function base(r) { sub(/-T[0-9]+$/, "", r); return r }
function isdone(w) { return w ~ /^[arld]$/ }
# dy: a day of the history, kept in order; what came before the first ticket is in the first day
function dy(d,   i) { if (d < FROM) d = FROM; if (!(d in DS)) { DS[d] = 1; for (i = ND++; i > 0 && DL[i] > d; i--) DL[i + 1] = DL[i]; DL[i + 1] = d } return d }
# rows <text> <array> <value>: each test of a row list, its ranges written out, into the array; how many
function rows(s, A, v,   n, w, i, m, e, j, c) { c = 0; n = split(s, w, /[ ,\t]+/); for (i = 1; i <= n; i++) if (w[i] != "") { m = split(rng(w[i]), e, " "); for (j = 1; j <= m; j++) { A[e[j]] = v; c++ } } return c }
# plan <hash>: the tests of a kept plan, each its step, in PN; how many
function plan(h,   f, l, s, c) { split("", PN); c = 0; f = ".vid/plans/" h ".plan"
  while ((getline l < f) > 0) if (l ~ /^[ \t]*step[ \t]/) { s = l; sub(/^[ \t]*step[ \t]+/, "", s); sub(/[ \t|].*/, "", s); if (match(l, /[|][ \t]*rows:[^|]*/)) { l = substr(l, RSTART, RLENGTH); sub(/^[|][ \t]*rows:/, "", l); c += rows(l, PN, s) } }
  close(f); return c }
# rel: a test's release, its step's as the plan stands; one no longer in the plan, that of the first step it stood in while that step stands
function rel(r) { if (!(r in GR)) GR[r] = (r in SR) ? SR[r] : ((r in LS) && (LS[r] in SG)) ? SG[LS[r]] : ""; return GR[r] }
function tell(r, what, v,   g) { WD[what] += v; if ((g = rel(r)) != "") { RD[g, what] += v; CH[g] = 1 } }
# put_: one event of a test, kept in time order; those of one second in the order p: a decision, its record, a ruling, a red close, a deploy
function put_(b, t, p, kind,   i, k) { k = t p; EK[++NV] = k; ET[NV] = kind; for (i = NE[b]++; i > 0 && EK[EV[b, i]] > k; i--) EV[b, i + 1] = EV[b, i]; EV[b, i + 1] = NV; return NV }
# flush: one decision read whole (a time, a request, a head). A test's parts together (A): held, failing, missing evidence, owed, else it passes;
# own, the request's own test, not one it only ran again. And M, the word its merge would put on the record (decide.sh merged), kept for the
# newest decision at a head that went on the record: a pull request's newest of all, a ticket's the newest up to its acceptance
function flush(   b, k, e, s) { if (GT == "") return; k = (GP ~ /^step-/) ? GP SUBSEP GH : GP; AT[k, GT] = 1
  for (b in GS) { s = GS[b]; e = put_(b, GT, 1, "D"); EP[e] = GP; EQ[e] = k; EH[e] = HL[b]; EO[e] = (s ~ / (accepted|owed) /); EX[e] = (s ~ / passing /)
    EA[e] = (s ~ / held /) ? "h" : (s ~ / failing /) ? "f" : (s ~ / (evidence missing|question open) /) ? "m" : (s ~ / owed /) ? "o" : "a" }
  if ((k in RK) && (RK[k] == "" || GT <= RK[k])) { for (b in GM) RM[k, b] = GM[b]; RG[k] = ""; for (b in GM) RG[k] = RG[k] " " b; RT_D[k] = GT; RP[k] = GP }
  split("", GS); split("", GM); split("", HL) }
# walk: a test's word at each of its events, and at each day's end against the day before: on and off in one day is neither. w: a accepted,
# r by ruling, l a known limit, d paid by a deploy, o owed, f failing, h held. rec: it is on the record. cf: a close found it red and its fix has
# not put it back, so another ticket's passing run does not. held: its parts held by the newest decision, lp that decision's request
function walk(b,   i, e, t, d, pd, w, p, rec, cf, held, lr, lp, was, kind, x) { w = ""; rec = 0; cf = 0; held = " "; lr = ""; lp = ""; was = 0; kind = "a"; pd = ""
  # first met as a test run again for another ticket, and passing: it was on the record before any record of its own, so it has no day
  e = EV[b, 1]; if (ET[e] == "D" && EA[e] == "a" && EX[e] && !EO[e]) { w = "a"; rec = 1; was = 1; NODAY[b] = 1 }
  for (i = 1; i <= NE[b]; i++) { e = EV[b, i]; t = EK[e]; t = substr(t, 1, length(t) - 1); d = dy(day(t)); if (pd != "" && d != pd) was = eod(b, pd, was, isdone(w), kind); pd = d; p = w; x = EA[e]
    if (ET[e] == "D") { held = EH[e] " "; lp = EP[e]; if (cf && !EO[e]) continue   # close.sh owned: the fix's own ticket alone moves it
      if (w ~ /^[aod]$/) rec = 1
      if (x == "h") w = "h"; else if (x == "f") { if (w != "") w = "f" } else if (x == "m") { if (w == "h") w = "f" }
      else if ((w == "f" || w == "h") && !(EP[e] in OWN && !(EQ[e] in RK)) && !(RK[EQ[e]] != "" && !((EQ[e], RK[EQ[e]]) in AT))) w = !rec ? "" : x }   # at its own pull request's head: at its merge
    else if (ET[e] == "R") { if ((lr != "" && lr >= EG[e]) || (lp != "" && lp != EP[e])) continue   # landed, or decided by another request, since
      if (x == "x") cf = 0; else if (x == "-") continue; else if (x == "p") { if ((w == "f" || w == "h") && !cf) w = "a" } else if (x != "o" || w != "d") w = x
      if (x != "x") rec = 1 }
    else if (ET[e] == "U") { x = EH[e]
      if (EA[e] == "reset") { if (x == b) { w = ""; rec = 0; cf = 0; held = " "; lr = t; lp = "" } else held = less(held, x) }
      else if (EA[e] == "undone") { if (w == "r") w = "f" }
      else if (EA[e] != "amend") { held = less(held, x); if (held !~ /[^ ]/) w = (EA[e] == "limit") ? "l" : (EA[e] == "more") ? "f" : rec ? "r" : "" } }
    else if (ET[e] == "O") { w = "r"; rec = 1; held = " "; lp = "" }
    else if (ET[e] == "V") { if (!isdone(w)) w = "o"; rec = 1 }   # named by an outside record: owed to a deploy, where no ruling of it says accepted
    else if (ET[e] == "F") { w = "f"; cf = 1 }
    else w = "d"
    if (isdone(w)) { cf = 0; if (!isdone(p)) kind = (ET[e] == "O") ? "o" : (day(t) < FROM) ? "n" : "a" } }
  eod(b, pd, was, (b in HD), kind) }   # the last word is the handed record's
function less(h, x,   i) { while ((i = index(h, " " x " ")) > 0) h = substr(h, 1, i) substr(h, i + length(x) + 2); return h }
function eod(b, d, was, is, kind) { if (is != was) { MV[b, d] = is ? kind : "r"; ED[d] = ED[d] " " b } return is }
BEGIN { FS = "\t"
  f = ENVIRON["PACE_LOG"]; while ((getline l < f) > 0) if (l ~ /^published /) { x = day(lastat(l)); if (x != "" && (FROM == "" || x < FROM)) FROM = x } close(f); if (FROM == "") exit; dy(FROM)
  f = ENVIRON["PACE_ST"]; while ((getline l < f) > 0) { split(l, a, "\t"); SG[a[1]] = a[3]; rows(a[4], SR, a[3]) } close(f)
  f = ENVIRON["PACE_EV"]; while ((getline l < f) > 0) { t = lastat(l); if (t == "") continue
    if (l ~ /^plan-change /) { x = dy(day(t)); PD[x] = fld(l, "hash"); PL = x }
    else if (l ~ /^stage-paid /) put_(base(fld(l, "row")), t, 5, "P"); else if (l ~ /^close-failing /) put_(base(fld(l, "row")), t, 4, "F")
    else if (l ~ /^accepted-outside /) { x = l; sub(/.* words="/, "", x); sub(/".*/, "", x); n = split(fld(l, "rows"), w, ","); for (i = 1; i <= n; i++) if (w[i] != "-") { OUT[w[i], x] = 1; put_(w[i], t, 3, "V") }
      OT["step-" fld(l, "ticket"), fld(l, "commit")] = 1 } } close(f)
  f = ".vid/tw/handed"; while ((getline l < f) > 0) { split(l, a, " "); if (a[1] == "row") { if (a[3] ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/) HD[a[2]] = 1; else delete HD[a[2]] } } close(f)
  # what went on the record: a merged pull request, and a ticket at the commit it was accepted at, its time accepted-at's; an outside record's line is passed over
  # OWN, GitHub manual: the tickets asked on their own pull request, by the ask that stands (pr-asks, the newest alone) or by the merge it was
  # accepted at, whose commit is not the head's: what such a ticket's decision passes comes back at the merge alone (decide.sh PA)
  f = ".vid/decide/pr-asks"; while ((getline l < f) > 0) { split(l, a, "\t"); OWN["step-" a[2]] = 1 } close(f)
  f = ".vid/decide/merges"; while ((getline l < f) > 0) { split(l, a, "\t"); x = a[1]; y = ""; if (x ~ /^step-/) { y = x; sub(/.*-/, "", y); sub(/-[^-]*$/, "", x); if (a[3] != a[4]) OWN[x] = 1 } if (y == "") RK[x] = ""; else if (!((x, y) in OT)) RK[x, y] = "" } close(f)
  f = ".vid/decide/accepted-at"; while ((getline l < f) > 0) { split(l, a, " "); if ((a[1], a[3]) in RK) RK[a[1], a[3]] = lastat(l) } close(f)
  f = ".vid/decide/log"; while ((getline l < f) > 0) { split(l, a, "\t"); if (a[4] == "") continue; if (a[1] != GT || a[2] != GP || a[3] != GH) { flush(); GT = a[1]; GP = a[2]; GH = a[3] }
    b = base(a[4]); GS[b] = GS[b] " " a[5] " "; if (a[5] == "held") HL[b] = HL[b] " " a[4]
    x = (a[5] == "accepted") ? "a" : (a[5] == "accepted by ruling") ? "r" : (a[5] == "known limit") ? "l" : (a[5] == "owed") ? "o" : (a[5] == "passing") ? "p" : (a[5] == "its state stands") ? "-" : "x"
    if (!(b in GM) || GM[b] == "a" || x ~ /[-x]/) GM[b] = x } close(f); flush()
  for (k in RG) { n = split(RG[k], w, " "); for (i = 1; i <= n; i++) { e = put_(w[i], RK[k] == "" ? RT_D[k] : RK[k], 2, "R"); EA[e] = RM[k, w[i]]; EG[e] = RT_D[k]; EP[e] = RP[k] } }
  # a ruling is an outside one when an accepted-outside event names its test and carries its very words
  f = ".vid/decide/rulings"; while ((getline l < f) > 0) { split(l, a, "\t"); b = base(a[2]); if (a[3] == "accept" && a[4] != "" && ((b, a[4]) in OUT)) put_(b, a[1], 3, "O"); else { e = put_(b, a[1], 3, "U"); EA[e] = a[3]; EH[e] = a[2] } } close(f)
  for (b in NE) walk(b); for (b in HD) if (!(b in NE)) NODAY[b] = 1; nn = 0; for (b in NODAY) { DN[b] = 1; if (b in SR) nn++ }
  # day by day: the day's last plan against the one before, then each test whose word moved
  DD = 0; DT = 0; OD = ""; for (j = 1; j <= ND; j++) { d = DL[j]; split("", WD); split("", RD); split("", CH)
    if (d in PD) { n = plan(PD[d]); if (!n && d == PL) for (r in SR) { PN[r] = ""; n++ }   # the newest plan's file gone: the plan as it stands
      if (n) { for (r in PN) { if (!(r in LS) && PN[r] != "") LS[r] = PN[r]; if (!(r in IN)) { IN[r] = 1; tell(r, "t", 1); tell(r, "+", 1); if (r in DN) tell(r, "d", 1) } }
        for (r in IN) if (!(r in PN)) { delete IN[r]; tell(r, "t", -1); tell(r, "-", 1); if (r in DN) tell(r, "d", -1) } } }
    n = split(ED[d], w, " "); for (i = 1; i <= n; i++) { r = w[i]; k = MV[r, d]
      if (k == "r") { delete DN[r]; if (r in IN) { tell(r, "d", -1); tell(r, "r", 1) } } else { DN[r] = 1; if (r in IN) { tell(r, "d", 1); tell(r, k, 1) } } }
    if (j == 1) { WD["+"] = 0; WD["-"] = 0 }
    DT += WD["t"]; DD += WD["d"]; if (j == 1 || WD["t"] || WD["d"] || WD["a"] || WD["o"] || WD["+"] || WD["-"] || WD["r"]) OD = OD (OD == "" ? "" : ",") "[\"" d "\"," DD "," DT "," WD["a"] + 0 "," WD["o"] + 0 "," WD["+"] + 0 "," WD["-"] + 0 "," WD["r"] + 0 "]"
    for (g in CH) { TT[g] += RD[g, "t"]; TD[g] += RD[g, "d"]; if (RD[g, "t"] || RD[g, "d"] || RD[g, "a"]) RO[g] = RO[g] (RO[g] == "" ? "" : ",") "[\"" d "\"," TD[g] "," TT[g] "," RD[g, "a"] + 0 "]" } }
  f = ".vid/tw/to-place"; np = 0; while ((getline l < f) > 0) { split(l, a, "\t"); if (a[1] != "" && !(a[1] in SR) && !(a[1] in TP)) { TP[a[1]] = 1; np++ } } close(f)
  ng = 0; for (g in RO) if (g ~ /^[0-9]+$/) { for (i = ng++; i > 0 && GO[i] + 0 > g + 0; i--) GO[i + 1] = GO[i]; GO[i + 1] = g }
  o = "\"pace\":{\"from\":\"" FROM "\",\"noDay\":" nn ",\"toPlace\":" np ",\"days\":[" OD "],\"releases\":["
  for (i = 1; i <= ng; i++) o = o (i > 1 ? "," : "") "{\"n\":" GO[i] + 0 ",\"days\":[" RO[GO[i]] "]}"
  print o "]}" }
