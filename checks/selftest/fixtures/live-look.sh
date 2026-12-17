# Purpose: three folders to look at in the desktop app before a release, each changed every ten seconds while it is looked at: whether the
# panel holds the reader's place (LIVE-PANELS-SPEC §12), and the progress over time (PACE-TAB-SPEC §11). Run by a session, from anywhere, and by no case but live-look:
#   sh checks/selftest/fixtures/live-look.sh <a new folder>
#   sh checks/selftest/fixtures/live-look.sh turn <that folder> [<how many turns, default until stopped> [<seconds between two, default 10>]]
# The first makes, in the folder, `Big project` (tell-many.sh's project in GitHub auto, with ViD's console at a large project's size: nine
# stages of forty steps, three under way, 1,000 decisions, 600 messages, 300 findings, three DevAgents of 85 agents and 200 log entries each)
# and `Big DevAgent` (a watch folder of one such DevAgent, 1,000 decisions). The third, `Manual project`, is a small project in GitHub manual whose
# records, a hundred days of accepted tests up to the day it is made, are laid here and read by the real next-page.sh write: its list holds
# `pace`, My list and Progress at the panel's top, and that same line is the history of Big project's Progress tab. In it: three releases, twelve tests
# added forty days ago and eight three days ago, one opened again two days ago, a quicker last week, so that a period pressed gives a date and the
# line on a week ago both its parts; a turn accepts one test more. `turn` writes both consoles again, an entry more at the top of
# each list, each file whole before it takes the old one's place. The tabs to look at each reach `the end of this tab`: Project's last line,
# the last message of All messages' first page (in Messages), and the last row of Decisions' first page. No folder names a place on
# GitHub to read, so the panel reads none; this starts no model. Delete the folder after.
set -eu
use() { echo 'usage: sh live-look.sh <a new folder> | sh live-look.sh turn <its folder> [<turns> [<seconds>]]' >&2; exit 2; }
F=$(cd "$(dirname "$0")" && pwd -P)
# records <folder>: the small project's records as ViD's scripts would have left them by now: a ticket a day, its tests accepted that day at nine
# UTC, the newest just now; 400 tests in the plan when the first ticket went out, 420 now
records() { mkdir -p "$1/.vid/tw" "$1/.vid/plan" "$1/.vid/plans" "$1/.vid/decide/queue"; ( cd "$1"; git init -q .
    printf '# Small project — PRD\n' > PRD.md
    printf '# ARCHITECTURE\n\n| Module | Responsibility | Owned tables/data | Public surface | Dependents |\n|---|---|---|---|---|\n| web | the pages | none | the pages | none |\n' > ARCHITECTURE.md
    printf '# Small project — PLAN\n\n## Rows\n\n```vid-rows\nstanding rehearsal | none: a look alone\nstanding sign-in | none: a look alone\nstanding fields | none: a look alone\nstanding work | none: a look alone\n```\n' > PLAN.md
    printf 'repo: owner/code\nlabels-prefix:\nteam: Core | all | strict | one person\n' > .vid/tw/settings
    printf 'setup-answered key=github-mode value="manual" words="a look at the panel" at=2026-01-01T09:00:00Z\n' > .vid/plan/setup
    awk -v NOW="$(date +%s)" "$TIME"'
      function row(i) { return sprintf("ROW-%03d", i) }
      # the release of test i; the plan as it stood at its v-th change, its block and its kept copy: the last twenty tests are the added ones
      function rel(i) { return i <= 20 ? 0 : i <= 240 || i > 412 ? 1 : 2 }
      function step(f, id, what, a, z) { print "step " id " | name: " what " | modules: web | builds-on: " (id == "S01" ? "-" : "S01") " | rows: " row(a) ".." row(z) " | lane: core" (id == "S01" ? " | kind: skeleton" : "") > f }
      function plan(f, v,   i, n) { step(f, "S01", "the first page", 1, 20); n = 1
        for (i = 21; i < 400; i += 20) step(f, sprintf("S%02d", ++n), "part " n " of the product", i, i + 19)
        if (v > 1) step(f, "S21", "what the owner added first", 401, 412); if (v > 2) step(f, "S22", "what the owner added this week", 413, 420) }
      BEGIN { D0 = int(NOW / 86400); H = 9 * 3600
        print "# Small project — TEST INVENTORY\n\n## Rows\n\n```vid-inventory\ngrammar: 0.9.3" > "INVENTORY.md"
        for (i = 1; i <= 420; i++) print row(i) " | behavior | REQ-001 | anonymous | n/a | Promise " i " of the small project holds. Fails if it does not. | REQ-001 | owed: spec-only — first stage | origin: REQ-001" > "INVENTORY.md"
        print "```" > "INVENTORY.md"
        print "# Small project — STAGES\n\n```vid-stages\nSTAGE-0 | The skeleton | technical\nSTAGE-1 | The daily work | features: FEAT-01\nSTAGE-2 | The reports | features: FEAT-02" > "STAGES.md"
        for (i = 1; i <= 420; i++) print "row: " row(i) " -> STAGE-" rel(i) > "STAGES.md"; print "```" > "STAGES.md"
        print "mode: tickets\nplan: required\nrun: waiting\nstage: 1\n\n## The plan\n\n```vid-plan" > ".vid/RUN-STATE.md"; plan(".vid/RUN-STATE.md", 3); print "```" > ".vid/RUN-STATE.md"
        split("100 40 3", A, " "); for (v = 1; v <= 3; v++) { h = sprintf("%012d", v); plan(".vid/plans/" h ".plan", v); print "plan-change id=PC-" v " kind=create hash=" h " why=\"the look\" at=" t((D0 - A[v]) * 86400 + H) > ".vid/metrics-events" }
        # two a day and none on each seventh, three a day in the week before the last, four in the last, one today
        r = 1; for (d = 100; d >= 0; d--) { k = d > 14 ? (d % 7 ? 2 : 0) : d > 7 ? 3 : d ? 4 : 1; if (!k) continue
          print r, k, (d ? t((D0 - d) * 86400 + H) : t(NOW)) > "days"; r += k }
        print "close-failing step=S03 row=" row(50) " issue=1 at=" t((D0 - 2) * 86400 + H + 60) > ".vid/metrics-events" }' < /dev/null
    while read -r r k w; do taken "$r" "$k" "$w"; done < days; rm days
    echo "row ROW-050 failing | the look" >> .vid/tw/handed
    git add -A; git -c user.name=look -c user.email=look@example.invalid commit -qm 'the small project'; git rev-parse HEAD > .vid/tw/applied
    sh "$F/../../queue.sh" backlog add 'look at the progress over time' > /dev/null; sh "$F/../../face.sh" standing > /dev/null 2>&1 || : ); }
# taken <first> <how many> <time>: in the small project, a ticket of those tests published, merged and accepted at that time
taken() { awk -v R="$1" -v K="$2" -v W="$3" 'BEGIN { n = 100 + R; h = sprintf("%012d", n); H = h h h "0000"; s = sprintf("S%02d", int((R - 1) / 20) + 1)
    for (i = R; i < R + K; i++) { x = sprintf("ROW-%03d", i); l = l (l == "" ? "" : ",") x; print W "\tstep-" n "\t" h "\t" x "\taccepted" >> ".vid/decide/log"; print "row " x " accepted | the look" >> ".vid/tw/handed" }
    print "published " n " kind=step step=" s " rows=" l " at=" W >> ".vid/tw/log"; print "step-" n "-" h "\t" n "\t" H "\t" H >> ".vid/decide/merges"; print "step-" n " " n " " h " at=" W >> ".vid/decide/accepted-at" }' < /dev/null; }
# listed <folder>: the small project's list written by the real script, its history in it
listed() { ( cd "$1" && sh "$F/../../next-page.sh" write > /dev/null && grep -q '^"pace":' .vid/face/list.json ) || { echo 'live-look.sh: the list of the small project holds no history' >&2; exit 1; }; }
# a time, in seconds, as UTC
TIME='function t(s,   d, z, e, y, m, x) { d = int(s / 86400); z = d + 719468; e = z % 146097; y = int((e - int(e / 1460) + int(e / 36524) - int(e / 146096)) / 365); x = e - (365 * y + int(y / 4) - int(y / 100)); m = int((5 * x + 2) / 153)
  return sprintf("%04d-%02d-%02dT%02d:%02d:%02dZ", y + int(z / 146097) * 400 + (m >= 10), m < 10 ? m + 3 : m - 9, x - int((153 * m + 2) / 5) + 1, int(s % 86400 / 3600), int(s % 3600 / 60), s % 60) }'
# laid <folder> <turn>: both consoles as they stand after so many turns
laid() { _s=$(cat "$1/start"); _n=$(date +%s); _p=$(sed -n 's/^\("pace":.*\),$/\1/p' "$1/Manual project/.vid/face/list.json")
  for _w in vid dev; do case $_w in vid) _f="$1/Big project/.vid/face/console.json" ;; *) _f="$1/Big DevAgent/.vid-watch/console.json" ;; esac
    awk -v K="$2" -v S="$_s" -v NOW="$_n" -v WHAT="$_w" -v P="$_p" "$TIME"'
    function day(s,   x) { x = t(s); return (substr(x, 9, 2) + 0) " " substr("JanFebMarAprMayJunJulAugSepOctNovDec", substr(x, 6, 2) * 3 - 2, 3) }
    function q(s) { return "\"" s "\"" }
    # words of the size a real record carries
    function W(i, what) { return what " " i ": words of the size a real record carries, a sentence long and then some more of it" }
    # entry i of a list that held n at the start: those in it then an hour apart back from the start, each later one at its turn
    function at(i, n) { return i > n ? S + (i - n) * 10 : S - (n - i + 1) * 3600 }
    function entry(i, n, s) { return "{\"day\":" q(day(at(i, n))) ",\"time\":" q(substr(t(at(i, n)), 12, 5)) ",\"text\":" q(s) "}" }
    function stages(   n, j, g, e, o) { for (n = 0; n < 9; n++) { printf("%s{\"n\":%d,\"name\":%s,\"state\":%s,\"rung\":%d,\"facts\":[%s],", n ? "," : "", n, q(W(n, "Stage")), q(n < 2 ? "closed" : n < 5 ? "building" : "later"), n < 2 ? 6 : 0, q(W(n, "Fact")))
        # a step more a turn in the first stage under way, sixty at most
        e = 40 + (n == 2 ? (K < 60 ? K : 60) : 0); printf("\"steps\":%d,\"waves\":[", e)
        if (n >= 2 && n < 5) { printf("{\"wave\":1,\"steps\":["); for (j = e; j >= 1; j--) { g = j > 40 ? "ongoing" : j % 3 == 0 ? "done" : j % 3 == 1 ? "ongoing" : "not started"
          printf("%s{\"id\":\"S%d.%d\",\"name\":%s,\"ticket\":%d,\"state\":%s,\"after\":\"\",\"group\":%s,\"devagent\":%s,\"waits\":\"\"}", j < e ? "," : "", n, j, q("A step named as long as a real one is " j), 300 + n * 100 + j, q(g == "done" ? "merged" : g == "ongoing" ? "building" : "after"), q(g), q(g == "ongoing" ? "core-a" : "")) }
          printf("]}") }
        printf("]}") } }
    # the tests accepted by now, as the history ends: the Project tab and the Progress tab say one number
    function accepted(   d, x) { split(P, d, "],\"releases\""); x = d[1]; sub(/.*\[/, "", x); split(x, d, ","); return d[2] + 0 }
    function board(   i) { printf("{\"title\":\"Big project\",\"run\":%s,\"asOf\":%s,\"counts\":{\"stage\":\"2\",\"stageOf\":\"8\",\"stagesClosed\":2,\"stages\":9,\"stepsClosed\":120,\"steps\":%d,\"tickets\":240,\"ticketsOpen\":80,\"merged\":%d,\"rowsAccepted\":%d,\"waiting\":3,\"waitingFirst\":\"a setting\",\"devagents\":[\"core-a\",\"core-b\",\"core-c\"]},", q("Turn " K " of the look."), q(substr(t(NOW), 1, 16) " UTC"), 360 + K, 160 + K, accepted())
      printf("\"now\":["); for (i = 4 + K; i >= 1 && i > K - 4; i--) printf("%s%s", i < 4 + K ? "," : "", q(W(i, "Happening"))); printf("],\"next\":[%s],\"waitingWords\":[%s],\"stages\":[", q(W(1, "Next")), q(W(1, "Waiting"))); stages()
      printf("],\"questions\":["); for (i = 60 + K; i >= 1; i--) printf("%s{\"q\":\"Q%d\",\"asked\":%s,\"ruling\":%s,\"open\":%s}", i < 60 + K ? "," : "", i, q(W(i, "Asked")), q(i % 4 ? W(i, "Ruling") : "waiting"), i % 4 ? "false" : "true")
      # fifteen are drawn: the last of them says where the tab ends
      printf("],\"done\":["); for (i = 14 + K; i > K; i--) printf("%s,", entry(i, 14, W(i, "Done"))); printf("%s],\"doneMore\":0}", entry(K, 14 + K, "the end of this tab")) }
    # the last row of the first page says where the tab ends
    function cards(dev,   i, n) { n = 1000 + K; for (i = n; i >= 1; i--) { printf("%s{\"id\":\"%s%d\",\"family\":\"%s\",\"what\":%s,\"who\":%s,\"why\":%s,\"when\":%s,\"module\":%s,\"moved\":\"\"", i < n ? "," : "", dev ? "D-" : "ROW-", 1000 + i, substr("PBTAO", i % 5 + 1, 1), q(n - i == 24 ? "the end of this tab" : W(i, "A decision")), q(dev ? "builder" : "ViD (its newest decision on the row)"), q(W(i, "Why")), q(t(at(i, 1000))), q(dev ? "module-" (i % 8) : ""))
        if (dev) printf(",\"size\":\"read\",\"isNew\":%s,\"thisDevAgent\":true,\"flags\":[{\"n\":%d,\"words\":\"\",\"agent\":false},{\"n\":9,\"words\":\"\",\"agent\":true}],\"checked\":\"\",\"checkedState\":\"none\",\"binds\":%s,\"held\":%s,\"questions\":[],\"trace\":[],\"decide\":{\"ok\":false,\"why\":\"a look alone\"}", i % 4 ? "false" : "true", 1 + i % 8, q(W(i, "Binds")), q(W(i, "Held")))
        printf("}") } }
    function devagent(name, own,   i, j) { printf("{\"format\":1,\"written\":%s,\"mode\":\"auto\",\"name\":\"%s\",\"login\":\"\",\"lanes\":[\"core\"],\"keeps\":\"an engineer\",\"project\":\"Big project\",\"stage\":\"2\",\"about\":%s,\"projectRight\":%s,\"notes\":{\"saved\":%s,\"behind\":false,\"why\":\"\"},", q(t(NOW)), name, q(W(1, "About")), own ? "true" : "false", q(t(NOW)))
      printf("\"counts\":{\"held\":30,\"open\":4,\"merged\":26,\"mergedOf\":30,\"agents\":%d,\"runs\":40,\"testMinutes\":300,\"questions\":40,\"answered\":20,\"lost\":0,\"newForYou\":250},\"now\":[%s],\"next\":[%s],\"tickets\":[", 85 + K, q(W(K, "Happening")), q(W(1, "Next")))
      for (i = 1; i <= 30; i++) { printf("%s{\"step\":\"S2.%d\",\"ticket\":%d,\"pr\":null,\"title\":%s,\"state\":\"%s\",\"facts\":%s,\"rungs\":[", i > 1 ? "," : "", i, 100 + i, q(W(i, "Ticket")), i < 5 ? "building" : "merged", q(W(i, "Facts")))
        for (j = 1; j <= 11; j++) printf("%s{\"name\":\"rung %d\",\"done\":%s,\"now\":%s,\"note\":\"\"}", j > 1 ? "," : "", j, (i > 4 || j < 5) ? "true" : "false", (i < 5 && j == 5) ? "true" : "false"); printf("]}") }
      printf("],\"agents\":["); for (i = 85 + K; i >= 1; i--) printf("%s{\"agent\":\"builder-%d\",\"ticket\":%d,\"job\":%s,\"min\":\"12.5\",\"outcome\":%s}", i < 85 + K ? "," : "", i, 100 + i % 30, q(W(i, "Job")), q(W(i, "Outcome")))
      printf("],\"runs\":["); for (i = 40; i >= 1; i--) printf("%s{\"report\":\"pr-%d-1\",\"kind\":\"#%d head run\",\"min\":\"~9\",\"result\":%s}", i < 40 ? "," : "", 200 + i, 100 + i, q(W(i, "Result")))
      printf("],\"log\":["); for (i = 200 + K; i >= 1; i--) printf("%s%s", i < 200 + K ? "," : "", entry(i, 200, W(i, "Log entry")))
      printf("],\"logMore\":0,\"questions\":["); for (i = 40; i >= 1; i--) printf("%s{\"state\":\"%s\",\"ticket\":%d,\"role\":\"TA\",\"text\":%s}", i < 40 ? "," : "", i % 2 ? "answered" : "waiting", 100 + i % 30, q(W(i, "Question")))
      printf("],\"questionsMore\":0,\"standIns\":["); for (i = 20; i >= 1; i--) printf("%s{\"kind\":\"stand-in\",\"text\":%s}", i < 20 ? "," : "", q(W(i, "Stand-in")))
      printf("],\"hours\":8,\"form\":null,\"cards\":["); if (own) cards(1); printf("],\"board\":"); if (own) board(); else printf("null"); printf("}") }
    # as checks/tell.sh json writes them: the newest fifteen open; the twenty-fifth, the last of the first page, says where the tab ends and is
    # in no list above it (its end, as those after it, more than a day ago)
    function messages(   i, n, p, a, op) { n = 600 + K; printf("{\"manual\":false,\"all\":["); for (i = n; i >= 1; i--) { p = n - i + 1; a = at(i, 600); op = p <= 15
        printf("%s{\"k\":%d,\"n\":%d,\"kind\":\"do\",\"to\":\"core-a\",\"say\":%s,\"state\":\"%s\",\"open\":%s,\"sent\":%s,\"taken\":\"\",\"done\":%s,\"asked\":\"\",\"over\":%s,\"url\":\"https://github.com/owner/code/issues/%d#issuecomment-%d\"}", p > 1 ? "," : "", i, 100 + i, q(p == 25 ? "the end of this tab" : "Message " i ": the report of the newest deploy is missing from this issue. Post it here again."), op ? "not read yet" : "done", op ? "true" : "false", q(t(a)), q(op ? "" : t(a + 600)), q(op ? "" : t(p < 25 ? NOW - p * 1800 : NOW - 259200 - p)), 100 + i, 9000 + i) }
      printf("]}") }
    BEGIN { if (WHAT == "dev") { devagent("core-a", 1); print ""; exit }
      printf("{\"format\":1,\"kind\":\"vid\",\"written\":%s,\"title\":\"Big project\",\"repo\":\"owner/code\",\"mode\":\"auto\",\"name\":\"\",\"login\":\"\",\"lanes\":[],\"keeps\":\"\",\"project\":\"Big project\",\"stage\":\"\",\"about\":\"\",\"projectRight\":true,\"form\":null,\"cards\":[", q(t(NOW))); cards(0)
      printf("],\"board\":"); board(); printf(",\"boardWhy\":\"\",\"findings\":{\"path\":\".vid/decide/queue.html\",\"md\":\"# ViD: what waits on the owner\\n\\n## Held\\n\\n")
      for (i = 40 + K; i >= 1; i--) printf("### ROW-%d\\n\\n- step-%d, at a1b2c3: %s\\n\\n", i, i, W(i, "evidence missing"))
      printf("## Findings\\n\\n| Severity | Tag | Finding |\\n|---|---|---|\\n"); for (i = 300 + K; i >= 1; i--) printf("| high | ROW-%d | %s |\\n", i, W(i, "A finding"))
      printf("\"},\"replans\":[],\"stages\":["); for (i = 1; i >= 0; i--) printf("%s{\"n\":%d,\"name\":%s,\"candidate\":1,\"md\":%s,\"path\":\".vid/decide/stage/%d/1/summary.md\"}", i < 1 ? "," : "", i, q(W(i, "Stage")), q("# Stage " i ", closed\\n\\n" W(i, "Summary")), i)
      printf("],\"completion\":null,%s,\"messages\":", P); messages(); printf(",\"devagents\":["); for (i = 1; i <= 3; i++) { printf("%s{\"name\":\"core-%s\",\"why\":\"\",\"posted\":%s,\"read\":%s,\"file\":", i > 1 ? "," : "", substr("abc", i, 1), q(t(NOW)), q(t(NOW))); devagent("core-" substr("abc", i, 1), 0); printf("}") }
      print "]}" }' < /dev/null > "$_f.new"; mv "$_f.new" "$_f"; done; }
case ${1:-} in
turn) [ $# -ge 2 ] && [ $# -le 4 ] && [ -f "$2/turn" ] && [ -f "$2/start" ] || use
  case ${3:-}${4:-} in *[!0-9]*) use ;; esac
  n=0; while [ -z "${3:-}" ] || [ "$n" -lt "$3" ]; do [ "$n" = 0 ] || sleep "${4:-10}"; k=$(($(cat "$2/turn") + 1)); ( cd "$2/Manual project" && next=$((198 + k)) && { [ "$next" -gt 412 ] || taken "$next" 1 "$(date -u +%Y-%m-%dT%H:%M:%SZ)"; } ) && listed "$2/Manual project"; laid "$2" "$k"; echo "$k" > "$2/turn"; n=$((n + 1)); echo "turn $k at $(date +%H:%M:%S)"; done ;;
''|-*) use ;;
*) [ $# = 1 ] && [ ! -e "$1" ] || use
  mkdir -p "$1"; D=$(cd "$1" && pwd -P); sh "$F/tell-many.sh" "$D/Big project" 600 console > /dev/null
  mkdir -p "$D/Big DevAgent/.vid-watch"; git init -q "$D/Big DevAgent"; records "$D/Manual project"; listed "$D/Manual project"; date +%s > "$D/start"; echo 0 > "$D/turn"; laid "$D" 0
  printf 'made: %s\n' "$D/Big project" "$D/Big DevAgent" "$D/Manual project" ;;
esac
