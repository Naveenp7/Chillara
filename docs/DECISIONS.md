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
