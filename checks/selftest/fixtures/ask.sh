# Purpose: selftest fixture — a request to who writes the spec (docs/specs/THREE-LAYERS-2-SPEC.md), on arch.sh's toy of either GitHub mode. Sourced by the ask-*
# cases once $T0 is made (Env: CHECKS, T0, and fail, their own). T is the mode's folder, P the project's, F the folder of the request that is out, K its number.
#   as_toy <auto|manual> [<spec-writer: value>]     the toy, entered, the setting written; as_noset, the line taken out
#   as_rq <verb> <item> [<for> [<more lines>]]      $T/rq, a request's file
#   AS <ask.sh's arguments>                         its exit in RC, its lines in $T/out, what it says to a person in $T/err
#   as_open <verb> <item> [<for> [<more lines>]]    new and open: K and F
#   as_does <command> <why> [<review> [<map>]]  the writer: that change made and drafted in F, and its answer written; as_says <words>, the answer alone
#   as_st <K>                                       its newest state; as_clean, fails unless the project's spec files are as HEAD holds them
#   as_n                                            how many drafts the project ever had
. "$CHECKS/selftest/fixtures/arch.sh"; . "$CHECKS/selftest/fixtures/change.sh"
as_noset() { grep -v '^spec-writer:' .vid/tw/settings > "$T/ts" || :; cat "$T/ts" > .vid/tw/settings; }
as_toy() { ar_toy "$1"; P=$PWD; as_noset; echo "spec-writer: ${2:-helper}" >> .vid/tw/settings; TMPDIR=$T/tmp; export TMPDIR; mkdir -p "$TMPDIR"; W='/vid fix: seen: the old words ; right: at once ; stays: the rest'; }
as_rq() { { echo "want: $1 what the item says"; echo "verb: $1"; echo "item: $2"; echo "for: ${3:-}"; echo 'words: "yes, at once" (the owner, now)'; echo 'because: somebody saw the old words'; echo 'touches: ROW-007'; echo 'stays: the rest'; [ -z "${4:-}" ] || printf '%s\n' "$4"; } > "$T/rq"; }
AS() { RC=0; sh "$CHECKS/ask.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
as_open() { as_rq "$@"; AS new "$T/rq"; [ "$RC" = 0 ] || fail "$MODE: the request was refused"; K=$(sed -n 's/^ask //p' "$T/out"); as_folder; }
as_folder() { AS open "$K"; [ "$RC" = 0 ] || fail "$MODE: no folder"; F=$(sed -n "s/^ask-folder $K //p" "$T/out"); [ -d "$F" ] || fail "$MODE: the folder it names is not there"; }
as_says() { printf '%s\n' "$1" > "$F/.vid/asked/answer"; }
as_does() { cd "$F"; eval "$1"; RC=0; sh "$CHECKS/land.sh" draft --review "${3:-$T/rv}" --why "$2" ${4:+--map "$4"} > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$MODE: the writer's draft was refused"; as_says "draft $(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out" | head -n 1)"; cd "$P"; }
as_st() { awk -v k="$1" '$2 == k { s = $1 } END { print s }' "$P/.vid/tw/asks/log"; }
as_clean() { [ -z "$(git status --porcelain)" ] && [ ! -e .vid/tw/asks/laid ] || fail "$MODE: $1 left the tree changed: $(git status --porcelain | head -n 3)"; }
as_n() { ar_drafts; }
