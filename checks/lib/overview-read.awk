# Purpose: what overview.sh reads from the spec's own text (docs/specs/INIT-PHASES-SPEC.md, R3, R15), one line a fact, tabs between.
# MODE=items: prd.sh --effective on standard input, a line an item: id, type, tier, statement, fail-if, table, plain, feature, 1 when later.
# MODE=spec: the history files from the oldest, then PRD.md, as arguments. Written into OUT: ans (id, who, date, question, answer,
# delegated; the latest row, its question from the last row that has one), feat (id, goal, name), oq (id, question), seq:
#   B <n>                                    requirements in force in the base (version 1)
#   A <k> <heading> #<i> TAB <date> TAB <requirement rows>   the k-th dated append of the whole sequence, and which one of its heading it is
#   T <k> <id> <before> <after> …            a row of it: in force before and after (1 or 0), its wording before (3 fields), after (3)
#   E <id> <wording>                         each id at the end of the sequence
#   R <heading> <findings> <k>               a full reading of the spec: covered up to append k (- when no append says it answers it)
# A wording is the statement, the fail-if and the table, spaces made one (R15). NP is the statement's field: given for
# items, each file's own for spec (4 below a `grammar:` line, else 5, but for a row whose fifth is a label already: a
# history file may be from before that line with rows of either form).
function ws(s) { gsub(/[ \t\r]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }
function row(l,   i) { NF_ = split(l, F, "|"); for (i = 1; i <= NF_; i++) F[i] = ws(F[i]); ID = F[1]; sub(/ AMENDED$/, "", ID) }
function lab(k,   i) { for (i = 2; i <= NF_; i++) if (index(F[i], k ":") == 1) return ws(substr(F[i], length(k) + 2)); return "" }
function hist(f) { return f ~ /PRD-HISTORY-[^\/]*$/ }
BEGIN { T = "\t"; if (NP == "") NP = 4 }
MODE == "items" { if ($0 !~ /^[A-Z]+-[0-9]+([ \t]+AMENDED)?[ \t]*\|/) next; row($0)
  print ID T F[2] T F[3] T F[NP] T lab("fail-if") T lab("table") T lab("plain") T lab("feature") T (lab("phase") == "later" ? 1 : 0); next }
FNR == 1 { nf++; AP = 0; blk = ""; sec = ""; com = 0; NP = 5; hd = 1 }
/^## / { hd = 0 }
hd && /^grammar:[ \t]*[0-9.]+[ \t\r]*$/ { NP = 4 }
/^```/ { b = $0; sub(/^```/, "", b); sub(/[ \t\r]+$/, "", b); blk = (blk == "" ? (b == "" ? "-" : b) : ""); next }
blk == "" && /^## / { AP = ($0 ~ /^## Appends/); sec = ""; next }
blk == "" && /^### / { sec = $0; sub(/^### [ \t]*/, "", sec); sub(/[ \t\r]+$/, "", sec)
  if (AP) { na++; hn[sec]++; ref[na] = sec " #" hn[sec]; dt[na] = (match(sec, /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) ? substr(sec, RSTART, 10) : ""); nr[na] = 0 } next }
blk == "" && /<!--/ { com = 1 }
blk == "" && com { if (/-->/) com = 0; next }
blk == "" && !hist(FILENAME) && /^VID-QUESTION:/ { q = $0; sub(/^VID-QUESTION:[ \t]*/, "", q); id = ""; if (match(q, /^\(OQ-[0-9]+\)/)) { id = substr(q, 2, RLENGTH - 2); q = substr(q, RLENGTH + 1) }
  sub(/^[ \t]*A-[0-9]+ — /, "", q); print id T ws(q) > (OUT "/oq"); next }
blk == "" && /^review: (whole|final), / { n = $0; sub(/^[^,]*,[^,]*, */, "", n); sub(/ .*/, "", n)
  if (index($0, ", see ")) { s = $0; sub(/^.*, see /, "", s); s = ws(s); if (AP && !(s in rk)) rk[s] = na - 1; if (!(s in rn)) { rn[s] = "-"; ro[++rr] = s } }
  else if (sec != "") { if (!(sec in rn)) ro[++rr] = sec; rn[sec] = n; if (AP && !(sec in rk)) rk[sec] = na - 1 } next }
blk == "vid-prd-answers" && /^A-[0-9]+([ \t]+AMENDED)?[ \t]*\|/ { row($0); if (!(ID in who)) ao[++an] = ID
  who[ID] = F[2]; ad[ID] = F[3]; at[ID] = lab("A"); if (lab("Q") != "") aq[ID] = lab("Q"); de[ID] = lab("delegated"); next }
blk == "vid-prd-features" && /^FEAT-[0-9]+([ \t]+AMENDED)?[ \t]*\|/ { row($0); if (!(ID in fg)) fo[++fn] = ID; fg[ID] = F[2]; fm[ID] = F[3]; next }
blk == "vid-prd" && /^[A-Z]+-[0-9]+([ \t]+AMENDED)?[ \t]*\|/ { if (!AP && nf > 1) next
  row($0); w = F[(NP == 5 && (NF_ < 5 || F[5] ~ /^[a-z][a-z-]*:/)) ? 4 : NP] T lab("fail-if") T lab("table"); on = (lab("phase") == "later" ? 0 : 1); rq = (ID ~ /^(REQ|INV)-/)
  if (AP) { if (rq) nr[na]++; tr[++nt] = "T" T na T ID T ((ID in W) ? O[ID] : 0) T on T ((ID in W) ? W[ID] : T T) T w }
  if (!(ID in W)) io[++ni] = ID; W[ID] = w; O[ID] = on; next }
function base(   i, c) { for (i = 1; i <= ni; i++) if (io[i] ~ /^REQ-/ && O[io[i]]) c++; return c + 0 }
AP && !based { based = 1; bc = base() }
END { if (MODE == "items") exit
  s = OUT "/seq"; if (!based) bc = base(); print "B" T bc > s
  for (i = 1; i <= na; i++) print "A" T i T ref[i] T dt[i] T nr[i] > s
  for (i = 1; i <= nt; i++) print tr[i] > s
  for (i = 1; i <= ni; i++) print "E" T io[i] T W[io[i]] > s
  for (i = 1; i <= rr; i++) print "R" T ro[i] T rn[ro[i]] T ((ro[i] in rk) ? rk[ro[i]] : "-") > s
  for (i = 1; i <= an; i++) print ao[i] T who[ao[i]] T ad[ao[i]] T aq[ao[i]] T at[ao[i]] T de[ao[i]] > (OUT "/ans")
  for (i = 1; i <= fn; i++) print fo[i] T fg[fo[i]] T fm[fo[i]] > (OUT "/feat") }
