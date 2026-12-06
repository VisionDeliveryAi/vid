# Purpose: selftest fixture — the team's own rules for ViD's posts (BL2-3 §3, §5, §6). Sourced after form.sh (Env: CHECKS, T).
# pr_copy: the copy the read leaves (.vid/tw/rules-src/), made by hand here: a contributing guide of the toy team's, invented, and
#   the labels' names (@labels: ticket, spec, run, grade, deploy, bug, documentation); PR_SRC the guide's blob id
# pr_set <draft text>: the record installed (planner.sh setup post-rules) from the text, tab-separated lines; $T/prs the output
# pr_put <record text>: the record written as the install writes it (.vid/tw/post-rules), with no check, for the cases of its use
# pr_mark, pr_calls: the fake gh's calls made since the mark, each path cut to its last part and each 12-to-40 hex id to <h>, so a
#   call log compares with today's across runs and layouts
# pr_epic <n>: issue n's body on the fake, the team's epic: a Tasks section listing #1, then a Notes section
pr_copy() { mkdir -p .vid/tw/rules-src; printf '# Contributing\n\nTitles start with the step. Every ticket says when it is done.\n' > .vid/tw/rules-src/CONTRIBUTING.md
  printf 'ticket\nspec\nrun\ngrade\ndeploy\nbug\tSomething is wrong\ndocumentation\tDocs\n' > .vid/tw/rules-src/@labels; PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md); }
pr_set() { printf '%s\n' "$1" > "$T/prd"; sh "$CHECKS/planner.sh" setup post-rules "$T/prd" --words 'Yes, those are the team rules' > "$T/prs" 2>&1; }
pr_put() { mkdir -p .vid/tw; printf '%s\n' "$1" > .vid/tw/post-rules; }
pr_mark() { PRM=$(wc -l < "$FAKEGH/log" | tr -d ' '); }
pr_calls() { sed "1,${PRM}d" "$FAKEGH/log" | sed -e 's#^/[^ ]*/#<p>/#' -e 's# /[^ ]*/# <p>/#g' -e 's#@/[^ ]*/#@<p>/#g' -e 's/[0-9a-f]\{12,40\}/<h>/g'; }
pr_epic() { printf 'The toy release.\n\n## Tasks\n- [ ] #1\n\n## Notes\nKeep this line.\n' > "$FAKEGH/issues/$1/body"; }
