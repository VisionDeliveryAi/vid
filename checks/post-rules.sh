#!/bin/sh
# Purpose: the team's own rules for what ViD posts in GitHub manual (BL2-3 §3, §5, §6), the record .vid/tw/post-rules, read as text:
# no network, and no file of the team's is run. Run at the top of ViD's repository.
#   sh checks/post-rules.sh valid <draft>   the record's grammar (§3), one line a fault, `post-rules: refused — line <n>: <why>`, exit
#                1; exit 0 and nothing printed when the draft has none. Each line tab-separated, `#` lines and blank ones comments:
#                `source <path> <40-hex blob id>` (the id the copy's, .vid/tw/rules-src/<path> as git hashes it), `rule <post> <kind>
#                <value> <source>` (the source owner, labels, branch-rules or a source line's path), `form <post> <a file of ViD's
#                repository at HEAD>` (spec-ticket, ask, pr or commit; its first line the title, the rest the body, {vid-title} and
#                {vid-body} its placeholders, {vid-body} once, in the body), `unfollowed <post> <the rule in words> <source>`. The
#                kinds and the posts each may name: title (an extended regular expression) and section (a heading's words), the issue
#                posts (issue, ticket, spec-ticket, ask) and pr, title commit too; trailer (a line, {issue} allowed) pr and commit;
#                label (one of the copy's labels, .vid/tw/rules-src/@labels, its first field a line) the issue posts and pr; parent
#                (an issue number; for ticket and issue the setup's issue-parent: when set) and parent-list (a heading's words, with a
#                parent for the same post) the issue posts; name (an extended regular expression ViD's branch names match) branch.
#                Comments take none: a rule found for them is an unfollowed line
#   sh checks/post-rules.sh check <post> <title file> <body file>   every title and section rule of the post and of its family (issue,
#                for ticket, spec-ticket and ask) met: exit 0 and nothing printed; else one line a rule not met, `the team's rule
#                (<kind> <value>, from <source>) is not met by <post> "<title>": <what to change>`, exit 1. A section is met by a body
#                line whose text, less leading #, * and spaces and trailing :, * and spaces, is the rule's words. With no record, or a
#                record of no rule and no form line, nothing is checked
#   sh checks/post-rules.sh fill <post> <title file> <body file> <folder>   <folder>/title and <folder>/body: the post's form filled,
#                {vid-title} ViD's title and {vid-body} ViD's body whole; with no form for the post (no record, or one of no rule and
#                no form line), ViD's own, byte for byte
#   sh checks/post-rules.sh list <body file> <words> <n>   the parent's body with `- [ ] #<n>` added to the section whose heading
#                matches <words> as a section rule's does: after the section's last line that starts `- [`, else right after its
#                heading, with the heading's line ending; printed, exit 0. A section naming #<n> already as a word: nothing printed,
#                exit 3. No such heading: exit 1
# Exit 2 on a usage error.
# serves: tickets
set -u
LC_ALL=C; export LC_ALL
REC=.vid/tw/post-rules; SRC=.vid/tw/rules-src
usage() { sed -n '/^#   sh checks\/post-rules.sh/p' "$0" | sed 's/^#   /    /' | { echo 'post-rules: usage —'; cat; } >&2; exit 2; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# active: a record holding a rule or a form line; anything less changes no post (BL2-3 §3)
active() { [ -f "$REC" ] && tr -d '\r' < "$REC" | grep -qE '^(rule|form)	'; }
skey() { sed -n "s/^$1:[[:space:]]*//p" .vid/tw/settings 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//'; }
# fam <post>: the post and its family, a line each
fam() { echo "$1"; case $1 in ticket|spec-ticket|ask) echo issue ;; esac; }
# rules <post> <kind>: `<value>\t<source>` of each rule of that kind for the post or its family, in the record's order
rules() { fam "$1" > "$T/fam"; tr -d '\r' < "$REC" | awk -F'\t' -v k="$2" -v F="$T/fam" 'BEGIN { while ((getline l < F) > 0) P[l] = 1 } $1 == "rule" && ($2 in P) && $3 == k { print $4 "\t" $5 }'; }
# formof <post>: the form's path for the post, the first form line naming it
formof() { tr -d '\r' < "$REC" | awk -F'\t' -v p="$1" '$1 == "form" && $2 == p { print $3; exit }'; }
# norm: a heading's words as section reads them (BL2-3 §3)
NORM='function norm(s) { sub(/\r$/, "", s); sub(/^[#* \t]+/, "", s); sub(/[:* \t]+$/, "", s); return s }'
CMD=${1:-}; [ $# -gt 0 ] && shift
case "$CMD" in
  valid)
    [ $# -eq 1 ] && [ -f "$1" ] || usage
    tr -d '\r' < "$1" > "$T/d"; IP=$(skey issue-parent); case $IP in none) IP='' ;; esac
    # the structure, in one pass (the first reads the sources and parents): faults to $T/f, and what the shell checks to $T/todo
    awk -F'\t' -v IP="$IP" -v TD="$T/todo" '
      function bad(w) { print "line " FNR ": " w }
      BEGIN { n = split("issue ticket spec-ticket ask pr commit branch comment", a, " "); for (i = 1; i <= n; i++) POST[a[i]] = 1
        K["title"] = " issue ticket spec-ticket ask pr commit "; K["section"] = " issue ticket spec-ticket ask pr "; K["trailer"] = " pr commit "
        K["label"] = " issue ticket spec-ticket ask pr "; K["parent"] = " issue ticket spec-ticket ask "; K["parent-list"] = " issue ticket spec-ticket ask "; K["name"] = " branch "
        FP["spec-ticket"] = 1; FP["ask"] = 1; FP["pr"] = 1; FP["commit"] = 1 }
      FNR == NR { if ($1 == "source" && NF == 3) S[$2] = 1; if ($1 == "rule" && NF == 5 && $3 == "parent") PA[$2] = 1; next }
      /^#/ || /^[ \t]*$/ { next }
      $1 == "source" { if (NF != 3) { bad("a source line is `source<TAB><path><TAB><blob id>`"); next }
        if ($2 == "" || $2 ~ /^[\/@]/ || ("/" $2 "/") ~ /\/\.\.?\//) { bad("the source " $2 " is no path of the code repository"); next }
        if ($3 !~ /^[0-9a-f]+$/ || length($3) != 40) { bad("the source " $2 " has no 40-hex blob id"); next }
        print "src\t" FNR "\t" $2 "\t" $3 > TD; next }
      $1 == "rule" { if (NF != 5) { bad("a rule line is `rule<TAB><post><TAB><kind><TAB><value><TAB><source>`"); next }
        if (!($2 in POST)) { bad("the post " $2 " is none ViD makes (issue, ticket, spec-ticket, ask, pr, commit, branch, comment)"); next }
        if (!($3 in K)) { bad("the kind " $3 " is none of title, section, trailer, label, parent, parent-list, name"); next }
        if (index(K[$3], " " $2 " ") == 0) { bad("the kind " $3 " is not one " $2 " may name" ($2 == "comment" ? ": a rule for comments is recorded unfollowed" : "")); next }
        if ($5 != "owner" && $5 != "labels" && $5 != "branch-rules" && !($5 in S)) { bad("the source " $5 " is neither owner, labels, branch-rules nor a source line"); next }
        if ($4 ~ /^[ \t]*$/) { bad("the rule has no value"); next }
        if ($3 == "title") print "re\t" FNR "\t" $4 > TD
        else if ($3 == "name") print "name\t" FNR "\t" $4 > TD
        else if ($3 == "label") print "label\t" FNR "\t" $4 > TD
        else if ($3 == "parent") { if ($4 !~ /^[1-9][0-9]*$/) bad("the parent " $4 " is not an issue number")
          else if (IP != "" && ($2 == "ticket" || $2 == "issue") && $4 != IP) bad("the parent #" $4 " of " $2 " differs from the setup'"'"'s issue-parent: " IP) }
        else if ($3 == "parent-list" && !($2 in PA)) bad("a parent-list for " $2 " with no parent for " $2)
        next }
      $1 == "form" { if (NF != 3) { bad("a form line is `form<TAB><post><TAB><path>`"); next }
        if ($2 == "ticket") { bad("form ticket: a ticket'"'"'s form is the setup'"'"'s issue-form:"); next }
        if (!($2 in FP)) { bad("the post " $2 " takes no form (spec-ticket, ask, pr, commit)"); next }
        print "form\t" FNR "\t" $3 > TD; next }
      $1 == "unfollowed" { if (NF != 4) { bad("an unfollowed line is `unfollowed<TAB><post><TAB><the rule in words><TAB><source>`"); next }
        if (!($2 in POST)) bad("the post " $2 " is none ViD makes"); next }
      { bad("no known form of line (source, rule, form, unfollowed)") }' "$T/d" "$T/d" > "$T/f"
    touch "$T/todo" "$T/labels"; [ ! -f "$SRC/@labels" ] || tr -d '\r' < "$SRC/@labels" | cut -f1 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$' > "$T/labels" || :
    while IFS='	' read -r k n v w; do case $k in
      re|name) rc=0; printf 'x\n' | grep -Eq -- "$v" 2> /dev/null || rc=$?
        if [ "$rc" -gt 1 ]; then echo "line $n: $v is not an extended regular expression grep -E can read"
        elif [ "$k" = name ]; then for b in vid-spec/0123456789ab vid-plan; do printf '%s\n' "$b" | grep -Eq -- "$v" || { echo "line $n: ViD's branch names (vid-spec/<12 hex>, vid-plan) break the name rule $v: record it unfollowed"; break; }; done; fi ;;
      label) grep -qxF -- "$v" "$T/labels" || echo "line $n: the label $v is not one of the copy's labels ($SRC/@labels)" ;;
      src) if [ ! -f "$SRC/$v" ]; then echo "line $n: the source $v is not in the copy ($SRC)"
        elif [ "$(git hash-object "$SRC/$v")" != "$w" ]; then echo "line $n: the source $v's id $w is not the copy's"; fi ;;
      form) if [ "$(git cat-file -t "HEAD:$v" 2>/dev/null)" != blob ]; then echo "line $n: the form $v is not a file committed at HEAD"
        else git show "HEAD:$v" | tr -d '\r' > "$T/fm"
          awk -v n="$n" -v p="$v" 'NR == 1 && index($0, "{vid-body}") { t = 1 } NR > 1 { s = $0; while ((i = index(s, "{vid-body}")) > 0) { b++; s = substr(s, i + 10) } }
            { s = $0; while (match(s, /\{[^{}]+\}/)) { x = substr(s, RSTART, RLENGTH); if (x != "{vid-title}" && x != "{vid-body}" && !u) { print "line " n ": the form " p " holds " x ", a placeholder it does not know"; u = 1 } s = substr(s, RSTART + RLENGTH) } }
            END { if (t || b != 1) print "line " n ": the form " p " holds {vid-body} " (t ? "in its title line" : b + 0 " times") ", not once in its body" }' "$T/fm"; fi ;;
      esac; done < "$T/todo" >> "$T/f"
    [ ! -s "$T/f" ] || { sort -s -k2,2n "$T/f" | sed 's/^/post-rules: refused — /' >&2; exit 1; }
    exit 0 ;;
  check)
    [ $# -eq 3 ] && [ -f "$2" ] && [ -f "$3" ] || usage; P=$1
    active || exit 0
    TI=$(tr -d '\r' < "$2" | sed -n 1p); tr -d '\r' < "$3" > "$T/b"; FM=$(formof "$P"); IF=$(skey issue-form)
    # what to change: the form (form <post>, or issue-form: for a ticket), or a ticket's title with no form, --title
    fix() { if [ "$P" = ticket ]; then if [ -n "$IF" ]; then echo "change the issue form (issue-form: $IF) so it does"; elif [ "$1" = title ]; then echo 'give a title that does with --title "<title>"'; else echo 'post the ticket in an issue form (issue-form:) that does'; fi
      elif [ -n "$FM" ]; then echo "change the form $FM (form $P) so it does"; else echo "record a form for $P (form $P) that does"; fi; }
    : > "$T/o"
    rules "$P" title > "$T/r"; while IFS='	' read -r v s; do printf '%s\n' "$TI" | grep -Eq -- "$v" 2> /dev/null || echo "the team's rule (title $v, from $s) is not met by $P \"$TI\": $(fix title)" >> "$T/o"; done < "$T/r"
    rules "$P" section > "$T/r"; while IFS='	' read -r v s; do awk -v w="$v" "$NORM"' norm($0) == w { f = 1 } END { exit !f }' "$T/b" || echo "the team's rule (section $v, from $s) is not met by $P \"$TI\": $(fix section)" >> "$T/o"; done < "$T/r"
    [ ! -s "$T/o" ] || { cat "$T/o"; exit 1; }; exit 0 ;;
  fill)
    [ $# -eq 4 ] && [ -f "$2" ] && [ -f "$3" ] && [ -d "$4" ] || usage
    FM=''; ! active || FM=$(formof "$1")
    if [ -z "$FM" ]; then cat "$2" > "$4/title" && cat "$3" > "$4/body"; exit $?; fi
    git show "HEAD:$FM" > "$T/fm" 2>/dev/null || { echo "post-rules: the form $FM (form $1) could not be read at HEAD" >&2; exit 1; }
    tr -d '\r' < "$T/fm" > "$T/f"; TI=$(tr -d '\r' < "$2" | sed -n 1p)
    # {vid-title} and {vid-body} put in as text, never read as patterns: the body's lines whole, the line's text before and after them kept
    # ViD's title and the body's path through the environment, never awk -v, which reads backslash escapes (BL2-3 §3)
    export PRF_T="$TI" PRF_B="$3"
    sed -n 1p "$T/f" | sed 's/^#[[:space:]]*//' | awk 'BEGIN { t = ENVIRON["PRF_T"] } { o = ""; s = $0; while ((i = index(s, "{vid-title}")) > 0) { o = o substr(s, 1, i - 1) t; s = substr(s, i + 11) } print o s }' > "$4/title"
    sed 1d "$T/f" | awk 'BEGIN { t = ENVIRON["PRF_T"]; B = ENVIRON["PRF_B"] } { o = ""; s = $0; while ((i = index(s, "{vid-title}")) > 0) { o = o substr(s, 1, i - 1) t; s = substr(s, i + 11) } s = o s
        if ((i = index(s, "{vid-body}")) == 0) { print s; next }
        h = substr(s, 1, i - 1); e = substr(s, i + 10); n = 0; while ((getline l < B) > 0) L[++n] = l; close(B)
        if (n == 0) { print h e; next } for (j = 1; j <= n; j++) print (j == 1 ? h : "") L[j] (j == n ? e : "") }' > "$4/body"
    exit 0 ;;
  list)
    [ $# -eq 3 ] && [ -f "$1" ] || usage; case $3 in ''|*[!0-9]*) usage ;; esac
    awk -v w="$2" -v n="$3" "$NORM"'
      # a heading as Markdown reads one: up to three spaces, one to six "#", then a space, a tab or the end (or a bold line);
      # "#12 note" or "#later" at any indent is text of the section
      function head(s) { sub(/\r$/, "", s); if (s ~ /^ ? ? ?##?#?#?#?#?([ \t]|$)/) return 1; sub(/^[ \t]+/, "", s); return s ~ /^\*\*[^*].*\*\*:?[ \t]*$/ }
      { L[NR] = $0 } END {
        for (i = 1; i <= NR; i++) if (norm(L[i]) == w) { h = i; break } if (!h) exit 1
        a = h; for (i = h + 1; i <= NR && !head(L[i]); i++) { s = L[i]; if (index(s, "- [") == 1) a = i
          t = s; while (match(t, /#[0-9]+/)) { if (substr(t, RSTART + 1, RLENGTH - 1) == n && (RSTART == 1 || substr(t, RSTART - 1, 1) !~ /[A-Za-z0-9_]/)) exit 3; t = substr(t, RSTART + RLENGTH) } }
        cr = (L[h] ~ /\r$/) ? "\r" : ""
        for (i = 1; i <= NR; i++) { print L[i]; if (i == a) print "- [ ] #" n cr } }' "$1" ;;
  *) usage ;;
esac
