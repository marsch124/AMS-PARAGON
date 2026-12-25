#!/bin/bash
# The launch check (build 305).
#
# Builds 301 to 303 hung at start: the iPhone app looped on a toolbar layout until the watchdog
# killed it ("crash on launch"), and the Mac app looped in its menu bar label at full speed with
# no window. Both compiled cleanly and nothing noticed. This script starts the Debug app on an
# iPhone simulator and on the Mac with the test vault, waits, and asks two questions of each:
# is it still running, and is it quiet? A layout loop answers "100 %" for ever.
#
# A frozen start can be quiet too (a main thread waiting for ever), so it also looks whether
# the main thread is back waiting for the next event (audit 50). That only **warns**: it reads
# macOS's `sample` text, and a wrong guess must not block a release.
#
# Exit 0 = both settled. Anything else = do NOT upload. The ship script runs this first.
#
#   Tools/launch-check.sh            # both
#   Tools/launch-check.sh ios|mac    # one
set -u
cd "$(dirname "$0")/.."
WAIT=${LAUNCH_CHECK_WAIT:-20}
LIMIT=${LAUNCH_CHECK_CPU:-30}
DD=${LAUNCH_CHECK_DD:-/tmp/paragon-launch-check}
WHICH=${1:-both}
FAILED=0
WARNED=0

cpu_of() { ps -o %cpu= -p "$1" 2>/dev/null | tr -d ' ' | cut -d. -f1; }

# Says whether the main thread sits in its run loop, ready for a click or a tap.
life_sign() { # name pid
  local name=$1 pid=$2 main seen=0
  # Three looks: one moment of work is not a freeze, three in a row are.
  for _ in 1 2 3; do
    main=$(/usr/bin/sample "$pid" 1 -mayDie 2>/dev/null \
      | awk '/com\.apple\.main-thread/ {on=1; print; next} on && (/ Thread_[0-9]/ || /^$/ || /^Total number/) {exit} on')
    [ -n "$main" ] && seen=1
    if echo "$main" | grep -q '__CFRunLoopServiceMachPort'; then
      echo "  $name main thread is waiting for events."; return
    fi
    sleep 2
  done
  if [ "$seen" -eq 0 ]; then
    echo "  WARNING $name: could not look at the main thread; a silent freeze would not be seen."
    WARNED=1
  else
    echo "FAIL $name: the main thread never waits for events — it is FROZEN at start."; FAILED=1
  fi
}

judge() { # name pid
  local name=$1 pid=$2 cpu
  if ! kill -0 "$pid" 2>/dev/null; then
    echo "FAIL $name: the app stopped within $WAIT s of starting."; FAILED=1; return
  fi
  # Three samples a second apart: one busy moment is not a loop, three are.
  local busy=0
  for _ in 1 2 3; do
    cpu=$(cpu_of "$pid"); cpu=${cpu:-0}
    echo "  $name CPU ${cpu} %"
    [ "$cpu" -gt "$LIMIT" ] && busy=$((busy + 1))
    sleep 1
  done
  if [ "$busy" -eq 3 ]; then
    echo "FAIL $name: still busy after $WAIT s — it is hanging at start."; FAILED=1
  else
    echo "OK   $name settled."
    life_sign "$name" "$pid"
  fi
}

if [ "$WHICH" != mac ]; then
  echo "== iPhone simulator"
  # 25 Dec 2026: LAUNCH_CHECK_UDID names the simulator to use. Without it the first booted
  # iPhone was taken — which, with several conversations building at once, was another app's.
  UDID=${LAUNCH_CHECK_UDID:-}
  if [ -n "$UDID" ]; then
    xcrun simctl boot "$UDID" >/dev/null 2>&1 || true
  else
    UDID=$(xcrun simctl list devices booted | grep -E "^ +iPhone" | head -1 | sed -E 's/.*\(([0-9A-Fa-f-]{36})\).*/\1/')
  fi
  if [ -z "$UDID" ]; then
    UDID=$(xcrun simctl list devices available | grep -E "^ +iPhone" | head -1 | sed -E 's/.*\(([0-9A-Fa-f-]{36})\).*/\1/')
    xcrun simctl boot "$UDID" >/dev/null 2>&1 || true
  fi
  if ! xcodebuild -project Paragon.xcodeproj -scheme Paragon -configuration Debug \
      -destination "id=$UDID" -derivedDataPath "$DD/ios" build -quiet >"$DD-ios.log" 2>&1; then
    echo "FAIL iPhone: the Debug build did not compile (see $DD-ios.log)"; FAILED=1
  else
    APP="$DD/ios/Build/Products/Debug-iphonesimulator/PARAGON.app"
    xcrun simctl terminate "$UDID" com.schabbauer.AMSPara >/dev/null 2>&1 || true
    xcrun simctl install "$UDID" "$APP"
    OUT=$(xcrun simctl launch "$UDID" com.schabbauer.AMSPara -paragon-test-vault 2>&1)
    PID=$(echo "$OUT" | awk -F': ' '{print $2}' | tr -d ' ')
    sleep "$WAIT"
    if [ -z "$PID" ]; then echo "FAIL iPhone: could not start ($OUT)"; FAILED=1
    else judge iPhone "$PID"; fi
    xcrun simctl terminate "$UDID" com.schabbauer.AMSPara >/dev/null 2>&1 || true
  fi
fi

if [ "$WHICH" != ios ]; then
  echo "== Mac"
  if ! xcodebuild -project Paragon.xcodeproj -scheme Paragon -configuration Debug \
      -destination 'platform=macOS' -derivedDataPath "$DD/mac" build -quiet >"$DD-mac.log" 2>&1; then
    echo "FAIL Mac: the Debug build did not compile (see $DD-mac.log)"; FAILED=1
  else
    BIN="$DD/mac/Build/Products/Debug/PARAGON.app/Contents/MacOS/PARAGON"
    # Build 307 (hardening-01): only ever start the Mac test copy under its own identity.
    # With the real bundle id it would share — and erase — the settings of the installed PARAGON.
    MACID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$DD/mac/Build/Products/Debug/PARAGON.app/Contents/Info.plist" 2>/dev/null)
    case "$MACID" in
      *.dev) ;;
      *) echo "FAIL Mac: the Debug app is '$MACID', not a .dev identity — refusing to start it"; exit 1 ;;
    esac
    "$BIN" -paragon-test-vault >/dev/null 2>&1 &
    PID=$!
    sleep "$WAIT"
    judge Mac "$PID"
    kill "$PID" 2>/dev/null; sleep 1; kill -9 "$PID" 2>/dev/null
  fi
fi

[ "$WARNED" -eq 1 ] && echo "!!! LAUNCH CHECK WARNING: a freeze at start could not be ruled out (see above)."
[ "$FAILED" -eq 0 ] && echo "LAUNCH CHECK PASSED" || echo "LAUNCH CHECK FAILED — do not upload"
exit "$FAILED"
