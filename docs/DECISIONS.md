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

## Phase 1

- **Encrypted database:** Drift with SQLite3MultipleCiphers. The key is random, made on the phone and kept in Android's secure storage.
- **One way in:** screens never write to the database directly. Everything goes through `Store`, and all totals come from one in-memory `Ledger` read from the database. So one edit updates every screen.
- **Permanent signing key** lives outside the repo. All build types use it, so any build updates any other without losing data.
- **Plain method channels instead of Pigeon.** There are few native calls, and generated code added more than it saved.
- **Android 11 is the oldest supported version** (minSdk 30).
- **Backup:** one encrypted file, password turned into a key with 210,000 rounds of PBKDF2. The Gemini key is never in it. Without the password nobody can open it.

## Phase 2

- **Capture runs in Kotlin** without starting Flutter. It keeps only recognised payments; everything else is dropped at once.
- **SMS from ordinary phone numbers are ignored**, because banks use sender names. This stops simple fake messages.
- **The same payment** is matched by reference number first, then by amount, direction and time.
- **The parser samples are made up.** They must be replaced with real masked ones from "Improve parser".

## Phase 3

- **Moods** come from spending against the plan: under half playful, under 85% happy, up to the plan full, above it sleepy. Never sad or hurt.
- **Growth** comes from logging only and never from the amount.
- **The daily egg** depends on the date, not on chance, and never costs anything.
- **Blender renders one low-priority job at a time**, because this laptop has no separate graphics card.

## Phase 4

- **Map outlines** come from DataMeet, simplified (see `assets/CREDITS.md`). No online map tiles, so no place is ever sent anywhere.
- **Three places off the map:** Cloud City (online), EMI Road and "No place yet". With the map they always add up to the timeline total.

## Phase 5

- **River:** all streams use one scale, so widths can be compared. Spending with no known income behind it is shown as its own source, never hidden.
- **EMI:** interest is rounded to the paisa each month and the last instalment takes the remainder.

## Phase 6

- **Gemini is called over plain HTTPS** (`generateContent`) with the key in a header, never in the address.
- **AI may only suggest.** A bill total is filled in only when the phone's own text reading found the same figure. Any number in an answer must exist in the data it was given, or the answer is replaced by the offline one.
- **Without a key,** speech uses the phone's own recogniser and bills are read on the phone.
- **ML Kit's usage reporting is removed** from the app.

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

## Phase 9

- **Festivals:** Vishu and Thiruvonam 2027 are filled in from published calendars. The two Eids depend on the moon, so they have no date until one is set in Settings. Every date can be changed.
- **Monsoon** (June to September) brings short showers to the World, not constant rain.
- **Sounds** are calculated by a script, so there is no licence question. Off until enabled, and silent whenever the phone is.
- **Still art is kept as one picture.** The river and the resting map were repainting blurs 60 times a second. The map mist now drifts only while the map moves.
- **Location uses Android's own service.** Google's one put a dialog over the app while saving an expense.
- **"I have a backup"** is on the first onboarding page, so a new phone needs no setup before restoring.
- **Touch targets and labels** are checked by a test on every main screen.

## After phase 9: five additions (December 2026)

- **Can I buy this?** compares "safe each day from tomorrow" before and after the price, assuming nothing else is spent today. A test checks that it equals what the World will show tomorrow. The dream line is the price divided by the planned saving per day, rounded up. It never says no.
- **Friends' boats.** The full bill counts as spending until money comes back. Money back is a *return* in the same creature, not income. What is left is always worked out from payments that still exist, so undo and delete bring a boat back. One boat per friend, any number of bills. An equal split leaves the odd paisa with me.
- **A bank credit that equals a boat is only suggested**, never linked by itself. If it was marked by hand first, the bank message joins that entry, so it counts once.
- **Database version 2** adds the tables `debts` and `debt_payments`. Older data and older backups open as before.
- **Diary.** One line per creature per finished week (Monday to Sunday), written by rules from real payments, without AI. A creature nobody visited had a nap.
- **Focus.** Holding a creature brings it forward; holding and moving still carries it. The blur is made once into a picture, because a live blur is too slow.
- **Past days.** Pinching goes World, week, month; the island button and Day, Week, Month do the same without a pinch. Months here are calendar months, not salary cycles. Days not recorded yet are pale and are never called rest days.
- **Installing.** Play Protect in India blocks apps that can read SMS or notifications when the APK is opened from a file manager, browser or chat. Install over USB. Play Protect stays on.
- **The icon is always in colour.** The one-colour layer for themed icons was removed at Naveen's request.
- **README pictures** are drawn by `tools/readme/make.py` from the Blender renders and demo-mode screenshots, never from real data.
- **Downloads** are arm64 only, signed with the permanent key and attached to GitHub Releases, so an update keeps the data.
- **Birthday keeps its year** (`yyyy-mm-dd`). The older `mm-dd` form is still read. Moving festivals can be set up to five years ahead.
- **EMIs, subscriptions and salary add themselves** on their day, on the phone, without any bank message. Days while the app was closed are filled in at the next opening. Bills change every month, so they wait unless switched on. Each can be switched off.
- **Counted once.** A bank message or own entry of the same amount from 7 days before to 10 days after belongs to the automatic one. A salary may differ by up to 20%, and the bank's figure wins.
- **A deleted automatic entry stays deleted**, because each day is looked at only once. Automatic entries give no growth points.
- **A changed salary** corrects this cycle's automatic entry and all later ones, never earlier months.
