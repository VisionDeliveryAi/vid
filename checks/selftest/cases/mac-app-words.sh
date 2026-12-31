#!/bin/sh
# Purpose: selftest case — no text and no script of ViD's names a way round a protection of macOS (LOCAL-APP-INSTALLER-SPEC I4, I5; section 6): not in the README, the app, its window, its script, a skill or a tutorial. Terminal's warning may
# be named; that one can go on past it, may not; and the one sentence that says where a person allows the microphone after a "no" (APP-VOICE-SPEC V3). Planted lines prove the list. Nor does the window hold a second copy of the app's pages, and its page loads nothing. Env: CHECKS.
# selftest-reads: the files README.md, app/, skills/, docs/tutorials/ — the words themselves
set -eu
R=$CHECKS/..; [ -d "$R/app" ] || { echo 'mac-app-words: no app/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "mac-app-words: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
WAY='spctl|xattr|com\.apple\.quarantine|gatekeeper|(master|global)-disable|csrutil|open anyway|paste anyway|allow anyway|anyway (open|paste|allow)|privacy (&|and) security|trotzdem|(ignore|dismiss|skip|get (past|round|around)|click (past|through)|press past) (the|this|that|its|any|apple.?s|macos.?s|terminal.?s) (warning|message|dialog|alert)|control-click|right-click.{0,40}open'
ALLOW='in System Settings, Privacy & Security, Microphone.'   # where the microphone alone is allowed: taken out before the look, word for word
scan() { grep -rnIiE "$WAY" "$@" | sed "s/$ALLOW//g" | grep -iE "$WAY" || true; }
B=$(cd "$R" && scan README.md app skills docs/tutorials); [ -z "$B" ] || fail "a way round a protection: $B"
for l in 'xattr -d com.apple.quarantine ViD.app' 'Press “Open Anyway”.' 'choose Paste Anyway' 'Ignore the warning and go on' 'sudo spctl --global-disable' 'Control-click the app' 'You can allow it in System Settings, Privacy & Security.' "$ALLOW Then press Open Anyway."; do echo "$l" > "$T/p"; [ -n "$(scan "$T/p")" ] || fail "a planted \"$l\" passes"; done
echo 'Terminal may warn you when you paste it: “Possible malware, Paste blocked”.' > "$T/p"; [ -z "$(scan "$T/p")" ] || fail 'naming the warning fails'
grep -qi 'warn' "$R/README.md" && grep -q 'app/mac/install.sh)' "$R/README.md" || fail 'the README does not say that Terminal may warn, or does not link the script'
M=$R/app/mac; grep -q "default-src 'none'" "$M/setup.html" && ! grep -qE '(src|href)=|https?:|url\(|fetch|XMLHttp|import' "$M/setup.html" || fail 'the page of the window loads something'
! grep -qiE 'Fail-if|vid-init|ledger|requirement|stage|sitting' "$M/setup.html" "$M/setup.py" "$M/main.swift" || fail 'the window holds a text of ViD’s method'
echo 'mac-app-words: ok'
