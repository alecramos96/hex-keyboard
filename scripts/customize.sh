#!/usr/bin/env bash
# Turns an upstream anomalyco/hex checkout into Alec's build: own app id, name, update channel and
# no feedback to Anomaly's inbox. Then applies every patch in patches/ in order.
# Usage: customize.sh <path-to-hex-checkout> <path-to-this-repo>
set -euo pipefail
HEX="$1"; ME="$2"
A="$HEX/android"
NAME="${HEX_APP_NAME:-Hex+}"

# Own application id, so it installs beside Hex (Play) and Hex Preview.
sed -i 's/applicationIdSuffix = "\.preview"/applicationIdSuffix = ".alec"/' "$A/app/build.gradle.kts"
grep -q 'applicationIdSuffix = ".alec"' "$A/app/build.gradle.kts"

# Own name in the launcher and keyboard list.
find "$A/app/src/preview/res" -name strings.xml -print0 | xargs -0 sed -i "s/Hex Preview/$NAME/g"

# Send feedback goes to Anomaly's inbox: leave it out of this build.
sed -i 's/^hexFeedbackKey=.*/hexFeedbackKey=/' "$A/gradle.properties"

# Our own patches (features ported from iOS, autocorrect tuning), applied in name order.
shopt -s nullglob
for p in "$ME"/patches/*.patch; do
  echo "Applying $(basename "$p")"
  git -C "$HEX" apply --3way --whitespace=nowarn "$p"
done
