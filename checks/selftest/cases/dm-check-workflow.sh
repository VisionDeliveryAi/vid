#!/bin/sh
# Purpose: selftest case — dm.sh check says before the start that a GitHub sign-in may not push workflow files (AD-10), found before only at a
# refused push: a sign-in whose scopes leave `workflow` out, git going by https, gives one `note:` line with the command that puts it right, at a
# job note's check and at a named start's, and stops nothing: `ready` still. Nothing for one that has the scope, one that shows no scopes, git by
# ssh, or another account or host that lacks it. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-check-workflow: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; mv "$T/bin/gh" "$T/bin/gh-real"
cat > "$T/bin/gh" <<G
#!/bin/sh
case "\$1 \${2:-}" in 'auth status') cat "$T/auth"; exit 0 ;; esac
exec "$T/bin/gh-real" "\$@"
G
chmod +x "$T/bin/docker" "$T/bin/gh"
W=$T/w; mkdir -p "$W"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
auth() { printf 'github.com\n  ✓ Logged in to github.com account %s (keyring)\n  - Active account: %s\n  - Git operations protocol: %s\n  - Token: made-up\n' "$1" "$2" "$3"; [ -z "$4" ] || printf "  - Token scopes: %s\n" "$4"; }
ck() { RC=0; (cd "$W" && sh "$DM" check "$@") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx ready "$T/out" || fail "check is not ready ($RC)"; }
says() { ck "$T/note"; [ "$(grep -c '^note: .*workflow files.*gh auth refresh -h github.com -s workflow' "$T/out")" = 1 ] || fail "$1: check does not say it"; }
quiet() { ck "$T/note"; ! grep -q workflow "$T/out" || fail "$1: check says it"; }
auth a true https "'gist', 'read:org', 'repo'" > "$T/auth"; says 'no workflow scope'
auth a true https "'gist', 'repo', 'workflow'" > "$T/auth"; quiet 'the scope is there'
auth a true ssh "'repo'" > "$T/auth"; quiet 'git goes by ssh'
auth a true https '' > "$T/auth"; quiet 'a sign-in that shows no scopes'
{ auth a true https "'repo', 'workflow'"; auth b false https "'repo'"; printf 'ghe.example.invalid\n  ✓ Logged in to ghe.example.invalid account c\n  - Active account: true\n  - Git operations protocol: https\n  - Token scopes: '"'repo'"'\n'; } > "$T/auth"; quiet 'another account and another host'
printf 'github.com\n  ✓ Logged in to github.com as a (oauth_token)\n  ✓ Git operations for github.com configured to use https protocol.\n  ✓ Token: made-up\n  ✓ Token scopes: repo\n' > "$T/auth"; says 'an older gh'
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"; gh issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry > /dev/null
W=$T/n; mkdir -p "$W"; echo "agents: conversation" > "$W/dm-note.txt"; ck owner/code toy-a; grep -q '^note: .*workflow files' "$T/out" || fail 'a named check does not say it'
exit 0
