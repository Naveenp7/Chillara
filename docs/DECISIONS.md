# Decisions

## Phase 0

- **flutter_scene, checked 2026-12-24.** Version 0.25.1 (19 Dec 2026) now supports stable Flutter 3.47.6 or newer. It is still pre-1.0, warns of breaking changes in minor releases, and needs Flutter GPU switched on. This machine has Flutter 3.47.2. Not adopted: Naveen decides. Pre-rendered Blender art stays the default.
- **Blender 4.5 LTS**, so the art scripts give the same result for years.
- **Theepori is a round gecko** with eyes on top of its head, spots and a curled flame tail, so it does not resemble a known orange fire-lizard character.
- **Contact shadows are drawn in Flutter**, not baked in, so they shrink and fade when a creature jumps.
- **Phase 0 stores nothing.** Amounts live in memory (integer paise) and disappear on restart. The database is phase 1.
- **Voice, camera, paste and more icons are hidden** in the add sheet until they work (rule 9).
- **Navigation places in phase 0:** World shows all three characters. The other places are not built, so in this test build each tab shows one character close up that can be turned 360 degrees. No fake map or charts.
- **Haptics are on, sound is absent** in phase 0. The sound switch arrives with the settings screen.
- **No live blur behind the nav bar.** Measured on the Motorola Edge 50 Pro: blur took drawing from 1.7 ms to 16 ms per frame. A nearly opaque white pill looks the same against the pale sky.
- **Turntables are rendered at 864 px**, other clips at 432 px, because close-ups fill the screen.
- **The icon is an interim Chillu**, so the phone shows no Flutter logo. The designed icon is phase 9.
- **Signing.** Phase 0 uses this computer's debug key, since nothing is stored. A permanent key is made before phase 1 holds real data; installing that build needs one uninstall of the look test.
- **Coins are thrown, not dropped on.** A flick picks the creature closest to its direction. A slow drag picks the creature under the finger. Anything else springs back and logs nothing.
- **The expense counts when the coins leave the hand**, so closing the sheet early never loses it.

## Phase 7

- **Widgets are plain Android widgets (RemoteViews), not Jetpack Glance with home_widget as the spec says.** Each one is a picture with the words painted on in the app's fonts, plus a spoken description. Reason: no extra Compose code in the app, and widget facts stay encrypted instead of in open preferences. `home_widget`, `flutter_local_notifications`, `flutter_timezone` and `timezone` were removed.
- **Safe-to-spend on the widget** comes from the same tested Dart code, worked out for the next 14 days. Payments captured while the app is closed are taken off natively. After 14 days without opening, it says "Open me" rather than guess.
- **Widgets and reminders never use demo data.**
- **Reminders** are planned in Dart and shown by Android with inexact alarms, so they can be some minutes late. That avoids the exact-alarm permission. One message a day besides due dates, none from 22:00 to 8:00, and tuck-in reminders stop after 14 days without opening the app.
- **"Tomorrow" is worked out when shown**, because a message held overnight would otherwise be wrong.
- **A pasted or shared bank message** gives only its first amount, and is never sent to AI.
- **ML Kit classes are kept in the release build.** Without that rule, bill reading failed in release and worked in debug.

## Phase 8

- **Quiz:** three questions a day, worked out from real payments of the last 7 to 30 finished days. EMIs and money put into savings are left out. A tie is never asked. The same question rests 14 days. Wrong choices are always real names or real amounts from the same month. A test recalculates every answer from raw database rows.
- **Streak:** counts nights tucked in. It pauses and never resets.
- **Creature Merge** uses `forge2d` directly inside Flame. The bridge package `flame_forge2d` was not needed. Creatures fed in the last 7 days take the four smallest sizes, because those are the ones you see most.
- **Bill Slash:** bills carry no amounts. A savings coin costs 2 points, never below 0. Android gives an app only 200 dp of each screen edge, so Back pauses the round instead of leaving it.
- **Game rewards:** one cosmetic item a week per game for finishing a round, whatever the score.
- **Monthly Movie:** about the last finished cycle. Money put into savings is shown on its own line, not as spending. The same painter draws the screen and the saved file. The video is 720x1280 at 24 fps, made by the phone's own H.264 encoder and saved to Movies/Chillara. No permission is needed. It has no sound.
- **Weekly Episode** now also leaves savings out of the biggest bite.
