# Purpose: fixture — the stand-ins for ViD's look for a new version of itself (checks/update.sh): a plugin folder at each version with this checks/, a `claude`
# that knows `plugin list`, `plugin marketplace list|update` and `plugin update`, a git whose `ls-remote` gives the tags of $T/tags, and a clock. Loaded after T, a
# folder of the case's own given by its real path, and CHECKS are set. No network, no real configuration: XDG_CONFIG_HOME, CLAUDE_CONFIG_DIR and HOME are the case's, and the real desktop app's own `claude` (CLAUDE_CODE_EXECPATH) is out of reach.
VID_UPDATE_TEST=1 XDG_CONFIG_HOME=$T/config CLAUDE_CONFIG_DIR=$T/claude CODEX_HOME=$T/codex HOME=$T/home; export VID_UPDATE_TEST XDG_CONFIG_HOME CLAUDE_CONFIG_DIR CODEX_HOME HOME
unset CODEX_THREAD_ID CLAUDE_CODE_EXECPATH 2>/dev/null || :; CLAUDECODE=1; export CLAUDECODE
UC=$T/claude/plugins/cache/vid/vid; UM=$T/claude/plugins/marketplaces/vid; UU=$T/config/vid/update; UB=$T/ubin; mkdir -p "$UC" "$UB" "$HOME" "$T/codex"
UGIT=$(command -v git); UDATE=$(command -v date)
# up_plugin <folder> <version> [<contract number>]: a plugin's folder: its version, this checks/' scripts, and DevAgent's where they are here
up_plugin() { mkdir -p "$1/.claude-plugin" "$1/checks"; printf '{\n  "name": "vid",\n  "version": "%s",\n  "repository": "https://github.com/example/vid"\n}\n' "$2" > "$1/.claude-plugin/plugin.json"
  cp "$CHECKS"/*.sh "$CHECKS/records-version" "$1/checks/"; [ -z "${3:-}" ] || { sed "s/^CONTRACT=.*/CONTRACT=$3/" "$1/checks/lib.sh" > "$T/lib.x"; cat "$T/lib.x" > "$1/checks/lib.sh"; }; }
# up_v <version>: 0.26.12.<version>, so 17.0 reads as in the texts
up_v() { echo "0.26.12.$1"; }
# up_offer <version> [<contract number>]: what the marketplace offers after its next update; up_tags <version>…: the tags published
up_offer() { rm -rf "$T/offer"; up_plugin "$T/offer" "$(up_v "$1")" "${2:-}"; }
up_tags() { for v in "$@"; do printf '%040d\trefs/tags/v%s\n%040d\trefs/tags/v%s^{}\n' 1 "$(up_v "$v")" 2 "$(up_v "$v")"; done > "$T/tags"; }
# up_in <scope> <version> [<project>]: an install, added at the end of the list: $T/installs, `<scope> TAB <version> TAB <project>` a line
up_in() { [ -d "$UC/$(up_v "$2")" ] || up_plugin "$UC/$(up_v "$2")" "$(up_v "$2")"; printf '%s\t%s\t%s\n' "$1" "$(up_v "$2")" "${3:--}" >> "$T/installs"; }
# up_new: nothing installed, asked, answered or looked at; the marketplace not held
up_new() { rm -rf "$T/installs" "$UC" "$UU" "$UM" "$T/offer" "$T/ref" "$T/stay" "$T/fail" "$T/net" "$T/calls" "$T/badlist"; mkdir -p "$UC"; : > "$T/calls"; : > "$T/installs"; }
# up_at <UTC time, YYYY-MM-DDTHH:MM>: the clock
up_at() { echo "$1" > "$T/now"; }
cat > "$UB/date" <<S
#!/bin/sh
# the clock: a date asked with a form of its own and no other time is the case's
case "\$*" in '+%Y-%m-%d %H') n=\$(cat "$T/now"); e=\$(TZ=UTC0 "$UDATE" -j -f '%Y-%m-%dT%H:%M' "\$n" +%s 2>/dev/null || TZ=UTC0 "$UDATE" -d "\$n" +%s); "$UDATE" -r "\$e" "\$@" 2>/dev/null || "$UDATE" -d "@\$e" "\$@" ;; *) exec "$UDATE" "\$@" ;; esac
S
cat > "$UB/git" <<S
#!/bin/sh
for a in "\$@"; do [ "\$a" != ls-remote ] || { echo "ls-remote \$*" >> "$T/calls"; [ ! -f "$T/net" ] || { cat "$T/net" >&2; exit 128; }; cat "$T/tags"; exit 0; }; done
exec "$UGIT" "\$@"
S
# claude: \$T/ref holds the marketplace's fixed place; \$T/stay a scope whose update says it worked and does nothing; \$T/fail a scope whose update fails; \$T/badlist: no list
cat > "$UB/claude" <<S
#!/bin/sh
echo "claude \$* in \$PWD" >> "$T/calls"
case "\$1 \$2 \${3:-}" in
  'plugin list --json') [ ! -f "$T/badlist" ] || { echo 'no list' >&2; exit 1; }
    awk -F'\t' -v c="$UC" 'BEGIN { print "[" } { if (NR > 1) print "  },"; printf "  {\n    \"id\": \"vid@vid\",\n    \"version\": \"%s\",\n    \"scope\": \"%s\",\n    \"enabled\": true,\n    \"installPath\": \"%s/%s\"%s\n", \$2, \$1, c, \$2, (\$3 == "-" ? "" : ",\n    \"projectPath\": \"" \$3 "\",\n    \"errors\": []") } END { print (NR ? "  },\n" : "") "  { \"id\": \"other@else\", \"version\": \"9.9.9.9.9\", \"scope\": \"user\", \"errors\": [\"x\"] }\n]" }' "$T/installs" ;;
  'plugin marketplace list') printf '[\n  {\n    "name": "vid",\n    "source": "github",\n    "repo": "example/vid",\n%s    "installLocation": "%s"\n  }\n]\n' "\$([ ! -f "$T/ref" ] || printf '    "ref": "%s",\n ' "\$(cat "$T/ref")")" "$UM" ;;
  'plugin marketplace update') rm -rf "$UM"; mkdir -p "$UM"; cp -R "$T/offer/." "$UM/" ;;
  'plugin update vid@vid') s=\$5; [ ! -f "$T/fail" ] || [ "\$(cat "$T/fail")" != "\$s" ] || { echo 'no space left' >&2; exit 1; }
    [ ! -f "$T/stay" ] || [ "\$(cat "$T/stay")" != "\$s" ] || { echo done; exit 0; }
    v=\$(sed -n 's/.*"version": "\([^"]*\)".*/\1/p' "$UM/.claude-plugin/plugin.json"); [ -d "$UC/\$v" ] || cp -R "$UM" "$UC/\$v"
    awk -F'\t' -v OFS='\t' -v s="\$s" -v v="\$v" -v p="\$PWD" '\$1 == s && (s == "user" || \$3 == p) { \$2 = v } { print }' "$T/installs" > "$T/i.x" && cat "$T/i.x" > "$T/installs" ;;
  *) echo "unknown: \$*" >&2; exit 1 ;;
esac
S
chmod +x "$UB"/*; PATH=$UB:$PATH; export PATH
# up_bare: BARE, a PATH of the stand-ins and the system's own programs with no `claude` on it; the stand-in of `claude` is then at $T/claude.away
up_bare() { mkdir -p "$T/sys"; for f in /bin/* /usr/bin/*; do case ${f##*/} in claude) ;; *) [ -e "$T/sys/${f##*/}" ] || ln -s "$f" "$T/sys/${f##*/}" ;; esac; done; mv "$UB/claude" "$T/claude.away"; BARE=$UB:$T/sys; }
# up <version of the plugin that runs> <what> [<words>]: update.sh of that plugin's folder, in the current folder; OUT, what it printed; RC
up() { _f=$UC/$(up_v "$1"); shift; RC=0; OUT=$(sh "$_f/checks/update.sh" "$@" 2> "$T/err") || RC=$?; }
