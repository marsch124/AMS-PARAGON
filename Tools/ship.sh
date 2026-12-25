#!/bin/bash
# Uploads one build to TestFlight from this Mac, iPhone/iPad then Mac (build 305).
#
#   Tools/ship.sh 305            # the commit at HEAD, as 1.0.305 (305.1)
#
# **It stops when a tracked file has unsaved changes or HEAD is not on GitHub** (audit 50):
# only the commit is shipped, and it must not exist on this Mac alone. Untracked files are
# ignored.
#
# **The rule tests and the launch check run first and stop the upload when one fails**
# (the Core package's tests, build 326; Tools/launch-check.sh, build 305).
# Builds 301–303 went out hanging at start; this is the gate that would have stopped them.
#
# The App Store Connect key stays outside this public repository: ship.env next to the key
# sets KEY_PATH, KEY_ID and ISSUER_ID.
set -euo pipefail
BUILD=${1:?build number, e.g. 305}
R="$(cd "$(dirname "$0")/.." && pwd)"
ENV="$HOME/Documents/01 Leisure/30 App Development/Apple Developer/AMS PARA/ship.env"
# shellcheck disable=SC1090
source "$ENV"
OUT=${SHIP_OUT:-/tmp/paragon-ship-$BUILD}
W="$OUT/wt"
AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$KEY_PATH" -authenticationKeyID "$KEY_ID" -authenticationKeyIssuerID "$ISSUER_ID")
mkdir -p "$OUT"

# iCloud Drive parks a second copy as "name 2" when two writes meet (build 308, hardening-15).
# A stray copy in the repository or in .git means something was lost or doubled: stop and look.
STRAY=$( { git -C "$R" ls-files; ls -1 "$R/.git"; } | grep -E ' [2-9](\.[^/. ]+)?(/|$)' || true)
if [ -n "$STRAY" ]; then
  echo "NOT UPLOADED: stray iCloud copies found (names ending in \" 2\"):"; echo "$STRAY"; exit 1
fi

COMMIT=$(git -C "$R" rev-parse HEAD)

DIRTY=$(git -C "$R" status --porcelain --untracked-files=no)
if [ -n "$DIRTY" ]; then
  echo "NOT UPLOADED: these files have changes that are not committed, so they would be left out:"
  echo "$DIRTY"
  echo "Commit them (and push), or put them back, then run this again."
  exit 1
fi
NEW=$(git -C "$R" ls-files --others --exclude-standard -- App Core Tests Docs Tools .github)
[ -n "$NEW" ] && { echo "!!! New files that are NOT in this release (never added to git):"; echo "$NEW"; }
git -C "$R" fetch --quiet origin || echo "(could not reach GitHub; going by what was seen there last)"
if [ -z "$(git -C "$R" for-each-ref --contains "$COMMIT" refs/remotes/origin/)" ]; then
  echo "NOT UPLOADED: commit ${COMMIT:0:7} is not on GitHub. Push it, then run this again."
  exit 1
fi
git -C "$R" worktree add --detach "$W" "$COMMIT" >/dev/null
trap 'git -C "$R" worktree remove --force "$W" 2>/dev/null || true' EXIT
cd "$W"

# Build 326: the rule tests (the Core package) run before every upload. One of them was red
# from build 318 to 325 and nothing here noticed: the upload only asked the launch check.
echo "== Rule tests"
if ! swift test --package-path Core > "$OUT/rule-tests.log" 2>&1; then
  grep -E "error: -\[|with [1-9][0-9]* failure" "$OUT/rule-tests.log" | sort -u | head -20
  echo "NOT UPLOADED: a rule test failed (full log: $OUT/rule-tests.log)."; exit 1
fi
grep -E "Executed [0-9]+ tests" "$OUT/rule-tests.log" | tail -1

# 2 Dec 2026 (his yes): GitHub's screen tests were red from build 361 to 369 and nine builds went
# out over them unseen. Not a stop (a fix must still be able to ship), but it cannot be missed:
# the newest finished CI run is read here, and a red one is named with its red jobs.
echo "== GitHub's last test run"
if command -v gh >/dev/null 2>&1; then
  # Audit 50: this commit's own run first. It is only said, never waited for.
  if OWN=$(gh run list -R marsch124/AMS-PARAGON --workflow CI --commit "$COMMIT" -L 1 --json status,conclusion \
      -q '.[0] | "\(.status) \(.conclusion)"' 2>/dev/null); then
    case "$OWN" in
      "completed success") echo "This commit (${COMMIT:0:7}): green." ;;
      "completed "*) echo "!!! This commit (${COMMIT:0:7}): its test run ended '${OWN#completed }'." ;;
      ""|"null null") echo "This commit (${COMMIT:0:7}): no test run found yet, so it is NOT tested by GitHub." ;;
      *) echo "This commit (${COMMIT:0:7}): its test run is NOT FINISHED yet." ;;
    esac
  else
    echo "This commit (${COMMIT:0:7}): could not read its test run."
  fi
  echo "Newest finished run, of any commit:"
  LAST=$(gh run list -R marsch124/AMS-PARAGON --workflow CI -L 10 --json databaseId,conclusion,headSha,createdAt \
    -q '[.[] | select(.conclusion=="success" or .conclusion=="failure")][0] | "\(.databaseId) \(.conclusion) \(.headSha[0:7]) \(.createdAt[0:16])"' 2>/dev/null || true)
  if [ -z "$LAST" ]; then
    echo "(could not read GitHub's runs)"
  elif [[ "$LAST" == *" failure "* ]]; then
    ID=${LAST%% *}
    echo "!!! RED: GitHub's last test run ($LAST) failed in:"
    gh run view "$ID" -R marsch124/AMS-PARAGON --json jobs -q '.jobs[] | select(.conclusion=="failure") | "    - \(.name)"' 2>/dev/null || true
    echo "!!! Tell Martin in the release message, and repair it (CLAUDE.md, \"Red runs\")."
  else
    echo "green ($LAST)"
  fi
fi

echo "== Launch check"
LAUNCH_CHECK_DD="$OUT/check" Tools/launch-check.sh || { echo "NOT UPLOADED: the launch check failed."; exit 1; }

for p in App/Config/Paragon/Info.plist App/Config/ParagonShare/Info.plist App/Config/ParagonWidgets/Info.plist; do
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD.1" "$p"
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString 1.0.$BUILD" "$p"
done
/usr/libexec/PlistBuddy -c "Add :ITSAppUsesNonExemptEncryption bool false" App/Config/Paragon/Info.plist 2>/dev/null || true
xattr -cr . 2>/dev/null || true
for plat in iOS macOS; do
  xcodebuild archive -project Paragon.xcodeproj -scheme Paragon -destination generic/platform=$plat \
    -archivePath "$OUT/p$BUILD-$plat.xcarchive" "${AUTH[@]}" -quiet
  xcodebuild -exportArchive -archivePath "$OUT/p$BUILD-$plat.xcarchive" \
    -exportOptionsPlist Tools/ExportOptions.plist -exportPath "$OUT/p$BUILD-$plat-out" "${AUTH[@]}"
  echo "UPLOADED $plat"
done
date
