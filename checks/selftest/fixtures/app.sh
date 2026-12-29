# Purpose: selftest fixture — what the cases of ViD's app share (docs/specs/LOCAL-APP-SPEC.md, section 9). Sourced with NAME set; then `app_case <<'P'` runs that Python with fixtures/app.py read in before it,
# on stand-in programs alone, on ports of the system's choice, in a folder of its own. Env: CHECKS.
[ -f "$CHECKS/../app/vid-app.py" ] || { echo "$NAME: no app/ beside checks/ (a project layout)"; exit 77; }
command -v python3 > /dev/null 2>&1 && python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' || { echo "$NAME: needs python3"; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; export T CHECKS NAME PYTHONDONTWRITEBYTECODE=1; unset CLAUDECODE CODEX_THREAD_ID 2> /dev/null || true
app_case() { { cat "$CHECKS/selftest/fixtures/app.py"; cat; } > "$T/case.py"; python3 "$T/case.py"; }
# app_page <<'P': the same in a real browser without a window (app-chrome.py), with a plan's page of ViD's own making in $T/plan; 77 where there is no Chrome
app_page() {
  command -v google-chrome google-chrome-stable chromium chromium-browser > /dev/null 2>&1 || [ -x '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' ] || { echo "$NAME: no Chrome on this computer, so the page itself is not looked at"; exit 77; }
  if [ -n "${VID_APP_PLAN:-}" ]; then cp -R "$VID_APP_PLAN" "$T/plan"; else (fail() { echo "$NAME: $*" >&2; exit 1; }; . "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"; ov page; cp -R "$T/toy/.vid/pages/overview" "$T/plan"); fi
  { cat "$CHECKS/selftest/fixtures/app.py" "$CHECKS/selftest/fixtures/app-chrome.py"; cat; } > "$T/case.py"; python3 "$T/case.py"
}
