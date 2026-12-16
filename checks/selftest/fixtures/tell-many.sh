# Purpose: a project folder with several hundred of ViD's messages, to look at in the desktop app before a release: the app draws a blank
# panel past 2,000 pieces (DEVAGENT-COMMS-DESIGN §3.8). Run by hand, from anywhere, and by no case but tell-list and
# tell-console:
#   sh checks/selftest/fixtures/tell-many.sh <a new folder> [<how many messages, default 600>] [console]
# The folder is a ticket-mode project in GitHub auto with no remote: its newest 40 messages open, every other one finished, ten minutes
# apart, its standing and its list written. Open it in the app (a conversation in it, then /vid-panel), and press All messages. That draws the
# owner's list; with `console` ViD's console is written too, which the panel then draws in the list's place, as in every run of GitHub
# auto: press its Messages tab, then All messages. So one folder for each. It calls no GitHub and no model.
set -eu
[ $# -ge 1 ] && [ ! -e "$1" ] || { echo 'usage: sh tell-many.sh <a new folder> [<count>] [console]' >&2; exit 2; }
C=$(cd "$(dirname "$0")/../.." && pwd -P); N=${2:-600}; case ${3:-} in ''|console) ;; *) echo 'tell-many.sh: the third word is console, or none' >&2; exit 2 ;; esac; mkdir -p "$1"; cd "$1"; git init -q .
mkdir -p .vid/tw .vid/plan .vid/tell .vid/decide/queue; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md; printf '# PRD\n' > PRD.md
printf 'setup-answered key=github-mode value="auto" words="a look at the panel" at=2026-12-01T09:00:00Z\n' > .vid/plan/setup
sh "$C/queue.sh" backlog add 'look at the messages in the panel' > /dev/null
# an event a line, k the newest the latest, ten minutes apart; each message's words a file, all written by one awk
awk -v N="$N" -v NOW="$(date +%s)" 'function t(s,   d, z, e, y, m, x) { s = NOW - s; d = int(s / 86400); z = d + 719468; e = z % 146097; y = int((e - int(e / 1460) + int(e / 36524) - int(e / 146096)) / 365); x = e - (365 * y + int(y / 4) - int(y / 100)); m = int((5 * x + 2) / 153)
      return sprintf("%04d-%02d-%02dT%02d:%02d:%02dZ", y + int(z / 146097) * 400 + (m >= 10), m < 10 ? m + 3 : m - 9, x - int((153 * m + 2) / 5) + 1, int(s % 86400 / 3600), int(s % 3600 / 60), s % 60) }
  BEGIN { for (k = 1; k <= N; k++) { a = (N - k) * 600 + 1800; kd = (k % 3 == 0) ? "go" : (k % 3 == 1) ? "do" : "note"; f = ".vid/tell/" k ".md"
    printf "vid: tell %d — %s\nMessage %d: the report of the newest deploy is missing from this issue. Post it here again, so the stage can go on.\nby: RM\n", k, kd, k > f; close(f)
    print "told " k " #" 100 + k " " kd " at=" t(a) " url=https://github.com/owner/code/issues/" 100 + k "#issuecomment-" 9000 + k > ".vid/tell/log"
    if (k > N - 40) continue
    print "taken " k " at=" t(a - 300) > ".vid/tell/log"; if (kd == "do") print "done " k " at=" t(a - 600) > ".vid/tell/log" } }'
sh "$C/face.sh" standing > /dev/null 2>&1 || :; sh "$C/next-page.sh" write > /dev/null; [ -z "${3:-}" ] || sh "$C/next-page.sh" console > /dev/null; grep -o '"k":' .vid/face/list.json | grep -c . | sed 's/$/ messages in .vid\/face\/list.json/'
