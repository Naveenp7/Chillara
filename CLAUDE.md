# Chillara

Android-only Flutter expense tracker for one user. Full specification: `docs/SPEC.md`. Re-read the relevant section before each phase. Record small decisions in `docs/DECISIONS.md`.

**Current phase: all 9 are built, plus five additions (price check, boats, diary, past days, focus). What remains is the check on Naveen's own phone.**

Working rules: reply in simple English; no Anthropic or Claude co-author line in commit messages; never claim something works unless it was run; ask only about things that are costly to change or affect data or privacy; no hidden simplifications.

The sections below are copied from the spec.

## 3. Rules you must not break

1. **Never invent a number.** Every amount on screen comes from the database through tested code. AI may only phrase numbers that code has calculated.
2. **Money is stored as integer paise.** Never use doubles for money.
3. **Logging takes under 3 seconds.** Animations never block input and can always be tapped through.
4. **No shame and no loss.** Creatures never die, starve or get taken away. Missing a day costs nothing. Overspending makes a creature round and sleepy, not hurt.
5. **No gambling patterns.** No paid items, no spinning wheels, no reward for spending more money. Rewards come from logging, reviewing and staying within plan.
6. **The app never moves money.** It does not start payments and never asks for a UPI PIN, card number, CVV, OTP or bank login.
7. **Private by default.** No account, backend, ads or analytics. The only network calls go to the Gemini API, and only when I have added a key.
8. **Everything works without AI and without permissions.** Each permission unlocks a bonus; refusing one never breaks a screen.
9. **No fake or placeholder screens.** If something isn't built, it isn't visible.
10. **Text budget:** at most about 12 words of explanation per screen, not counting names, amounts and labels. Show, don't tell. Still give every icon-only control a screen-reader label.

## 13. Visual design

**Direction: "a toy box in morning light".** Soft clay objects, real shadows, clean open space and one strong colour per moment. It should look like a designed toy, not a finance app and not a generic AI-made app.

**Avoid:** purple-blue gradients everywhere, glass cards stacked on each other, emoji used as icons, identical rounded cards in a grid, default Material look, neon and confetti for everything.

**Colour (light only)**

| Token | Value | Use |
|---|---|---|
| Sky | `#EAF6FF` to `#FFF8EC` | Background, shifting with time of day |
| Paper | `#FFFFFF` | Sheets |
| Ink | `#1F2A37` | Text |
| Ink soft | `#5B6776` | Secondary text |
| Chillu gold | `#FFB81C` | Primary action, always with Ink text on it |
| Backwater | `#14A8A0` | Money left, positive |
| Laterite | `#C8553D` | Attention, over plan |

Creature colours sit on top of this neutral base. Body text needs at least 4.5:1 contrast. Never show a state by colour alone.

**Type:** a rounded, friendly display face for amounts (Baloo Chettan 2, which also supports Malayalam) and a clean text face (Manrope, with Noto Sans Malayalam as fallback). Bundle the fonts. Use tabular figures if the font has them; otherwise lay digits out in fixed-width boxes so counters don't shake.

**Shape and depth:** light always comes from the top left. Contact shadows are soft and tinted by the object. Large radius on sheets, small on chips.

**App icon:** Chillu's face peeking over the edge of a coin on a warm sky background. Provide adaptive foreground and background layers (no monochrome: always in colour), and check it at 48 px.

**Sound and haptics:** short wooden, bubble and coin sounds, off until enabled. Each creature has its own haptic pattern. Use only sounds you generate or that have a licence allowing this use, and record them in `assets/CREDITS.md`.

## 14. 3D and animation: how to actually do it

**Decision:** use the **stable** Flutter channel. As of the research for this document (December 2026), `flutter_scene` needs Flutter's master channel and calls itself an early preview, so don't build the core app on it. Check its status once at the start; if it now supports stable, propose it to me, but don't switch without asking.

**Use these instead:**

1. **Pre-rendered 3D art from Blender.** Write Python scripts that model, light, animate and render the creatures, vehicle, icons and World props with transparent backgrounds. Run Blender headless. This gives real 3D looks at low runtime cost, and every asset can be regenerated from code.
   - One shared scene file for materials, lighting and camera, so everything matches.
   - Per creature: idle, eat, happy, sleepy and poke, plus a 24-angle turntable for the Den.
   - About 384 px frames, 20–24 frames per loop, packed as WebP atlases with a JSON index.
   - If Blender isn't installed, ask me to install it. It is free.
2. **Layered depth.** Separate background, middle and front layers move with the tilt sensor and scroll.
3. **Fragment shaders** for water, mist, light rays, heat glow and the liquid tab indicator.
4. **CustomPainter or `Canvas.drawVertices`** for the extruded map, with top and side faces, correct drawing order and shading from the shared light direction.
5. **Flame and Forge2D** for the two mini-games only.

**Motion rules**
- Springs for anything touched; short eased curves for everything else.
- Presses respond immediately. Most transitions take 200–350 ms. Only story moments may take longer, and they can be skipped.
- Every animation can be interrupted and continues from where it is.
- Coins must visibly travel from where I tapped to where they land, so motion explains what happened.
- One hero animation at a time; everything else stays calm.
- Respect the system "Remove animations" setting with simple fades and still poses.

**Performance budget**
- 60 fps on my phone in profile mode, with no regular frame over 16 ms.
- Animate at most 5 creatures at once; the others use still poses. Decode atlases at display size and release them when leaving a screen. Keep decoded images under about 150 MB.
- Stop all tickers and sensors when a screen is hidden.
- Cold start to a usable amount pad: under 2 seconds.

## 16. Build order

Work in phases. At the end of each: run the analyzer and tests, build the APK, look at real screenshots or a recording of the running app, fix what looks weak, commit, and give me a 5-line summary with anything I need to test on my phone. Then wait for my OK.

| Phase | Build | Finished when |
|---|---|---|
| **0. Look test** | Chillu, Theepori and Biri from Blender; the add-expense throw; the navigation bar | I say it feels good on my phone. **Don't go on until I do** |
| **1. Core** | Database, engine with tests, add, edit, undo, timeline, simple World, app lock, backup | I can use it for a full day and the totals are right |
| **2. UPI capture** | Listener, SMS, parser, duplicates, notification buttons, Mystery Eggs, permission helper | Every sample test passes and 10 of my real payments are captured once each |
| **3. World and creatures** | Full World, all creatures, moods, growth, onboarding, remaining art | Onboarding takes under 90 seconds and the World stays smooth |
| **4. Map** | Three zooms, relief, hexes, fog, time slider, Cloud City | Map totals plus off-map totals equal the timeline total |
| **5. Flow and Garage** | Salary River, EMI, true vehicle cost, charts, Weekly Episode | River streams add up to income to the paisa; the EMI schedule matches a hand-checked example |
| **6. AI** | Key setup, voice, bill reading, Ask Chillu, safeguards | Every feature still works with the key removed and in aeroplane mode |
| **7. Outside the app** | Widgets, shortcuts, tile, reminders, share target | They survive a reboot and show the right state when capture is paused |
| **8. Den** | Collection, quiz, two games, rewards, Monthly Movie | Quiz answers are checked against the database |
| **9. Polish** | Performance, accessibility, sound, icon, seasonal scenes | It meets every budget in section 14 |

**Tests that must exist**
- Money and cycle maths, including payday on the 31st, February, leap years, late salary and two salaries in one cycle
- EMI schedule, including the last instalment and an extra payment
- Parser samples for each bank and UPI app: debit, credit, refund, failed, collect request, OTP, autopay reminder, offer and fake SMS. Start with clearly marked made-up samples, then replace them with my masked real ones
- The same payment arriving as an app notification and an SMS is counted once
- Editing, splitting, refunding or deleting a transaction updates every screen
- Map and river totals equal database totals
- AI replies that are malformed, slow or contain a wrong number
