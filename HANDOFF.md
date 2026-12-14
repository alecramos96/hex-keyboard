# Hex+ handoff: read this first

This file is the shared source of truth for every AI agent working on Hex+ (Claude, Grok, OpenBot or another).
**Before you start:** read this file and `git log`. **When you finish:** add a line to the Changelog below in the
same commit as your change. Keep this file short.

## What Hex+ is

Alec's personal Android keyboard. It's the open source [Hex](https://github.com/anomalyco/hex) keyboard (MIT, by
Anomaly) plus his own changes. It runs on his Pixel 11 Pro Fold as the app **Hex+** (`ly.anoma.hex.alec`), next to
Hex Preview (`ly.anoma.hex.preview`). Hex+ is his default keyboard.

## How the repo works (it is NOT a fork)

- `.github/workflows/build.yml` runs every day at 13:00 UTC, on pushes to `patches/`, `scripts/` or the workflow,
  and by hand (Actions › Build Hex+ › Run workflow). It clones `anomalyco/hex` branch `dev`, runs
  `scripts/customize.sh`, applies every `patches/*.patch` **in name order**, builds `assemblePreview`, signs it and
  publishes a GitHub release `hexplus-<run>` with the APK. Nothing changed upstream or here = no build.
- `scripts/customize.sh` sets the app id suffix `.alec`, the name Hex+, and turns off Send feedback (it would go to
  Anomaly's inbox).
- Android source to change lives in the upstream checkout under `android/app/src/main/java/ly/anoma/hex/`. The iOS
  feature specs to port are in upstream `ios/docs/keyboard.md` and `ios/docs/dictation.md`.

## Rules

1. **One feature = one patch file** `patches/NN-short-name.patch`, numbered after the last one. Patches stack: make
   yours against a clean `anomalyco/hex` dev checkout **with all earlier patches already applied**, then
   `git diff` > your patch. Check it with `scripts/customize.sh <hex-checkout> <this-repo>` on a fresh clone.
2. Don't edit upstream any other way. Don't touch the signing steps, the `KEYSTORE_*` secrets or the `channel` branch.
3. New settings: put new strings in `res/values/strings.xml` with `translatable="false"` and a `hexplus_` prefix,
   and new preference keys with a `hexPlus` prefix, so they never clash with upstream's.
4. Compile check before pushing: `cd android && ./gradlew :app:compilePreviewKotlin :app:testPreviewUnitTest`
   (needs JDK 21, Android SDK 36, NDK 27.2.12479018, CMake 3.22.1). Full `lintPreview` has 5 upstream errors; ignore those.
5. If upstream changes break a patch, the daily build fails and the last good release stays. Fix the patch (regenerate it) rather than deleting it.
6. Don't install on the phone or change phone settings. Claude installs builds on the Fold over adb from Alec's Mac.
   Don't touch his GboardWu install.

## Ideas not built yet (check the Changelog first so you don't duplicate)

- iOS ports: Smart context autocorrect, Learn how I type, Live words (text while you talk), Voice isolation,
  quick accents, emoji shortcodes, punctuation on the period key
- Raycast-style: text snippets from a keyword, calculator and unit converter in the strip, action row
  (tab, arrows, ctrl), long-press a letter to run an action, per-app profiles, change case
- AI: Translate (Quick Fix and Rewrite are built; on-device Gemini Nano in an IME is still untested on device).
- Already in upstream (don't rebuild): spoken punctuation, list formatting, clipboard history (Labs), context words,
  swipe typing, spatial autocorrect, adaptive touch.

## Changelog (newest first)

- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `60-multi-undo-redo`. Settings › Keyboard › Typing › Undo history (`hexPlusUndoHistory`, on by default): an in-memory history of the field's last 15 steps. The field's whole text is read (`getExtractedText`, fields up to 20,000 characters) only after an 800 ms pause in typing and just before and after a paste, snippet insert or expansion, AI change or delete slide, never per key; what changed since the last reading is one step (`UndoHistory.kt`, 10 unit tests). The strip's Undo tool and the Action row's Undo still revert an autocorrection first, then the last step; holding Undo, or the new Redo tool (shown only after an undo) and optional Action row Redo item, steps forward. Each undo checks the text is still where the step left it and otherwise drops the history rather than editing the wrong text. Cleared on a new field, the keyboard hiding, turning the setting off or the private session; never in password or no-learning fields. Fields Android can't read whole keep no history. Untested on the Fold so far.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `59-clipboard-search`. The Hex menu's Clipboard and Snippets pages open with a Search field (no setting; Clipboard history and Snippets already gate the pages). Tapping it brings the keys back under the page, which shrinks to a results area of up to 200 dp (the keyboard kept within 60% of the screen, two thirds turned, as the emoji panel), and the keys type into the query through Emoji search's `EmojiQuery` capture, so nothing reaches the app, autocorrect or learning. Every word must match (case and accents ignored) the clip text, or a snippet's title, keyword or body; Return hides the keys and keeps the filter, ✕ clears it, and it is dropped when the page or menu closes (`MenuFilter.kt`, 6 unit tests). The menu now sits before the keys in `KeyboardView` so the two can show together; alone it looks as before. Untested on the Fold so far.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `58-smart-clipboard`. Labs › Keyboard › Smart clipboard (`hexPlusSmartClipboard`, on by default, needs Clipboard history and Keyboard tools): a one-time code in a fresh copy (the code itself, `G-123456`, or a short message naming a code) shows as a strip chip "Code 123456" that types only the digits, even with Offer what I just copied off. Holding a Clipboard item adds Clean link (drops utm_*, fbclid, gclid, si, igsh and other trackers), One line and Just the link or email, each typing the result. All local regex in `SmartClip.kt` over what Clipboard history already kept, so sensitive clips, password and no-learning fields and private-session copies never reach it; 12 unit tests. Untested on the Fold so far.
- 2026-12-14, Claude: `57-graphite-raised-theme`. New Key colors theme **Graphite** (Raycast-style): near-black board, raised glossy keys (new `KeyGloss.kt`: top-lit gradient face over a darker lip that sinks on press), enter always in the action colour (`KeyColorSet.alwaysAction`). Variants Graphite Red, Green, Orange, Purple change only the Return/accent colour. Other themes can opt in with `glossy = true`.
- 2026-12-14, Claude: `56-hide-literal-button`. The quotes button (Literal next word) is off the strip by default; Keyboard › Literal button in toolbar brings it back (`hexPlusLiteralInStrip`). Alec didn't use it. Still in the Hex menu and Action row.
- 2026-12-14, Claude: `55-more-dictation-looks-and-sounds`. Settings › Dictation › Animation style and colors (shown while Hex dictation animation is on) opens a page with a live self-talking preview, five styles (Honeycomb, patch 44's default, plus Bars, Wave, Ripple and Sparkle) and nine palettes (Keyboard accent, the default, plus Sunset, Ocean, Aurora, Neon, Candy, Ember, Rainbow and Mono) that also tint the emblem; colours hold still with animations off. Labs › Dictation sounds › Sound gains five sets made on the phone by `HexSynth` (Chime, Bubble, Glass, Retro, Hexatonic), rendered once to the cache as WAVs, with start sounds under 250 ms; prefs `hexPlusDictationStyle` and `hexPlusDictationPalette`. Kotlin compile untested here (no Android SDK in the cloud session); the pure parts' 22 unit tests pass standalone. Untested on the Fold so far.
- 2026-12-14, Claude: `54-one-toolbar`. With Labs › Keyboard tools on, the Action row isn't drawn (it repeated clipboard, quotes and emoji under the strip's tools); the strip shows the AI key instead, so there is one toolbar row. `HexKeyboard.shownActionRow` = activeActionRow && !keyboardTools; per-app profiles still read activeActionRow.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `53-tabletop-posture`. Settings › Keyboard › Layout and size › Tabletop posture (on by default, adds androidx.window 1.4.0): with the Fold half open and the hinge horizontal across the inner screen, every key stays below the crease (FoldingFeature bounds in screen space, 12 dp margin each side of a non-occluding hinge); the strip and Action row sit just above the fold line when they don't fit below, the emoji panel never grows past the crease, and keys that alone would reach it take a smaller Height step until the posture ends. The hinge is watched only while the keyboard view is attached. Flat, book posture and the cover screen are unchanged. Untested on the Fold so far.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `52-keyboard-settings-sections`. Settings › Keyboard's single 25-row card is split into labelled groups (Layout and size, Look, Shortcuts, AI, Typing, Feedback) using the Labs section pattern, with rows in their existing order, and Look gains a Key colors entry that opens the theme list and returns to Keyboard (Labs › Keyboard › Key colors still works and returns to Labs). Settings is already a 520 dp column, so cover and inner screens read the same.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `51-key-color-swatches`. Labs › Keyboard › Key colors shows a miniature swatch before each theme's name (keyboard background, two letter keys, the modifier and the action or Hex accent, with the 1 dp outline on Frosted and High contrast), resolved live so Material You, OLED Black and the light/dark themes match the current wallpaper and mode. Settings is already a 520 dp column, so cover and inner screens look the same.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `50-split-action-row`. In Split on the inner screen the opt-in Action row shows its shortcuts as two tonal groups, each centred over its half of the keys (the first half of the list, one more when odd, on the left), instead of one group stranded over the empty centre gap. Button sizes are unchanged; Full, Left, Centre, Right and the cover screen keep the single centred group.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `49-wide-menu-column`. On the inner screen (600 dp+, portrait and landscape) in Full or Split, the Hex menu, its Clipboard and crop pages and the dictation review panel lay out in a centred column capped at 560 dp instead of stretching labels and values 800 dp apart; the cover screen (including landscape) and Left, Centre and Right are unchanged.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `48-menu-row-press`. Hex menu rows (home, Style, Language, Layout, AI, Snippets, This app and held-key characters) show a rounded 12 dp highlight inset from the row edges in the theme's pressed colour while held, so menu taps answer like the strip chips and keys. Nothing changes at rest; same on cover and inner screens.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `47-strip-tool-states`. Strip toggle tools now show when they are on: the tools key while it swaps in the tools and the Literal tool while armed draw an accent circle under an accent-ink icon (pressing steps to the accent's pressed colour), matching the Action row's active buttons. Same on cover and inner screens, including the Split tools half.
- 2026-12-13, Project Manager (Claude Opus 5.5 in T3): `46-strip-chip-polish`. Undo dictation and Paste copied chips use the same pressable tonal pill as the other strip chips (they had no pressed state); accent chips (Private, review Insert) press to the accent's own pressed colour, and tonal strip pills carry the 1 dp theme outline on Frosted and High contrast. Same on cover and inner screens.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `45-true-split`. True split keyboard in Split mode following the iOS split spec: two independent space bars (one per half, preserving hold-space dictation, cursor slide and two-thumb selection on both), duplicated middle letters on odd rows (G and V on QWERTY), an inactive centre gap excluded from touch targets in KeyRowLayout, and unsplit coordinate mapping for spatial autocorrect and swipe typing. Untested on the Fold so far.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `44-hex-dictation-animation`. Lightweight Canvas-drawn Hex dictation animation in the recording strip and voice bar (pulsing nested-hexagon brand emblem plus mic-reactive honeycomb hex-cell waveform and transcribing shimmer) with a default-on toggle under Settings › Dictation and static reduced-motion rendering when system animations are off.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `43-modern-themes`. Add five built-in modern themes under Labs › Keyboard › Key colors (Frosted, High contrast, Warm sand, Cobalt and Coral) with coherent key, modifier, label, outline, strip, accent and navigation bar styling.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `42-shift-recase`. Opt-in Tap Shift to recase word toggle under Keyboard settings: tapping Shift right after a word (or its single trailing space) capitalizes it and double-tapping makes it ALL CAPS, only when nothing is selected, preserving normal Shift chords and Caps Lock.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `41-per-app-profiles`. Minimal per-app profiles keyed by EditorInfo.packageName: remember or override unfolded layout, keyboard height and action row on/off from the Hex menu's This app page, with a Settings › Keyboard › Per-app profiles list to inspect and clear overrides.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `40-letter-hotkeys`. Opt-in per-letter long-press hotkeys under Keyboard › Letter hotkeys to run AI Quick Fix, AI Rewrite tones or insert a saved snippet; unassigned letters keep default secondary symbols and accents without affecting flick-down symbols or swipe typing.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `39-snippets`. User-saved on-device text snippets with an add/edit/remove editor under Keyboard › Snippets, insertion from the Action row, strip tools or Hex menu, and optional space-triggered keyword expansion, stored locally and excluded from cloud backup.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `38-action-row`. Opt-in Action row setting (off by default) under Keyboard settings showing a customizable tonal row of shortcuts above the keys (AI Quick Fix, Clipboard, Layout switcher, Paste, Literal next word, Emoji, Undo, Private session, Settings) with add, remove and reorder controls and strip de-duplication.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `37-private-session`. Private session toggle in the Hex menu: pauses typing, dictation and emoji learning, clipboard history capture and previews, and both on-device Nano and Gemini API key cloud AI until turned off, with a persistent lock badge indicator in the strip.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `36-literal-next-word`. One-tap Literal next word button in the strip and keyboard tools that suppresses autocorrect, nearby-key substitution, text replacements, smart quotes and double-space period for the next token only, showing an active Literal pill until the word ends or is tapped to cancel.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `35-dictation-review`. Opt-in Review before inserting toggle under Dictation settings: pauses after dictation completes to show the transcript with Insert, Retry and Discard (full scrollable panel on the keyboard, compact strip bar on hardware keyboard).
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `34-screenshot-crop`. Hold a screenshot thumbnail on the Clipboard page to open an on-device cropper (drag corners, edges or interior) with Cancel, Reset and Paste; all decoding and cropping run locally on device.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `33-paste-queue`. In-memory clipboard paste queue: tap Queue on the Clipboard page to select items in order (with numbered badges), then tap the strip paste queue chip or Paste tool to insert each queued item sequentially across fields.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `32-two-thumb-select`. While sliding the space bar to move the cursor, touching Shift with the other thumb anchors and extends the text selection (with Shift+arrow fallback for non-readable fields) without disrupting Shift typing or rollover.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `31-flick-down-symbols`. Opt-in Flick down for symbols setting under Keyboard settings: pull down on a letter key to type its secondary number or symbol without breaking swipe typing or long press, with visual keycap feedback respecting disabled animations.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `30-docked-pad`. Dock numeric, PIN, phone, date/time and symbol number pads to the dominant thumb edge on wide unfolded screens (following Unfolded width and Hex key side) instead of stretching across the full width.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `29-per-screen-size`. Separate cover and inner screen keyboard height and number-row preferences remembered per display (600 dp+ wide detection), with Unfolded height under Keyboard settings and Unfolded number row under Labs › Keyboard.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `28-layout-picker`. Replace the cycling Unfolded width entry in Keyboard settings with illustrated layout choices (Full, Split, Left, Centre, Right) drawn in miniature screen previews with a highlighted selected-state border and checkmark indicator.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `27-unfolded-strip`. In Split mode on wide screens, place suggestions above the dominant thumb half (following Hex key side) and tools above the other half, while keeping dictation recording controls centred and capped at 480 dp.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `26-oled-black`. OLED Black theme under Labs › Keyboard › Key colors (#000000 background, #202124 keys, #303134 modifiers, #F1F3F4 labels) with dark wallpaper accent where available and matching navigation bar appearance; preserves existing themes.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `25-haptic-character`. Opt-in Subtle typing haptics toggle under Keyboard settings and the Hex Feedback menu: lighter typing ticks with distinct confirmation cues for Enter and layout changes, preserving strength settings and dictation cues.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `24-press-motion`. Compress key faces to 96% on press with 100 ms recovery and smooth 165 ms strip state transitions, respecting disabled system animations without delaying input.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `23-toolbar-group`. Group strip tools in a rounded tonal container with 20 dp icons and 44 to 48 dp targets where space permits, keeping the Hex button visually separate and accent-colored.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `22-suggestion-pill`. Remove vertical dividers from the suggestion strip; automatic correction uses a filled tonal pill while alternatives stay transparent with pressed pill backgrounds, preserving stable word positions.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `21-typography`. Inter Variable weight scale: 450 letters, 550 function labels, 500 suggestions and 600 selected correction, keeping automatic label and strip fitting.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `20-refined-spacing`. Refined key spacing toggle under Keyboard settings (default on): 4 dp horizontal gaps, 4 dp outer margins and 8 dp vertical gaps on normal-height portrait rows, preserving row pitch and compact layouts.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `19-key-shapes`. Expressive key shapes toggle under
  Keyboard settings (default on): 10 dp letters, 14 dp modifiers, pill Space and Enter; changes drawn faces only,
  preserving touch targets.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `18-dynamic-color`. Material You Dynamic color
  theme under Labs › Keyboard › Key colors using wallpaper-derived system colors (API 31+, falls back to Automatic
  below): neutral keyboard background, tonal keys, secondary-container modifiers and primary action key.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `17-split-width`. Adjustable Split half width
  setting (240, 260, 280 or 300 dp per half, default 280 dp) under Keyboard settings, applied live in Split layout.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `16-layout-switcher`. Instant layout switcher in
  the Hex menu on wide screens to switch Full, Split, Left, Centre and Right without leaving the active editor.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `15-ai-gemini-key-fallback`. Opt-in Keyboard
  setting (off by default) for a user-supplied Gemini API key stored only on the phone; calls Gemini Flash REST API
  only when on-device Nano is unavailable and the user taps an AI action.
- 2026-12-13, Project Manager (Gemini 4 Neon via Antigravity in T3): `14-ai-quick-fix`. Strip AI button (Quick Fix,
  Shorter, More formal, Friendlier) using on-device Gemini Nano via ML Kit GenAI Proofreading/Rewriting, hidden in
  password and no-learning fields, with atomic undo and a Keyboard settings toggle.
- 2026-12-13, Claude: `13-hold-space-lift-finishes`. Fixes an upstream bug: with Labs › Hold space = Dictation,
  letting go of space didn't end the dictation (the hold had already taken space out of the rollover). Installed as build 7
  (0.2.3-preview.7) on 2026-12-13; launches with no crash. Alec hasn't confirmed the fix by hand yet.
- 2026-12-13, Claude: `12-split-keyboard`. Keyboard › Unfolded width › Split: two halves with a gap on a wide
  screen (halves 280 dp; `KeyRowLayout` split). Installed as build 6. Alec hasn't confirmed the look yet.
- 2026-12-13, Claude: `11-screenshots-in-clipboard`. Labs toggle under Clipboard history: the last hour's
  screenshots on the Clipboard page; a tap pastes (commitContent through our FileProvider, else copies).
- 2026-12-13, Claude: `10-unfolded-width`. Keyboard › Unfolded width: Full / Left / Centre / Right on the open Fold.
- 2026-12-13, Claude: repo, daily build and signing set up. First build installed on the Fold.
