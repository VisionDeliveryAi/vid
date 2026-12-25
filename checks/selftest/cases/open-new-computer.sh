#!/bin/sh
# Purpose: selftest case — the spec opened on a computer that never ran ViD (THREE-LAYERS-3, R8), by home-open and by change-open. git with no name and address for commits is
# refused with the two lines to type, and git that cannot sign in to GitHub with `gh auth setup-git`; each before anything is made: the folder stays empty and
# GitHub as it was. git is told to ask nobody for a password. With the name set, both open, and a first draft is made in the spec folder. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL EMAIL GIT_TERMINAL_PROMPT GIT_ASKPASS SSH_ASKPASS 2>/dev/null || true
unset GIT_CONFIG_GLOBAL   # the self-test's: with it git reads no .gitconfig of the HOME made here, and guesses a name
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "open-new-computer: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_project auto; H=$(dirname "$HOMR"); all() { { hm_ls; hm_ls "$STR"; } | cksum; }; A=$(all)
mkdir "$T/new"; HOME=$T/new; FAKE_GH_LOGIN=ben; export HOME FAKE_GH_LOGIN; printf '[user]\n\tuseConfigOnly = true\n' > "$HOME/.gitconfig"
op_() { rm -rf "$T/e"; mkdir "$T/e"; cd "$T/e"; case $1 in home-open) G home-open "$HOM" --words 'plan it' ${2:+--take-over "$2"} ;; *) G change-open "$HOM" ;; esac; }
no_() { [ "$RC" = 1 ] && grep -qF -- "$2" "$T/out" && [ -z "$(ls -A "$T/e")" ] && [ "$(all)" = "$A" ] || fail "$1 (exit $RC)"; }
for c in home-open change-open; do op_ $c 'yes'; no_ "$c with no name" 'git config --global user.name'; no_ "$c with no address" 'git config --global user.email'; done
printf '[user]\n\tuseConfigOnly = true\n\tname = Ben\n\temail = ben@example.invalid\n' > "$HOME/.gitconfig"
# a home git cannot sign in to: a transport that asks git for the sign-in, as https does
mkdir "$T/bin2"; cat > "$T/bin2/git-remote-ask" <<X
#!/bin/sh
echo "\${GIT_TERMINAL_PROMPT:-unset}" >> "$T/prompt"; printf 'protocol=https\nhost=home.invalid\n\n' | git credential fill > /dev/null || exit 128
X
chmod +x "$T/bin2/git-remote-ask"; PATH=$T/bin2:$PATH; export PATH; cp "$H/remote" "$T/remote"
echo 'ask::home' > "$H/remote"; for c in home-open change-open; do op_ $c 'yes'; cp "$T/remote" "$H/remote"; no_ "$c with no sign-in" 'gh auth setup-git'; echo 'ask::home' > "$H/remote"; done
[ "$(sort -u "$T/prompt")" = 0 ] || fail "git may wait for a password: $(sort -u "$T/prompt")"; cp "$T/remote" "$H/remote"
# both open once that is put right, and a draft is made
op_ change-open; [ "$RC" = 0 ] || fail 'the spec folder does not open'; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft '/vid fix: seen: the old words ; right: at once ; stays: the rest'; [ "$DN" = 1 ] || fail 'no first draft'
git --git-dir="$HOMR" show vid/in-charge:in-charge | grep -v '^state-repo:' > "$T/f"; rm -rf "$T/o"; git init -q "$T/o"; cp "$T/f" "$T/o/in-charge"; ( cd "$T/o"; git add in-charge; git commit -qm x; git push -qf "$HOMR" HEAD:vid/in-charge )
op_ home-open 'yes'; [ "$RC" = 0 ] && [ -f PRD.md ] || fail "the home does not open (exit $RC)"
echo 'open-new-computer: ok'
