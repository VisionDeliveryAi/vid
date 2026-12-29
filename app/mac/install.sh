#!/bin/sh
# Purpose: puts ViD's window, ViD.app, into Applications on a Mac, and opens it (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, I3). Read it first if you like: it asks for no password, changes no setting,
# and writes nothing but ViD.app. README.md has the line that runs it. ViD's own command hands it the zip of the installed plugin instead, and opens the app itself.
# All of it is one function, called on the last line: a script that arrives cut short does nothing. The version and the checksum are written by build.sh.
_vid_install() {
  set -eu
  VERSION=0.26.12.21.0; SUM=da9e77d1163548737e92593f8b2b3a4d668810f8e5e7dee798c64146bac9a5ae
  FROM=https://raw.githubusercontent.com/VisionDeliveryAi/vid/v$VERSION/app/mac/ViD.zip
  WHERE=/Applications
  IN='your Applications'
  no() { echo "ViD: $*" >&2; exit 1; }
  [ "$(uname -s)" = Darwin ] || no 'this app is for a Mac. Nothing was changed.'
  [ "$(sw_vers -productVersion | cut -d . -f 1)" -ge 13 ] || no 'it needs macOS 13 or newer. Nothing was changed.'
  [ -w "$WHERE" ] || { WHERE=$HOME/Applications; IN="Applications in your home folder"; mkdir -p "$WHERE"; }
  APP=$WHERE/ViD.app
  if [ -e "$APP" ]; then
    grep -q '<string>ai.visiondelivery.vid</string>' "$APP/Contents/Info.plist" 2> /dev/null || no "$APP is another app. Nothing was changed."
    ! ps -axo comm= | grep -qxF "$APP/Contents/MacOS/ViD" || no 'it is open. Quit ViD first, then run the line again. Nothing was changed.'
  fi
  NEW=$(mktemp -d "$WHERE/.ViD.XXXXXX"); OLD=$NEW/old.app
  # whatever ends this script: the ViD that was there is there again, and nothing half-placed stays
  trap '[ -e "$APP" ] || [ ! -e "$OLD" ] || mv "$OLD" "$APP"; rm -rf "$NEW"' EXIT; trap 'exit 1' HUP INT TERM
  if [ $# = 0 ]; then curl -fsS -o "$NEW/ViD.zip" "$FROM" || no 'it could not be fetched. Nothing was changed.'; else cp "$1" "$NEW/ViD.zip"; fi
  echo "$SUM  $NEW/ViD.zip" | shasum -a 256 -c - > /dev/null 2>&1 || no 'what arrived is not whole, or not this version. Nothing was changed.'
  ditto -x -k "$NEW/ViD.zip" "$NEW" && codesign --verify --strict "$NEW/ViD.app" || no 'it could not be unpacked. Nothing was changed.'
  [ ! -e "$APP" ] || mv "$APP" "$OLD"
  mv "$NEW/ViD.app" "$APP"
  [ ! -e "$APP/ViD.app" ] || { rm -rf "$APP/ViD.app"; no 'another run of this line put it there at the same moment. Nothing was changed by this one.'; }   # mv puts it inside one that came meanwhile
  if [ $# = 0 ]; then echo "ViD is in $IN. Opening it."; open "$APP"; else echo "$APP"; fi
}
{ _vid_install "$@"; }
