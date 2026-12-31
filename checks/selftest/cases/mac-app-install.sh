#!/bin/sh
# Purpose: selftest case — the script that puts ViD's window into Applications (LOCAL-APP-INSTALLER-SPEC I3; section 6), against a made-up release on this computer: the right place, the person's own Applications where the other may not
# be written, one that is there replaced, one that is open left alone, another app of that name left alone; a wrong checksum, a zip cut short, one that is not there and an unpacking that fails leave everything as it was; a script cut at
# any place does nothing; it fetches its own version and nothing else. The last also where there is no Mac; the rest needs macOS, and skips elsewhere. The stand-in for /Applications and the address are put into a copy of the script:
# the one that ships has no way to be led elsewhere. Env: CHECKS.
# selftest-reads: the files app/mac/install.sh, app/mac/ViD.zip — the script, run
set -eu
A=$CHECKS/../app/mac; [ -d "$CHECKS/../app" ] || { echo 'mac-app-install: no app/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "mac-app-install: $*" >&2; exit 1; }
S=$A/install.sh; [ -f "$S" ] || fail 'there is no app/mac/install.sh'
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/bin" "$T/apps" "$T/home" "$T/www" "$T/tmp"; BIN=$T/bin
grep -qE '^  FROM=https://raw\.githubusercontent\.com/VisionDeliveryAi/vid/v\$VERSION/app/mac/ViD\.zip$' "$S" && grep -qx '  WHERE=/Applications' "$S" || fail 'it does not fetch its own version from ViD’s own repository into /Applications'
! grep -qE '\$\{?[A-Z_]*(TEST|VID_)' "$S" || fail 'something outside can lead the script elsewhere'
sed "s|^  FROM=.*|  FROM=file://$T/www/ViD.zip|; s|^  WHERE=.*|  WHERE=$T/apps|" "$S" > "$T/s"
# every tool it could run leaves a mark here: a script cut short runs none
for c in curl open mv rm ditto codesign mktemp mkdir cp shasum; do printf '#!/bin/sh\necho "%s" >> "%s/ran"\nexit 1\n' $c "$T" > "$BIN/$c"; chmod +x "$BIN/$c"; done
RM=/bin/rm; n=$(wc -c < "$T/s"); i=1; [ "$(tail -n 1 "$T/s")" = '{ _vid_install "$@"; }' ] || fail 'its last line is not the call'
# (only the end of the last line may be missing: its bracket is the last sign)
while [ $i -lt $n ]; do case $((n - i)) in 1) ;; *) head -c $i "$T/s" | HOME=$T/home PATH=$BIN:/usr/bin:/bin sh > /dev/null 2>&1 || :; [ ! -f "$T/ran" ] || fail "cut after $i of $n signs it ran: $(cat "$T/ran")" ;; esac; if [ $i -lt $((n - 260)) ]; then i=$((i + 199)); else i=$((i + 1)); fi; done
[ -z "$(ls -A "$T/apps" "$T/home" | grep -v : || :)" ] || fail 'a script cut short left something'
$RM -f "$BIN"/*
[ "$(uname -s)" = Darwin ] || { ! sh "$S" > "$T/o" 2>&1 && grep -q 'for a Mac' "$T/o" || fail 'elsewhere than on a Mac it does not refuse'; echo 'mac-app-install: the rest puts an app into Applications: needs a Mac'; exit 77; }

printf '#!/bin/sh\nprintf "%%s\\n" "$1" >> "%s/opened"\n' "$T" > "$BIN/open"; chmod +x "$BIN/open"; cp "$A/ViD.zip" "$T/www/ViD.zip"
put() { : > "$T/opened"; rc=0; cat "${1:-$T/s}" | HOME=$T/home TMPDIR=$T/tmp PATH=$BIN:/usr/bin:/bin:/usr/sbin:/sbin sh > "$T/o" 2>&1 || rc=$?; }
# tree <folder>: all that is in it, hidden or not
tree() { (cd "$1" && find . -type f -exec shasum {} + | sort; find . | sort); }
V=$(unzip -p "$A/ViD.zip" ViD.app/Contents/Info.plist | sed -n 's|.*<key>ViDVersion</key><string>\([^<]*\).*|\1|p')
put; [ $rc = 0 ] && [ "$(cat "$T/o")" = 'ViD is in your Applications. Opening it.' ] && [ "$(cat "$T/opened")" = "$T/apps/ViD.app" ] || fail "it did not put it there: $(cat "$T/o")"
[ "$(ls -A "$T/apps")" = ViD.app ] && [ "$("$T/apps/ViD.app/Contents/MacOS/ViD" --version)" = "$V" ] || fail 'not the window of that release, or more than the app'
[ -z "$(xattr -r "$T/apps/ViD.app" | grep quarantine || :)" ] || fail 'the mark of a download is on it'
# one that is there is replaced whole
echo old > "$T/apps/ViD.app/Contents/old"; put; [ $rc = 0 ] && [ ! -e "$T/apps/ViD.app/Contents/old" ] && [ "$(ls -A "$T/apps")" = ViD.app ] || fail 'one that was there is not replaced'
# what goes wrong leaves all as it was, with and without one there
echo mine > "$T/apps/ViD.app/Contents/mine"; W=$(tree "$T/apps")
as_was() { [ $rc != 0 ] && [ "$(tree "$T/apps")" = "$W" ] && [ ! -s "$T/opened" ] && grep -q 'Nothing was changed' "$T/o" || fail "$1: $(cat "$T/o")"; }
bad() { echo x >> "$T/www/ViD.zip"; put; as_was "$1: a wrong checksum"; head -c 90000 "$A/ViD.zip" > "$T/www/ViD.zip"; put; as_was "$1: a zip cut short"; rm "$T/www/ViD.zip"; put; as_was "$1: nothing there"; cp "$A/ViD.zip" "$T/www/ViD.zip"
  printf '#!/bin/sh\n/usr/bin/ditto "$@"; exit 1\n' > "$BIN/ditto"; chmod +x "$BIN/ditto"; put; as_was "$1: an unpacking that fails"; rm "$BIN/ditto"; }
bad 'one is there'
# the checksum comes before the unpacking
printf '#!/bin/sh\necho unpacked >> "%s/un"\nexit 1\n' "$T" > "$BIN/ditto"; chmod +x "$BIN/ditto"; echo x >> "$T/www/ViD.zip"; put; [ ! -f "$T/un" ] || fail 'it unpacks what has the wrong checksum'; rm "$BIN/ditto"; cp "$A/ViD.zip" "$T/www/ViD.zip"
# stopped between the two moves, the old one is back
printf '#!/bin/sh\ncase "$2" in */old.app) /bin/mv "$@"; kill -TERM $PPID; sleep 1 ;; *) /bin/mv "$@" ;; esac\n' > "$BIN/mv"; chmod +x "$BIN/mv"; put; rm "$BIN/mv"; [ $rc != 0 ] && [ "$(tree "$T/apps")" = "$W" ] || fail "stopped in the middle: $(ls -A "$T/apps")"
# one that is open: its own process, by its path
cat > "$BIN/ps" <<X
#!/bin/sh
echo "$T/apps/ViD.app/Contents/MacOS/ViD"
X
chmod +x "$BIN/ps"; put; as_was 'one that is open'; grep -q 'Quit ViD first' "$T/o" || fail 'it does not say to quit it'; rm "$BIN/ps"
# another run of the line that comes first: this one leaves that one as it is
printf '#!/bin/sh\ncase "$2" in "%s/apps/ViD.app") /bin/cp -R "%s/apps.is" "$2" ;; esac\n/bin/mv "$@"\n' "$T" "$T" > "$BIN/mv"; chmod +x "$BIN/mv"; cp -R "$T/apps/ViD.app" "$T/apps.is"; put; rm "$BIN/mv"; as_was 'two at once'
sed 's/ai\.visiondelivery\.vid/com.example.video/' "$T/apps/ViD.app/Contents/Info.plist" > "$T/i"; cp "$T/i" "$T/apps/ViD.app/Contents/Info.plist"; W=$(tree "$T/apps"); put; as_was 'another app of that name'
rm -rf "$T/apps/ViD.app"; W=$(tree "$T/apps"); bad 'none is there'
# where /Applications may not be written; and ViD's own command, which hands it a zip and opens the app itself
chmod 555 "$T/apps"; put; chmod 755 "$T/apps"; [ $rc = 0 ] && [ "$(cat "$T/opened")" = "$T/home/Applications/ViD.app" ] && grep -q 'in your home folder' "$T/o" && [ -d "$T/home/Applications/ViD.app" ] || fail "not in the person's own: $(cat "$T/o")"
: > "$T/opened"; O=$(HOME=$T/home PATH=$BIN:/usr/bin:/bin:/usr/sbin:/sbin sh "$T/s" "$A/ViD.zip"); [ "$O" = "$T/apps/ViD.app" ] && [ -d "$O" ] && [ ! -s "$T/opened" ] || fail "the plugin's own zip: $O"
echo 'mac-app-install: ok'
