# Purpose: selftest fixture — ECOSYSTEM's made-up hub and systems (docs/specs/ECOSYSTEM.md §15, made-up data only). Sourced (Env:
# CHECKS, T). Two systems and the hub, all local, nothing reaching the network:
#   Orders ($T/orders): a ViD project providing `I-07 v1` (its block `provides: I-07 v1 — REQ-101 REQ-102`, and its vid-contract
#     block for I-07 v1: operation place-order, message order-placed, examples EX-1 and EX-2), PRD.md holding those rows;
#     $ECO_ORDERS its commit, the interface's defined-at.
#   The hub, acme-eco/hub ($ECO_HUB): a bare repository at $FAKEGH/repos/acme-eco%hub/remote.git ($ECO_BARE), served by the fake gh
#     as a repository it made (its pushes in the write log). Its main: ECOSYSTEM.md (two person lines), interfaces/I-07/interface.md
#     (provider orders, `v1 | published 2026-10-01`, defined-at $ECO_ORDERS, REQ-101 and REQ-102 verbatim, then Orders' vid-contract
#     block copied verbatim under v1), systems/orders/system.md
#     (gate G-1, open, due 2026-12-15), outside/billing.md (steward core, one notice), decisions/E-001.md, then
#     systems/orders/index.md and systems/shop/index.md as `ecosystem.sh index` generates them. $ECO_C1 is the first main (the
#     commit Shop's links cite), $ECO_MAIN the main after the indexes.
#   Shop ($T/shop, the folder the case is left in): a ViD project in develop (RUN-STATE with no mode: line, a plan of S01 in stage 1
#     and S02 in stage 2), ARCHITECTURE.md's block consuming `I-07 v1 >= orders-client 1.2.0 via SEAM-001` and the outside billing
#     store via SEAM-002, then its copy of I-07 v1's vid-contract block (the hub's at $ECO_C1, the commit its pin cites),
#     INVENTORY.md with SEAM-001's row naming `I-07 v1` (`peer: orders`) and SEAM-002's naming outside/billing (`peer: outside`),
#     STAGES.md with `outside: STAGE-1 needs I-07 v1 published — …` and `outside: STAGE-2 needs gate orders/G-1 met — …`.
#   $ECO_CONTRACT: the file holding Orders' vid-contract block, fences included.
# Functions (each a hub change as GitHub keeps it, by plumbing on the bare repository, so nothing is logged as pushed):
#   eco_world                     the whole scene above, the fake gh (tickets.sh's gh_fake) first on PATH
#   eco_hub_merge <message> <path> <file|-> …   a change merged into the hub's main: a commit on main's tip changing each path to
#                                 that file's content (- deletes it), merged by a merge commit, as `gh pr merge --merge` lands one;
#                                 prints the new main ($ECO_MAIN)
#   eco_hub_pr <branch> <message> <path> <file|-> …   a hub pull request from a new branch holding that change on main's tip, as
#                                 `gh pr create` keeps it (prs/<n>/ in the hub's folder, refs/pull/<n>/head); prints its number
#   eco_hub_move <n> <message> <path> <file|-> …   pull request n's head moved by a commit on its branch; prints the new head
#   eco_hub_show <path> [<commit>]   the file at the hub's main (or that commit)
#   eco_link <path> [<commit>]    the hub blob link of a path at a commit ($ECO_MAIN when none)
#   eco_mode auto|manual|develop [<clone>]   the current project in that mode: ticket mode (RUN-STATE `mode: tickets`, the setup's
#                                 github-mode answered, TW's settings as tw-toy.sh writes them) in GitHub auto or manual; develop
#                                 (no mode: line, the plan block in develop's form: its seam rows and needs lines dropped, a shared:
#                                 line) with .vid/ecosystem's `clone: <clone>` ($T/hub-clone when none), cloned from the hub when not there
#   eco_clone_sync [<clone>]      the owner's refresh of develop's clone: its main moved to the hub's main
. "$CHECKS/selftest/fixtures/tickets.sh"
ECO_HUB=acme-eco/hub
eco_g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
eco_bg() { GIT_AUTHOR_NAME=hub GIT_AUTHOR_EMAIL=hub@example.invalid GIT_COMMITTER_NAME=hub GIT_COMMITTER_EMAIL=hub@example.invalid git --git-dir="$ECO_BARE" "$@"; }
# eco_commit <parent> <message> <path> <file|-> …: a commit of the bare repository, the parent's tree with those paths changed; prints it
# (a deletion by --index-info's mode 0 line: --force-remove wants a work tree, which the bare hub has none of)
eco_commit() { _ep=$1; _em=$2; shift 2; _ei=$T/.eco-index; rm -f "$_ei"
  if [ -n "$_ep" ]; then GIT_INDEX_FILE=$_ei eco_bg read-tree "$_ep"; else GIT_INDEX_FILE=$_ei eco_bg read-tree --empty; fi || return 1
  while [ $# -ge 2 ]; do if [ "$2" = - ]; then printf '0 %s\t%s\n' 0000000000000000000000000000000000000000 "$1" | GIT_INDEX_FILE=$_ei eco_bg update-index --index-info || return 1
    else _eb=$(eco_bg hash-object -w -- "$2") && GIT_INDEX_FILE=$_ei eco_bg update-index --add --cacheinfo "100644,$_eb,$1" || return 1; fi; shift 2; done
  _et=$(GIT_INDEX_FILE=$_ei eco_bg write-tree) || return 1; rm -f "$_ei"
  if [ -n "$_ep" ]; then eco_bg commit-tree "$_et" -p "$_ep" -m "$_em"; else eco_bg commit-tree "$_et" -m "$_em"; fi; }
eco_hub_merge() { _m0=$(eco_bg rev-parse refs/heads/main) && _ms=$(eco_commit "$_m0" "$@") && _mt=$(eco_bg rev-parse "$_ms^{tree}") &&
  _mm=$(eco_bg commit-tree "$_mt" -p "$_m0" -p "$_ms" -m "Merge: $1") && eco_bg update-ref refs/heads/main "$_mm" "$_m0" || return 1; ECO_MAIN=$_mm; echo "$_mm"; }
eco_hub_pr() { _pb=$1; shift; _pc=$(eco_commit "$(eco_bg rev-parse refs/heads/main)" "$@") && eco_bg update-ref "refs/heads/$_pb" "$_pc" || return 1
  _pn=$(( $(cat "$ECO_HD/next" 2>/dev/null || echo 0) + 1 )); echo "$_pn" > "$ECO_HD/next"; _pd=$ECO_HD/prs/$_pn; mkdir -p "$_pd/comments"
  printf '%s' "$1" > "$_pd/title"; printf '%s\n' "$1" > "$_pd/body"; printf '%s' "$_pb" > "$_pd/head"; printf main > "$_pd/base"
  echo OPEN > "$_pd/state"; echo false > "$_pd/draft"; echo dev > "$_pd/author"; eco_bg update-ref "refs/pull/$_pn/head" "$_pc" || return 1; echo "$_pn"; }
eco_hub_move() { _vn=$1; shift; _vd=$ECO_HD/prs/$_vn; _vb=$(cat "$_vd/head") && _vh=$(eco_bg rev-parse "refs/heads/$_vb") && _vc=$(eco_commit "$_vh" "$@") &&
  eco_bg update-ref "refs/heads/$_vb" "$_vc" "$_vh" && eco_bg update-ref "refs/pull/$_vn/head" "$_vc" || return 1; echo "$_vc"; }
eco_hub_show() { eco_bg show "${2:-refs/heads/main}:$1"; }
eco_link() { printf 'https://github.com/%s/blob/%s/%s\n' "$ECO_HUB" "${2:-$ECO_MAIN}" "$1"; }
eco_mode() { mkdir -p .vid/plan; _rs=.vid/RUN-STATE.md; [ -f "$_rs" ] || : > "$_rs"; grep -v '^mode:' "$_rs" > "$T/.eco-rs"
  case $1 in
    auto|manual) { echo 'mode: tickets'; cat "$T/.eco-rs"; } > "$_rs"
      printf 'setup-answered key=github-mode value="%s" words="the scene, %s" at=2026-11-20T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup
      mkdir -p .vid/tw; [ -f .vid/tw/settings ] || printf 'repo: owner/code\nspec-repo: owner/code-spec\nlabels-prefix:\nopen-tickets: 2\n' > .vid/tw/settings ;;
    develop) awk '/^```vid-plan[ \t]*$/ { b = 1; print; next } b && /^```[ \t]*$/ { if (!sh) print "shared: tests/"; b = 0 } b && /^needs / { next }
        b && /^shared:/ { sh = 1 } b && /^step / { gsub(/ SEAM-[0-9]+/, "") } { print }' "$T/.eco-rs" > "$_rs"; _cl=${2:-$T/hub-clone}; [ -d "$_cl" ] || git clone -q "$ECO_BARE" "$_cl" 2>/dev/null || return 1
      printf 'clone: %s\n' "$_cl" > .vid/ecosystem ;;
    *) return 1 ;;
  esac; rm -f "$T/.eco-rs"; }
eco_clone_sync() { _cl=${1:-$T/hub-clone}; git -C "$_cl" fetch -q origin && git -C "$_cl" checkout -q -B main origin/main; }
# the systems' files
eco_orders() { mkdir -p "$T/orders" && cd "$T/orders" && git init -q || return 1
  cat > PRD.md <<'EOF'
# Orders — PRD

```vid-prd-features
FEAT-01 | G1 | orders
```

```vid-prd
REQ-101 | functional | T1 | another system places an order through I-07 | fail-if: a placed order is not kept | serves: ordering | phase: pilot | feature: FEAT-01
REQ-102 | functional | T1 | another system reads an order's state through I-07 | fail-if: a read state differs from the kept one | serves: ordering | phase: pilot | feature: FEAT-01
```
EOF
  ECO_CONTRACT=$T/eco-contract.md; cat > "$ECO_CONTRACT" <<'EOF'
```vid-contract
interface: I-07 v1
operation place-order — places an order and returns its number
  in: the buyer and the items; out: the order's number
message order-placed — sent when an order is kept
  fields: the order's number and the time it was kept
example EX-1 | place-order
  in: buyer B-1, one item SKU-9; out: order number N-1
example EX-2 | order-placed
  after EX-1: number N-1 and the time it was kept
```
EOF
  { printf '# Orders — ARCHITECTURE\n\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: orders\nprovides: I-07 v1 — REQ-101 REQ-102\n```\n\n'; cat "$ECO_CONTRACT"; } > ARCHITECTURE.md
  eco_g add -A && eco_g commit -qm 'Orders: the spec' || return 1; ECO_ORDERS=$(git rev-parse HEAD); }
eco_shop() { mkdir -p "$T/shop" && cd "$T/shop" && git init -q || return 1
  cat > PRD.md <<'EOF'
# Shop — PRD

```vid-prd-features
FEAT-01 | G1 | ordering
FEAT-02 | G1 | receipts
```

```vid-prd
REQ-001 | functional | T1 | a buyer places an order from the cart | fail-if: a placed order is missing from the order service | serves: buying | phase: pilot | feature: FEAT-01
REQ-002 | functional | T1 | a buyer sees the order's state | fail-if: a shown state differs from the order service's | serves: buying | phase: pilot | feature: FEAT-01
REQ-003 | functional | T1 | a buyer gets a receipt from the billing store | fail-if: a paid order has no receipt | serves: trust | phase: pilot | feature: FEAT-02
```
EOF
  cat > INVENTORY.md <<'EOF'
# Shop — TEST INVENTORY

```vid-inventory
grammar: 0.9.3
ROW-001 | behavior | REQ-001 | buyer | n/a | A placed order reaches the order service. Fails if a placed order is missing there. | REQ-001 | owed: spec-only — first stage
ROW-002 | behavior | REQ-002 | buyer | n/a | The order's state shown is the order service's. Fails if a shown state differs from it. | REQ-002 | owed: spec-only — first stage
ROW-003 | behavior | REQ-003 | buyer | n/a | A paid order gets a receipt from the billing store. Fails if a paid order has none. | REQ-003 | owed: spec-only — first stage
seam | SEAM-001 | the order service | places and reads orders through I-07 v1 | chosen: D-001 | credentials: not-yet | probe: owed | evidence: owed | quirks: none yet | peer: orders
seam | SEAM-002 | the outside billing store | issues receipts through outside/billing | chosen: D-002 | credentials: not-yet | probe: unreachable-risk(credentials not-yet) | evidence: owed | quirks: none yet | peer: outside
```
EOF
  { printf '# Shop — ARCHITECTURE\n\n| Module | Responsibility | Owned tables/data | Public surface | Dependents |\n|---|---|---|---|---|\n'
    printf '| web | the pages | none | the pages | none |\n| orders | the order service'"'"'s client | none | placing and reading orders | web |\n| billing | the billing store'"'"'s client | none | receipts | web |\n\n'
    printf '```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\nconsumes: outside/billing via SEAM-002 — %s\n```\n' \
      "$(eco_link interfaces/I-07/interface.md "$ECO_C1")" "$(eco_link outside/billing.md "$ECO_C1")"; printf '\n'; cat "$ECO_CONTRACT"; } > ARCHITECTURE.md
  { printf '# Shop — STAGES\n\n```vid-stages\nSTAGE-1 | ordering | features: FEAT-01\nSTAGE-2 | receipts | features: FEAT-02\n'
    printf 'outside: STAGE-1 needs I-07 v1 published — %s\noutside: STAGE-2 needs gate orders/G-1 met — %s\n```\n' \
      "$(eco_link interfaces/I-07/interface.md "$ECO_C1")" "$(eco_link systems/orders/system.md "$ECO_C1")"; } > STAGES.md
  printf '.vid/\n' > .gitignore
  eco_g add -A && eco_g commit -qm 'Shop: the spec' || return 1
  mkdir -p .vid; cat > .vid/RUN-STATE.md <<'EOF'
run: active
session: S1
plan: required
stage: 1

## The plan

```vid-plan
step S01 | name: place an order and see its state | modules: web orders | builds-on: - | rows: ROW-001 ROW-002 SEAM-001 | lane: devagent
step S02 | name: the receipt | modules: web billing | builds-on: S01 | rows: ROW-003 SEAM-002 | lane: devagent
needs ROW-001 ROW-002 SEAM-001 | -
needs ROW-003 SEAM-002 | -
```
EOF
}
# eco_index <dir>: systems/<name>/index.md for the system there, as ecosystem.sh index writes it: its first line, the block, the outside: lines
eco_index() { _xc=$(git -C "$1" rev-parse HEAD); _xs=$(sed -n 's/^system:[[:space:]]*//p' "$1/ARCHITECTURE.md" | head -n 1)
  printf '<!-- vid: generated from %s at %s; do not edit -->\n' "$_xs" "$_xc"; sed -n '/^```vid-ecosystem[[:space:]]*$/,/^```[[:space:]]*$/p' "$1/ARCHITECTURE.md"
  [ ! -f "$1/STAGES.md" ] || sed -n '/^```vid-stages[[:space:]]*$/,/^```[[:space:]]*$/p' "$1/STAGES.md" | grep '^[[:space:]]*outside:' || :; }
eco_world() {
  ECO_W0=$(pwd); gh_fake; ECO_HD=$FAKEGH/repos/acme-eco%hub; ECO_BARE=$ECO_HD/remote.git; mkdir -p "$ECO_HD"
  git init -q --bare "$ECO_BARE" && git --git-dir="$ECO_BARE" symbolic-ref HEAD refs/heads/main || return 1
  printf '%s\n' "$ECO_BARE" > "$ECO_HD/remote"; echo true > "$ECO_HD/private"
  printf '#!/bin/sh\nprintf "%%s push %%s\\n" %s "$1" >> %s\n' "'$ECO_HUB'" "'$FAKEGH/writes'" > "$ECO_BARE/hooks/update"; chmod +x "$ECO_BARE/hooks/update"
  eco_orders || return 1; mkdir -p "$T/eco"; _f=$T/eco
  printf '# The acme ecosystem\n\nThe hub'"'"'s rules, in words: each interface is written by its provider, each system'"'"'s folder by its own\nproduct manager; a change lands by a pull request the ecosystem owner accepts.\n\nperson | ecosystem owner | uses: orders shop\nperson | product manager | uses: shop\n' > "$_f/ECOSYSTEM.md"
  { printf 'provider: orders\nv1 | published 2026-10-01\ndefined-at: %s REQ-101 REQ-102\ncontract: https://github.com/acme-eco/orders/blob/%s/contract/I-07.md\n' "$ECO_ORDERS" "$ECO_ORDERS"
    sed -n '/^REQ-10[12] /p' "$T/orders/PRD.md"; printf '\n'; cat "$ECO_CONTRACT"; } > "$_f/interface.md"
  printf '# Orders\n\nThe order service: places and reads orders for the other systems.\n\ngate | G-1 | due 2026-12-15 | open\n' > "$_f/system.md"
  printf '# The billing store\n\nsteward: core\nnotice | 2026-11-20 | the receipt call moves to a new address | 2027-01-15 | https://billing.example.invalid/notices/12\n' > "$_f/billing.md"
  printf '# E-001: an interface changes by a new version\n\nA breaking change to an interface is a new major version; the old one is served until every consumer has moved.\n' > "$_f/E-001.md"
  ECO_C1=$(eco_commit '' 'The hub: its first files' ECOSYSTEM.md "$_f/ECOSYSTEM.md" interfaces/I-07/interface.md "$_f/interface.md" \
    systems/orders/system.md "$_f/system.md" outside/billing.md "$_f/billing.md" decisions/E-001.md "$_f/E-001.md") && eco_bg update-ref refs/heads/main "$ECO_C1" || return 1
  eco_shop || return 1; eco_index "$T/orders" > "$_f/orders-index.md"; eco_index "$T/shop" > "$_f/shop-index.md"
  eco_hub_merge 'Orders and Shop join' systems/orders/index.md "$_f/orders-index.md" systems/shop/index.md "$_f/shop-index.md" > /dev/null || return 1
  cd "$T/shop"; }
