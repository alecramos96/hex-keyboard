# Hex+

Alec's own build of the [Hex](https://github.com/anomalyco/hex) keyboard for Android (MIT licensed).

- Every day at 5 AM Pacific, GitHub Actions takes the newest Hex Android code from `anomalyco/hex` (`dev`),
  applies this repo's changes and publishes a signed APK under Releases. No change upstream or here, no build.
- It installs as **Hex+** (`ly.anoma.hex.alec`), beside Hex and Hex Preview, signed with its own key.
- `scripts/customize.sh` sets the app id and name, points the updater at this repo's `channel` branch and turns off
  Send feedback (it would go to Anomaly's inbox).
- `patches/*.patch` are the features ported from Hex for iPhone, applied in name order. If upstream changes break a
  patch, the build fails and the last good release stays.

Run a build by hand: Actions › Build Hex+ › Run workflow.
