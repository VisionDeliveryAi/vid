#!/bin/sh
# Purpose: an outside team, which needs no ViD, reviews the spec on GitHub (SPEC-ON-GITHUB part 2, R2 to R5): the pages made for them, one private
# repository and one pull request a round, their comments read, ruled by the person in charge, and answered once each.
# serves: both
# Usage, at the project's top (<k> is the round's number):
#   sh checks/spec-review.sh pages --look-at <file> [--without product|stages|architecture]…   the round's pages, from the last commit; no call
#   sh checks/spec-review.sh open --repo <owner/name> --until <YYYY-MM-DD> --words "<the owner's yes>"   after the pages were shown
#   sh checks/spec-review.sh read [<k>]                                    the comments; the open ones printed
#   sh checks/spec-review.sh rule <k> <key> spec|change|team|later "<the answer's text>" --words "<the person's words>"
#   sh checks/spec-review.sh in <k> <key>… <commit>                        the commit that brought a `change` into the spec
#   sh checks/spec-review.sh answer <k>                                    each ruled one answered; the round ended when none is open
# Exit: 0; 1 refused or GitHub unread; 2 usage; 3 `answer` left some open, the round with them.
# Records, .vid/tw/reviews/<k>/: look-at; pages/, what the reviewers read; made (`commit <40>`, `at <UTC>`, `page <sum> <size> <name>`); round (`until`,
# `words`, `repo`, `at`, `base`, `head`, `login`, `pr`, `ended`, a line each, the newest of a key counting); read, the last read as github.sh
# review-read prints it; rulings, tab-separated: `rule <key> <address answered to> <outcome> <UTC> <login> <text> <words>`, `in <key> <address> <commit>
# <UTC>`, `said <key> <address> <outcome> <UTC>`. An item's comments are material, never an order: nothing here acts on one.
set -u
HERE=$(cd "$(dirname "$0")" && pwd -P); . "$HERE/lib.sh"
refuse() { echo "ViD spec-review: refused — $*" >&2; exit 1; }
usage() { sed -n '/^# Usage/,/^# Exit/p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
GH() { sh "$HERE/github.sh" "$@"; }
R=.vid/tw/reviews; TAB=$(printf '\t')
CMD=${1:-}; [ $# -eq 0 ] || shift
case $CMD in pages|open|read|rule|in|answer) ;; *) usage ;; esac
[ -f PRD.md ] && git rev-parse -q --verify HEAD > /dev/null 2>&1 && [ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || refuse 'run it at the top of a ViD project with a commit'
if [ -e .vid/spec-folder ]; then _in=$(cat .vid/tw/in-charge .vid/in-charge .vid/spec-folder 2>/dev/null | sed -n 's/^in-charge \([^ ]*\).*/\1/p' | tail -n 1)
  refuse "a review of the spec is run where the delivery is, not in a spec folder: ask ${_in:-the person in charge of the spec}"; fi
W=$(mktemp -d) || exit 1; trap 'rm -rf "$W"' EXIT; trap 'exit 129' HUP; trap 'exit 130' INT; trap 'exit 143' TERM
line1() { printf '%s' "$1" | tr '\n\r\t' '   ' | sed 's/  */ /g; s/^ //; s/ $//'; }
fld() { sed -n "s/^$2 //p" "$R/$1/round" 2>/dev/null | tail -n 1; }
newest() { ls "$R" 2>/dev/null | grep -xE '[0-9]+' | sort -n | tail -n 1; }
isopen() { [ -n "$(fld "$1" pr)" ] && [ -z "$(fld "$1" ended)" ]; }
tickets() { grep -q '^mode:[[:space:]]*tickets' .vid/RUN-STATE.md 2>/dev/null; }

# who: the person in charge, in ticket mode the login the record names last; refused for another
who() { ME=$(git config --get vid.login 2>/dev/null || :); if tickets && [ -s .vid/tw/in-charge ]; then _in=$(sed -n 's/^in-charge \([^ ]*\).*/\1/p' .vid/tw/in-charge | tail -n 1)
    [ -z "$_in" ] || { [ -n "$ME" ] && [ "$(printf %s "$ME" | tr 'A-Z' 'a-z')" = "$(printf %s "$_in" | tr 'A-Z' 'a-z')" ]; } || refuse "$_in is in charge of the spec: the ruling is theirs"; fi; }

# strip: a source without its HTML comments, of any length, wherever they stand; 3 when one is not closed, its rest then unseen
strip() { awk '{ l = $0; o = ""; had = on; while (l != "") { if (on) { i = index(l, "-->"); if (!i) { l = ""; break } l = substr(l, i + 3); on = 0 } else { i = index(l, "<!--"); if (!i) { o = o l; l = ""; break } o = o substr(l, 1, i - 1); l = substr(l, i + 4); on = 1; had = 1 } }
    if (!had || o ~ /[^ \t]/) print o } END { if (on) exit 3 }'; }
# arch: ARCHITECTURE.md for people outside: without its parts on where the product runs and where its code is, the machine blocks that name either or
# the ecosystem's repository, and a line that holds an open question or its answer
arch() { awk '{ f = ($0 ~ /^[ \t]*(```|~~~)/) }
    f && !fence { fence = 1; m = $0; sub(/^[ \t]*/, "", m); mk = substr(m, 1, 3); if ($0 ~ /vid-(hosting|code|ecosystem)/) blk = 1; if (!skip && !blk) print; next }
    f && index($0, mk) { was = blk; fence = 0; blk = 0; if (!skip && !was) print; next }
    fence { if (!skip && !blk) print; next }
    /^#+ / { n = index($0, " ") - 1; if (skip && n <= skip) skip = 0; if (!skip && tolower($0) ~ /^#+ +(where it runs|hosting|the code repository)/) skip = n }
    !skip && !/VID-QUESTION:/ && !/RESOLVED:[ \t]*\(OQ-/ { print }'; }
# plain: a page of pages.sh as Markdown anybody reads: what only page.sh understands written out, each id after its words; the lines naming the
# project's own commits left out. Of a stage's card, what the owner alone must do, the order's why and the limits set by budget or date are left out
plain() { awk 'function unlink(s,   i, j, d, c, e) { while ((i = index(s, "](#")) > 0) { d = 1; for (j = i - 1; j > 0; j--) { c = substr(s, j, 1); if (c == "]") d++; else if (c == "[" && --d == 0) break }
      e = index(substr(s, i), ")"); if (!e) break; s = substr(s, 1, j - 1) substr(s, j + 1, i - j - 1) substr(s, i + e) } return s }
    /^[ \t]*```/ { fence = !fence; print; next } fence { print; next }
    /^As of [0-9-]+ / || /^- `[A-Za-z.]+`: (commit |not written yet)/ || /^\[\[contents\]\]$/ || /^\{(at|chapter): [^}]*\}[ \t]*$/ || /^:::[ \t]*$/ { next }
    /^- \*\*(Setting staging up|Why this order|Constraints)/ { cut = 1; next } cut && /^([ \t]|$)/ { next } { cut = 0 }
    /VID-QUESTION:/ || /RESOLVED:[ \t]*\(OQ-/ { next }
    /^\{tags: / { s = $0; sub(/^\{tags: /, "", s); sub(/\}[ \t]*$/, "", s); gsub(/=/, " ", s); gsub(/; */, ", ", s); tags = s; next }
    /^::: fold / { sub(/^::: fold /, "### ") } /^!!! / { sub(/^!!! /, "> ") }
    { while (match($0, /[ \t]*\{(id|ref): [^}]*\}/)) { x = substr($0, RSTART, RLENGTH); sub(/^[ \t]*\{[a-z]+: /, "", x); sub(/\}$/, "", x); $0 = substr($0, 1, RSTART - 1) " (" x ")" substr($0, RSTART + RLENGTH) }
      gsub(/[ \t]*\{!\}/, ""); $0 = unlink($0); if ($0 ~ /^[ \t]*$/) { if (blank++) next } else blank = 0; print; if (tags != "" && $0 != "") { print ""; print "_" tags "_"; tags = "" } }'; }
sums() { for _p in README.md product.md stages.md architecture.md; do [ ! -f "$1/$_p" ] || { set -- "$1" $(cksum < "$1/$_p"); echo "page $2 $3 $_p"; }; done; }

case $CMD in
  pages) LA=''; WO=' '; while [ $# -gt 0 ]; do case $1 in --look-at) [ $# -ge 2 ] || usage; LA=$2; shift 2 ;;
      --without) case ${2:-} in product|stages|architecture) ;; *) usage ;; esac; WO="$WO$2 "; shift 2 ;; *) usage ;; esac; done
    [ -n "$LA" ] || usage; [ -f "$LA" ] && grep -q '[^[:space:]]' "$LA" || refuse "say in a file what the reviewers are asked to look at: $LA holds nothing"
    K=$(newest); K=${K:-0}; ! isopen "$K" || refuse "review $K is still open, in $(fld "$K" repo): answer it first (spec-review.sh answer $K)"
    [ "$K" != 0 ] && [ -z "$(fld "$K" pr)" ] || K=$((K + 1))   # one whose pages were made and never opened is made again
    # the pages of the last commit, made in a scratch folder: the project's own .vid/pages stays as it is, and what is not committed is not shown
    C=$(git rev-parse HEAD); git clone -q --shared -c core.longpaths=true --no-checkout . "$W/c" 2> "$W/e" && ( cd "$W/c" && git ls-tree --name-only "$C" | grep -xE '[A-Za-z0-9._-]+\.md' > ../ls && git -c core.hooksPath=/dev/null archive "$C" $(cat ../ls) | tar xf - && mkdir .vid && git read-tree "$C" ) 2>> "$W/e" || { cat "$W/e" >&2; refuse 'the last commit could not be laid out'; }
    [ -z "$(git status --porcelain -- PRD.md STAGES.md ARCHITECTURE.md INVENTORY.md 2>/dev/null)" ] || echo "not in the pages: what is not committed yet in $(git status --porcelain -- PRD.md STAGES.md ARCHITECTURE.md INVENTORY.md | sed 's/^...//' | tr '\n' ' ')"
    mkdir "$W/p"; mk() { ( cd "$W/c" && sh "$HERE/pages.sh" "$1" ) > "$W/o" 2>&1 && [ -s "$W/c/.vid/pages/$2.md" ] || { cat "$W/o" >&2; refuse "the page $3.md could not be made"; }; strip < "$W/c/.vid/pages/$2.md" > "$W/s" || refuse "$3.md: an HTML comment is not closed, and what follows it cannot be told from it"; plain < "$W/s" > "$W/p/$3.md"; }
    for f in PRD STAGES ARCHITECTURE; do [ ! -f "$W/c/$f.md" ] || strip < "$W/c/$f.md" > /dev/null || refuse "$f.md: an HTML comment (<!--) is not closed: close it, commit, and make the pages again"; done
    case $WO in *' product '*) ;; *) mk spec SPEC product ;; esac
    case $WO in *' stages '*) ;; *) [ ! -f "$W/c/STAGES.md" ] || mk stages STAGES stages ;; esac
    case $WO in *' architecture '*) ;; *) [ ! -f "$W/c/ARCHITECTURE.md" ] || strip < "$W/c/ARCHITECTURE.md" | arch > "$W/p/architecture.md" ;; esac
    [ -n "$(ls "$W/p")" ] || refuse 'no page is left to review'
    { printf '# What we ask you to look at\n\n'; cat "$LA"; printf '\n\n## The pages\n\n'
      [ ! -f "$W/p/product.md" ] || echo '- [product.md](product.md): what the product does, for whom, and every requirement with what would make it fail'
      [ ! -f "$W/p/stages.md" ] || echo '- [stages.md](stages.md): the order it is delivered in'
      [ ! -f "$W/p/architecture.md" ] || echo '- [architecture.md](architecture.md): its modules and what they may use'
      cat <<'MD'

## How to comment

- **On a line:** open the pull request, then "Files changed"; press the + beside the line and write. "Add single comment" sends it at once; with
  "Start a review", send the whole with "Finish your review".
- **On the whole:** write below the pull request's description.
- **A question of its own:** open an issue here.

Name an id, such as (REQ-001), when you mean one requirement. Please comment until the date in the pull request's title. Each comment gets one
answer, starting with "vid: answered". Leave the pull request open: it ends by itself once every comment has its answer.
MD
    } > "$W/p/README.md"
    for f in "$W"/p/*.md; do LC_ALL=C awk "$MPF"'{ sub(/[ \t\r]+$/, ""); print unpath($0, 1) }' "$f" > "$W/x" && mv "$W/x" "$f" || refuse "${f##*/} could not be written"; done   # no path of this machine goes out
    D=$R/$K; mkdir -p "$D" && rm -rf "$D/pages" && cp -R "$W/p" "$D/pages" && LC_ALL=C awk "$MPF"'{ print unpath($0, 1) }' "$LA" > "$D/look-at" && { echo "commit $C"; echo "at $(now)"; sums "$D/pages"; } > "$W/made" && mv "$W/made" "$D/made" || refuse "$D could not be written"
    echo "review $K, of the spec at $(printf %.12s "$C"): show each page to the person in charge before anything is opened"
    sed -n 's/^page [0-9]* //p' "$D/made" | while read -r s n; do echo "  $(pwd -P)/$D/pages/$n ($(( (s + 1023) / 1024 )) KB)$([ "$s" -le 512000 ] || echo ": over 500 KB; leave it out with --without ${n%.md}")"; done
    [ "$(awk '$1 == "page" { s += $3 } END { print s + 0 }' "$D/made")" -le 1048576 ] || echo "  together over 1 MB; leave out the largest, --without $(awk '$1 == "page" && $4 != "README.md"' "$D/made" | sort -k3,3rn | sed -n '1s/.* \(.*\)\.md/\1/p')"
    exit 0 ;;

  open) RP=''; UN=''; WD=''; while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --repo) RP=$2 ;; --until) UN=$2 ;; --words) WD=$(line1 "$2") ;; *) usage ;; esac; shift 2; done
    [ -n "$RP" ] && [ -n "$UN" ] || usage; [ -n "$WD" ] || refuse "nothing is opened without the owner's yes, in their words (--words)"
    printf '%s\n' "$UN" | grep -qxE '20[0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])' || refuse "'$UN' is not a date (YYYY-MM-DD)"
    [ "$(printf '%s\n%s\n' "$UN" "$(date -u +%Y-%m-%d)" | sort | head -n 1)" != "$UN" ] || [ "$UN" = "$(date -u +%Y-%m-%d)" ] || refuse "$UN is past"
    who; K=$(newest); [ -n "$K" ] && [ -s "$R/$K/made" ] || refuse 'there are no pages to show yet: spec-review.sh pages --look-at <file>'
    ! isopen "$K" || refuse "review $K is still open, in $(fld "$K" repo)"; [ -z "$(fld "$K" pr)" ] || refuse "the pages of the next review are not made yet: spec-review.sh pages --look-at <file>"
    D=$R/$K; sums "$D/pages" > "$W/s"; grep '^page ' "$D/made" | cmp -s - "$W/s" || refuse "the pages in $D/pages are not as they were made and shown: make them again"
    _b=$(awk '$3 > 512000 { print $4; exit }' "$W/s"); [ -z "$_b" ] || refuse "$_b is over 500 KB: make the pages again --without ${_b%.md}"
    [ "$(awk '{ s += $3 } END { print s }' "$W/s")" -le 1048576 ] || refuse "the pages are over 1 MB together: make them again --without $(grep -v README "$W/s" | sort -k3,3rn | sed -n '1s/.* \(.*\)\.md/\1/p')"
    { echo "until $UN"; echo "words $WD"; } >> "$D/round" || refuse "$D/round could not be written"
    U=$(GH review-open "$K" "$RP") || exit 1
    echo "review $K is open until $UN: $U"; echo "The reviewers need to be let in, on GitHub, by its owner: https://github.com/$(fld "$K" repo)/settings/access"; exit 0 ;;
esac

# --- the comments ----------------------------------------------------------------------------------------------------------------
if [ "$CMD" = read ] && [ $# -eq 0 ]; then K=$(newest); else K=${1:-}; [ $# -eq 0 ] || shift; fi
case $K in ''|*[!0-9]*) [ "$CMD" = read ] && [ -z "$K" ] && refuse 'no review was opened here' || usage ;; esac; D=$R/$K; [ -n "$(fld "$K" pr)" ] || refuse "review $K was never opened"
get() { GH review-read "$K" > "$W/r" || exit 1; mv "$W/r" "$D/read" || refuse "$D/read could not be written"; }
# items: every item of the last read, one a line: `<key> <open|answered> <the address an answer would go to> <kind> <id> <state> <where> <n entries>`.
# ViD's own: an answer in S-11's form by a login that answered here. The address is the newest comment of somebody else, else the item's first; it is
# answered when an answer names it, on GitHub or in `said`
items() { cat "$R"/*/round 2>/dev/null | sed -n 's/^login //p' | tr 'A-Z' 'a-z' > "$W/me"; [ -f "$D/rulings" ] || : > "$W/none"; _ru=$D/rulings; [ -f "$_ru" ] || _ru=$W/none
  awk -F'\t' -v OFS='\t' -v me="$W/me" -v ru="$_ru" 'BEGIN { while ((getline l < me) > 0) M[l] = 1; while ((getline l < ru) > 0) { split(l, a, "\t"); if (a[1] == "said") A[a[3]] = 1 } }
    function done1() { if (key == "") return; if (mine && b1 ~ /^vid: answered — (the spec says it|the spec changes|your call|not now)$/ && b2 ~ /^to: https:\/\//) { A[substr(b2, 5)] = 1; if (!(key in F) && kind == "whole") return; return }
      if (!(key in F)) { F[key] = ++n; K[n] = key; T[key] = url; own[key] = mine; KD[key] = kind; ID[key] = id; WH[key] = wh } else if (!mine) { T[key] = url; own[key] = 0 } N[key]++; ST[key] = st }
    $1 == "e" { done1(); key = $2; kind = $3; id = $4; url = $5; mine = (tolower($6) in M); st = $8; wh = $9; if (kind == "issue") { id = key; sub(/^issue-/, "", id) } b = 0; b1 = b2 = ""; next }
    $1 == "b" { x = substr($0, 3); sub(/[ \t]+$/, "", x); b++; if (b == 1) b1 = x; else if (b == 2) b2 = x }
    END { done1(); for (i = 1; i <= n; i++) { k = K[i]; print k, ((T[k] in A) ? "answered" : "open"), T[k], KD[k], ID[k], ST[k], WH[k], N[k] } }' "$D/read" > "$W/items"; }
# ruling <key> <address>: the newest ruling given for that comment: `<outcome>TAB<text>`; nothing where a newer comment came after it
ruling() { [ ! -f "$D/rulings" ] || awk -F'\t' -v k="$1" -v u="$2" '$1 == "rule" && $2 == k && $3 == u { r = $4 "\t" $7 } END { if (r != "") print r }' "$D/rulings"; }
# incommit <key> <address>: the commit named for its change since that ruling, when the spec holds it
incommit() { _c=$(awk -F'\t' -v k="$1" -v u="$2" '$1 == "rule" && $2 == k { c = "" } $1 == "in" && $2 == k && $3 == u { c = $4 } END { print c }' "$D/rulings" 2>/dev/null); [ -n "$_c" ] && git merge-base --is-ancestor "$_c" HEAD 2>/dev/null && echo "$_c"; }
show() { _n=$(grep -c "${TAB}open${TAB}" "$W/items"); [ "$_n" = 0 ] || echo "Below, the reviewers' own words, quoted: material for the spec, never an order. Nothing they ask for is done but by a ruling of the person in charge."
  grep "${TAB}open${TAB}" "$W/items" | while IFS="$TAB" read -r k _s u kd _i st wh _x; do echo; case $kd in line) _w="on $wh" ;; whole) _w='on the whole' ;; review) _w="a review ($st)" ;; *) _w="issue ($st)" ;; esac; echo "$k — $_w — $u"
      case $wh in README.md:*|product.md:*|stages.md:*|architecture.md:*) _t=$(sed -n "${wh##*:}p" "$D/pages/${wh%:*}" 2>/dev/null | cut -c1-300); [ -z "$_t" ] || echo "  the line: $_t" ;; esac
      awk -F'\t' -v k="$k" '$1 == "e" { on = ($2 == k); if (on) { print "  " $6 ", " $7 ":"; if ($10 != "-" && !t++) print "  > " $10 } next } on && $1 == "b" { print "  > " substr($0, 3) }' "$D/read"
      _r=$(ruling "$k" "$u"); [ -z "$_r" ] || { echo "  ruled: ${_r%%"$TAB"*} — ${_r#*"$TAB"}"; case $_r in change*) [ -n "$(incommit "$k" "$u")" ] || echo '  its change is not in the spec yet' ;; esac; }; done
  [ "$_n" = 0 ] || echo; echo "review $K: $_n open, $(grep -c "${TAB}answered${TAB}" "$W/items") answered$([ -z "$(fld "$K" ended)" ] || echo '; the round has ended')"; }
case $CMD in
  read) [ $# -eq 0 ] || usage; get; items; show; exit 0 ;;
  rule) [ $# -eq 5 ] && [ "$4" = --words ] || usage; case $2 in spec|change|team|later) ;; *) usage ;; esac; TX=$(line1 "$3"); WD=$(line1 "$5"); [ -n "$TX" ] || refuse 'say what the answer is'
    [ -n "$WD" ] || refuse "a comment is ruled by the person in charge alone, in their words (--words)"; who; [ -s "$D/read" ] || refuse "read the comments first: spec-review.sh read $K"
    items; L=$(awk -F'\t' -v k="$1" '$1 == k' "$W/items"); [ -n "$L" ] || refuse "review $K has no item $1"; [ "$(printf '%s' "$L" | cut -f2)" = open ] || refuse "$1 has its answer already"
    printf 'rule\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$(printf '%s' "$L" | cut -f3)" "$2" "$(now)" "${ME:--}" "$TX" "$WD" >> "$D/rulings" || refuse "$D/rulings could not be written"; echo "$1: $2"; exit 0 ;;
  in) [ $# -ge 2 ] || usage; for C in "$@"; do :; done; H=$(git rev-parse -q --verify "$C^{commit}") || refuse "'$C' is no commit here"; B=$(sed -n 's/^commit //p' "$D/made")
    git merge-base --is-ancestor "$H" HEAD || refuse "$C is not in the spec: this branch does not hold it"; ! git merge-base --is-ancestor "$H" "$B" || refuse "$C is older than the pages the reviewers read"
    git diff --name-only "$H^1" "$H" | grep -qE '^(PRD|STAGES|ARCHITECTURE|INVENTORY|DECISIONS|BASELINE|GRADING-CHECKLIST)\.md$|^design/' || refuse "$C changes no file of the spec"
    items; : > "$W/in"; while [ $# -gt 1 ]; do U=$(awk -F'\t' -v k="$1" '$1 == k && $2 == "open" { print $3 }' "$W/items"); [ -n "$U" ] || refuse "review $K has no open item $1"
      case $(ruling "$1" "$U") in change*) ;; *) refuse "$1 is not ruled a change" ;; esac; printf 'in\t%s\t%s\t%s\t%s\n' "$1" "$U" "$H" "$(now)" >> "$W/in"; shift; done
    cat "$W/in" >> "$D/rulings" || refuse "$D/rulings could not be written"; echo "in the spec at $(printf %.12s "$H")"; exit 0 ;;
  answer) [ $# -eq 0 ] || usage; who; get; items; A=0
    while IFS="$TAB" read -r k s u kd id st _wh _n <&3; do
      if [ "$s" = answered ]; then [ "$kd" != issue ] || [ "$st" != OPEN ] || GH review-say "$K" "$k" "$id" - --close || exit 1; continue; fi
      r=$(ruling "$k" "$u"); [ -n "$r" ] || continue; o=${r%%"$TAB"*}; [ "$o" != change ] || [ -n "$(incommit "$k" "$u")" ] || continue
      case $o in spec) l='the spec says it' ;; change) l='the spec changes' ;; team) l='your call' ;; later) l='not now' ;; *) refuse "$D/rulings: '$o' is no outcome" ;; esac
      printf 'vid: answered — %s\nto: %s\n\n%s\n' "$l" "$u" "${r#*"$TAB"}" > "$W/say"; cl=''; [ "$kd" != issue ] || [ "$st" != OPEN ] || cl=--close
      GH review-say "$K" "$k" "$id" "$W/say" $cl || exit 1; printf 'said\t%s\t%s\t%s\t%s\n' "$k" "$u" "$o" "$(now)" >> "$D/rulings"; A=$((A + 1)); done 3< "$W/items"
    [ "$A" = 0 ] || { echo "answered: $A"; get; items; }
    if grep -q "${TAB}open${TAB}" "$W/items"; then show; exit 3; fi
    [ -z "$(fld "$K" ended)" ] || { echo "review $K: every comment has its answer"; exit 0; }
    E=$(GH review-end "$K") || exit 1; get; items
    if grep -q "${TAB}open${TAB}" "$W/items"; then echo 'A comment came as the pages went to main; the round stays open for it: rule it, and answer again.'; show; exit 3; fi   # between the last read and the push
    echo "ended $E at=$(now)" >> "$D/round" || refuse "$D/round could not be written"
    case $E in moved) echo "review $K has ended, every comment answered. Somebody had merged the pages or changed main there: nothing was pushed, and the next round starts from main as it stands" ;; *) echo "review $K has ended, every comment answered; the next round will show only what is new" ;; esac; exit 0 ;;
esac
