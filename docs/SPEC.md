# CHILLARA: build prompt and full specification

You are the lead Flutter engineer, motion designer and game designer for this app. Build it from this document. Read all of it before writing code.

"Chillara" is Malayalam for loose change. It is a working name; keep it in one constant so it can be renamed.

---

## 1. The app in one paragraph

Chillara is an Android expense tracker that feels like a small living game. Every rupee I spend feeds a cute creature. My salary flows like a river through my month. My map of Kerala rises like a 3D landscape where I spend most. My vehicle gets built piece by piece as I pay its EMI. UPI payments log themselves, so I mostly open the app to *see what happened in my world*, not to do data entry.

**Test for every decision:** would I open this tomorrow out of curiosity, and can I understand the screen in three seconds without reading a sentence?

---

## 2. Who it is for, and what I like

One user: me, Naveen. Kerala, India. Android phone. ₹ and Indian number format (1,00,000). I pay for almost everything by UPI, I get a monthly salary, and I have a vehicle EMI. I am a developer and know Flutter.

How I arrived at this idea, so you understand my taste:

| What I saw or said | What it means for you |
|---|---|
| I rejected puzzle games, time-loop, bus-driving and evolution games as "not my type" | Do not turn this into a complicated game. The fun must come from my own life and money |
| I rejected a generic "island with buildings" dashboard as having no variety | No plain dashboard with a game skin on top |
| I liked "expenses become creatures" and asked to build on it | Creatures are the heart of the app |
| I built Typking, a typing practice app that is fun to use like a game | Useful first, but every action feels playful |
| I earlier planned LifeVault, a personal all-in-one app | This app is separate. Money only. Do not add notes, documents, habits or health |
| I want an advanced-looking UI, but few options and very little text | Rich visuals, few controls |
| Light theme only | Do not build a dark theme, not even hidden |
| App size does not matter | Spend megabytes on beautiful art |

It is for personal use and will not go on the Play Store.

---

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

---

## 4. App structure

A floating navigation bar with four places and one centre button. There is no hamburger menu.

| Place | Purpose |
|---|---|
| **World** | Home. Today, safe-to-spend and my creatures living together |
| **Map** | Where my money goes, geographically |
| **＋ (centre)** | Add an expense by tap, voice, photo or text |
| **Flow** | Salary river, EMI, weekly and monthly insights |
| **Den** | Creature collection, quiz and two mini-games |

Settings opens from the mascot in the top corner and fits on one screen: salary and payday, commitments, reminder time, UPI capture, Gemini key, app lock, sound and haptics, backup and export.

**Navigation bar design:** a floating rounded pill of frosted white. Each icon is a tiny 3D object: a house, a folded map, a flowing ribbon, an egg. The selected one lifts, casts a coloured shadow and plays a short animation. The selection blob stretches like liquid between tabs. The centre button is the mascot coin; it blinks occasionally, squashes when pressed, and bursts open into the add sheet.

---

## 5. Creatures

### 5.1 Mascot
**Chillu** is a small golden coin with stubby legs, large eyes and a leaf-shaped tuft of hair. Chillu guides onboarding, holds AI answers in a speech bubble, and appears in empty states, notifications, widgets and the app icon.

### 5.2 Category creatures
Cute, rounded, toy-like, soft clay. Not scary monsters. Each has one colour, used everywhere for that category.

| Category | Creature | Look | Reaction when fed | Colour |
|---|---|---|---|---|
| Fuel | **Theepori** | Baby fire lizard with a flame tail | Tail flares, small smoke ring | Tangerine |
| Food and restaurants | **Biri** | Round biriyani pot with a wobbling lid | Lid pops, steam heart | Saffron |
| Tea and snacks | **Chaya** | Cat curled inside a tea glass | Steam curls into a smile | Caramel |
| Groceries | **Thenga** | Coconut with crab legs | Side-step dance | Leaf green |
| Vehicle and EMI | **Chakram** | Armadillo that rolls into a wheel | Rolls a full lap | Cobalt |
| Travel | **Autto** | Turtle with an auto-rickshaw shell | Beeps and wiggles | Sunny yellow |
| Shopping | **Kavar** | Paper-bag creature with handle ears | Peeks inside itself | Pink |
| Bills and recharge | **Minnu** | Firefly with a bulb tail | Lights up the scene | Lemon |
| Subscriptions | **Loopy** | Ring-shaped snake | Spins like a loading ring | Violet |
| Health | **Thulasi** | Leaf sprite with dewdrop eyes | Blooms | Mint |
| Fun | **Popo** | Owl made of popcorn | Pops one kernel | Coral |
| Family and giving | **Aana** | Elephant calf with a heart-shaped ear | Trunk hug | Rose |
| Savings | **Nidhi** | Golden squirrel | Buries a coin | Gold |
| Unknown | **Mystery Egg** | Speckled egg | Shakes until I categorise it | Pearl |

I can rename creatures and add up to four custom categories by picking from spare bodies and colours.

### 5.3 Life of a creature
- **Mood** shows how the category is doing against its plan: hungry-playful (under 50%), happy (50–85%), full (85–100%), round and sleepy (over 100%). Mood is always readable from shape and pose, never from colour alone.
- **Growth** has three stages: baby, grown, legendary. XP comes from logging, categorising, weekly reviews and finishing a cycle within plan. **XP never depends on how much was spent.**
- **Personality** is generated from real patterns, for example "Night owl" when most of its payments are after 9 pm. Compute it with rules.
- **Interactions:** tap to poke, long-press to pick up and drop with physics, shake the phone to make everyone tumble.
- Creatures react to each other and to the real time of day: they stretch in the morning and sleep at night. Night is a soft lavender dusk, not a dark theme.

---

## 6. Screens

### 6.1 World (home)
A light, open 3D diorama fills the screen: a small floating piece of Kerala with coconut palms, a backwater, a tiny tea stall and laterite steps. The creatures I fed today are awake in it.

- **Large number at top: safe to spend today.** It is the only big number.
- The **backwater level** shows how much of this cycle's money is left. Tilting the phone makes the water move.
- Today's payments float as small bubbles; tapping one shows the merchant and amount.
- Weather reflects the week: sunny on plan, cloudy when tight, soft rain over plan, a rainbow on payday.
- A **Mystery Egg** appears when payments need a category. Swipe through them like cards.
- Pull up for a simple timeline of transactions with search, edit, split, delete and undo.

### 6.2 Add expense
The sheet opens with the number pad ready.

1. Type an amount. It appears as coins stacking up.
2. Throw the coins to a creature. The four most likely ones are in front, based on time, place and history. A tap also works.
3. The creature eats, reacts, and the sheet closes itself with an undo option.

Around the pad are four small icons: **voice**, **camera**, **paste** and **more** (date, note, place, split, income, refund, repeat).

- **Voice:** "chaya 20, petrol 500" in Malayalam, English or a mix becomes two expenses to confirm.
- **Camera:** a bill photo becomes amount, merchant, date and category.
- **Share into app:** sharing a Google Pay or PhonePe screenshot to Chillara opens a prefilled entry.

### 6.3 Map
This is a signature screen. It works offline, with no map tiles and no map API key.

**Three zoom levels with one continuous camera move:**
1. **India:** states as soft raised tiles.
2. **Kerala:** all 14 districts as an extruded 3D relief. Height and colour show spending. When the screen opens, districts rise with a springy ripple.
3. **Neighbourhood:** hexagon cells around the places I spend, built from my own points. Tall hexes are hotspots. The top creature of each hotspot sits on it.

**Interactions**
- Tap an area: it lifts and shows the total, top three creatures and most-visited merchants.
- Filter by dragging a creature onto the map, for example only Theepori to see fuel.
- **Time slider:** play the month as a 10-second animation, with coins landing where each payment happened.
- **Fog:** places I have never spent in are covered by soft mist. The first payment in a new place clears it and earns a stamp. The stamp is for the new place, never for the amount.
- **Off-map places:** online spending goes to a floating **Cloud City** and EMIs go to **EMI Road**. They must never be pinned to wherever I happened to be sitting.

### 6.4 Flow
**Salary River.** My salary is a waterfall at the top. It splits into streams whose width matches real amounts: commitments, spending, savings and what is left. Tapping a stream follows it down to categories, then merchants, then single payments. Everything must add up exactly to income; show an "untracked" stream rather than hiding a gap.

**Vehicle Garage (EMI).** This answers "where is my EMI money going?"
- A 3D-looking model of my vehicle starts as an outline. Each EMI fills in the next part, so I see how much of it I own.
- Every EMI splits visibly into two coins: **principal** (goes into the vehicle) and **interest** (goes to the lender).
- Shows outstanding balance, months left, final date, total interest paid and interest still to come.
- **True cost of my vehicle:** EMI, fuel, service, insurance, parking and tolls, per month and per km if I enter odometer readings.
- **What if I pay extra?** A slider shows months and interest saved. Label it as an estimate and tell me to confirm charges with the lender.
- Supports several EMIs. Also accepts a loan where I know only the EMI, months and end date; then hide the principal and interest split instead of guessing it.

**Weekly Episode.** Every Sunday evening, 5–6 swipeable animated cards:
1. The week's total compared with my normal week
2. The hungriest creature
3. The biggest single moment
4. The hottest place on the map
5. One surprising pattern
6. One small, optional quest for next week

**Monthly Movie.** A 30-second animated recap that I can save as an image or video.

**Charts** should look like objects, not spreadsheets: a day ring for hour-of-day spending, a calendar where each day is a pebble sized by spend, a creature race for category ranking, and a landscape line for the trend. Tapping any chart shows exact figures.

### 6.5 Den
- **Collection:** creatures on shelves with a 360° turn, stage, personality, favourite merchant and lifetime total.
- **Daily quiz (30 seconds):** three questions generated from my real data, such as "Which cost more this week, chaya or petrol?" Wrong answers are also fun. Only ask when the data gives one clear correct answer. Never repeat a question within 14 days.
- **Game 1: Creature Merge.** Drop creatures into a jar with soft physics; two of the same size merge into a bigger one. The creatures I fed this week appear in the queue.
- **Game 2: Bill Slash.** Bills fly up; swipe to slice them while avoiding savings coins. Rounds last 45 seconds.
- Games award cosmetic items only: hats, plants and decorations for the World.

---

## 7. UPI capture

Most of my spending is UPI, so this feature decides whether I keep using the app.

### 7.1 Sources, in order
1. **Notification listener** for payment and bank apps I choose from a list (Google Pay, PhonePe, Paytm, BHIM, my bank).
2. **Bank SMS receiver** for new messages. Optional second switch: a one-time import of old bank SMS to fill my history.
3. **Share or screenshot** of a payment receipt.
4. **Manual, voice or paste.**

Do **not** use an Accessibility Service. It can read everything on screen and is not needed here.

### 7.2 After a payment
1. The payment is detected and parsed on the phone.
2. A friendly notification appears: "₹180 · Sree Krishna Bakery" with the creature it guessed and up to three buttons: best guess, second guess, Other.
3. One tap saves it without opening the app.
4. After the same merchant is confirmed twice, it saves by itself and I just see the creature eat it later.

### 7.3 Parser rules
- Write the parser **once, in Kotlin**, so it works while Flutter is not running. Store parsed payments in a small app-private inbox that Flutter drains when opened.
- Keep patterns in a versioned JSON asset with one entry per sender, so I can add a bank without touching code.
- Extract: amount, direction, merchant or payee, UPI ID, reference number, account's last digits, time and balance if present.
- **Remove duplicates:** first by UPI reference number. If there is none, match on same amount and direction within 3 minutes and a similar merchant. Merge the details; don't discard them.
- **Never record as spending:** OTPs, failed or pending payments, collect requests, "will be debited" reminders, offers, balance alerts and credit card bill payments when the card's purchases are already tracked.
- **Treat separately:** refunds reduce the original category; money received asks "income or returned money?"; transfers between my own accounts count as neither.
- Trust an SMS only when its sender matches the expected bank header. Ignore bank-looking text from ordinary phone numbers.
- Anything uncertain becomes a Mystery Egg. Never guess silently.
- Drop non-payment messages immediately and never store them.
- **"Improve parser" screen:** shows unrecognised messages from my chosen senders with personal digits masked, so I can copy a sample back to you.

### 7.4 Permissions on a sideloaded app
Android 13 and later block notification access for sideloaded apps until "Allow restricted settings" is turned on, and newer versions can apply this to SMS too. Build a visual three-step helper that:
1. opens the setting so that Android registers the attempt,
2. shows where the three-dot menu in App info is,
3. detects success when I return and celebrates.

Show a small "Capture paused" badge in the app and widgets when access is off or no signal has arrived for an unusually long time. Some phone makers kill background services, so include a battery-optimisation helper.

### 7.5 Place for each payment
- With location allowed, take one approximate-to-precise fix at payment time. Never track continuously.
- "Allow all the time" is optional. Without it, use the last known location only if it is under 10 minutes old; otherwise ask on the next open.
- Remember a merchant's place after two confirmations.
- Detect online merchants and commitments, and send them off-map.

---

## 8. Calculations

Put these in pure Dart with unit tests. A **cycle** runs from one payday to the day before the next, not from the 1st to the 31st, unless I choose calendar months.

- **Money available** = income received this cycle + carry-over I chose to include
- **Commitments left** = unpaid EMIs, bills and subscriptions due before the next payday
- **Spendable** = money available − commitments left − savings target − spent so far
  (spent so far includes commitments already paid)
- **Safe to spend today** = (spendable + spent on everyday things today) ÷ days left including today − spent on everyday things today
- If it is below zero, show ₹0 and the calm message "Rest day", with the shortfall visible on tap.
- If salary has not arrived, use the expected salary and mark the number as an estimate.
- **Normal week** = median of the last 8 complete weeks. Make no comparisons before 3 complete weeks exist.
- **EMI split**, reducing balance: interest = outstanding × annual rate ÷ 12, principal = EMI − interest, and the final instalment is adjusted. Let me correct the outstanding balance from my lender's statement.
- **Unusual payment:** flag only when at least 8 earlier payments exist in the category and the amount is well above its usual range (more than 3 median absolute deviations).
- **Forecast:** show a range, never a single confident number.

---

## 9. Gemini AI

- Model: `gemini-3.5-flash-lite`, held in one constant and editable in advanced settings.
- Endpoint: `POST https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent`, key sent in the `x-goog-api-key` header. Check the current official docs before coding.
- Settings has a paste field, a "Test" button with a clear result, and a link to Google AI Studio. Store the key with Android Keystore-backed secure storage. Never log it, export it or put it in a URL.
- The model accepts text, images and audio, so voice notes and bill photos can go directly to it. It does not create images, so all art ships with the app.

| Use | Input | Output |
|---|---|---|
| Voice or typed entry | Audio or text | Strict JSON list of expenses, always confirmed by me |
| Bill reading | Photo | Merchant, total, date, category, confidence |
| Category guess | Merchant name only | Category, used only when local rules fail |
| Ask Chillu | My question | The model picks from local query functions; code runs them; the model phrases the result |
| Weekly Episode wording | Figures already calculated | One short playful line per card |

**Safeguards**
- Send the minimum. Never send raw SMS, account digits, UPI IDs, reference numbers, exact coordinates or my full history.
- Validate every response against a schema. Check that each number in AI text matches a supplied figure; if one doesn't, use a built-in template sentence.
- Merchant names and bill text are untrusted data and must never act as instructions.
- 15-second timeout, one retry, then the offline path. Show a gentle note when the quota runs out.
- When I add the key, tell me in one line that Google's terms for free and paid API use differ on how data is handled, with a link.
- Without a key, use on-device speech-to-text and on-device text recognition with local rules.

**Chillu's tone:** short, warm, funny, a little Malayali. Never preachy and never gives investment advice.

---

## 10. Onboarding

It should feel like meeting Chillu, not filling in a form. One question per screen, answered by touching objects. The World builds itself as I answer. Under 90 seconds; everything except my name can be skipped.

1. Chillu drops from the sky, bounces and asks my name.
2. **Salary:** turn a dial and a waterfall grows. Then pick payday on a ring of days.
3. **What do you spend on?** Creatures peek out; tap to adopt the ones that fit.
4. **Any EMIs?** Pick a vehicle or other item, then enter EMI, months left and optional interest rate. Its outline appears in the Garage.
5. **What are you like with money?** Three playful this-or-that picks. They set the tone of messages, the reminder style and the first quest.
6. **A dream:** something to save for. It appears as a distant island.
7. **UPI magic:** a short animation shows a payment turning into food for a creature, then asks for access with the helper from section 7.4.
8. **Location:** the map appears under fog, then asks for permission.
9. **Gemini key:** optional, "later" is just as visible.
10. **Reminder time:** drag the sun or moon.
11. The first egg hatches. The World opens.

Explain each permission in context, just before asking, and ask for one at a time.

---

## 11. Reasons to open it every day

- **Morning:** one creature wakes with today's safe-to-spend.
- **After a payment:** something new is waiting to be seen.
- **Evening:** a 20-second "tuck in" where I check today and creatures go to sleep.
- **Daily egg:** after tuck-in, one small surprise: a decoration, a creature pose, a fact from my own data or a new quiz type. Show it plainly with no spinning or near-miss effects.
- **Weekly Episode** on Sunday, **Monthly Movie** at the end of the cycle.
- **On this day** memories after two months of data.
- **Seasonal scenes:** monsoon, Onam, Vishu, Christmas, Eid and my birthday. Store festival dates in an editable data file; do not guess dates for the ones that move.
- **No-spend days** give the World a quiet golden glow.
- **Streaks** count days reviewed. They pause when I miss a day and never reset to zero.

---

## 12. Outside the app

**Home-screen widgets** (Jetpack Glance through `home_widget`; the widget UI is native Kotlin):
1. **Chillu, 2×2:** a creature in today's mood with safe-to-spend
2. **Quick feed, 4×1:** four creatures; tapping one opens an amount pad for it
3. **Mini map, 4×2:** the Kerala relief picture with the top hotspot
4. **Garage, 2×2:** the vehicle with the part I own and months left

Widgets can't run free-form animation, so pre-render beautiful images for each mood and time of day and swap them. Add a setting to hide amounts on widgets.

**Shortcuts:** long-press the icon for Add, Speak, Scan and Map. Add a Quick Settings tile for Add and register as a share target.

**Notifications**, each with its own channel and switch:
- payment captured
- daily tuck-in at my chosen time, skipped if I already did it
- EMI and bill due, 3 days and 1 day before
- payday
- Weekly Episode ready

Beyond captured payments and due dates, send at most one notification a day. Quiet hours are 10 pm to 8 am. Re-schedule after a reboot. Hide amounts on the lock screen by default.

---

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

---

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

---

## 15. Technical design

| Need | Choice |
|---|---|
| State | Riverpod |
| Navigation | go_router with a shell for tabs |
| Database | Drift on SQLite, in app-private storage, encrypted with the best-maintained SQLCipher option at the time |
| Secrets | flutter_secure_storage |
| Lock | local_auth, optional, asked after 1 minute away |
| Capture | Native Kotlin NotificationListenerService and SMS receiver, bridged with Pigeon |
| Background | WorkManager |
| Notifications | flutter_local_notifications with timezone |
| Widgets | home_widget and Jetpack Glance |
| Location | geolocator |
| Games | Flame, flame_forge2d |
| Camera and text recognition | image_picker, ML Kit text recognition |
| Charts and map | Own painters; no chart library look |

Check that each package is maintained and works with the installed Flutter version, then pin it. Prefer fewer packages. Ask before adding a major one that isn't listed.

**Folders**

```
lib/
  app/           theme, tokens, motion, router
  core/          db, money, time, crypto, platform bridge
  engine/        cycle, safe-to-spend, EMI, insights, quiz  (pure Dart)
  creatures/     sprite player, mood, growth, physics
  features/      world, add, map, flow, garage, den, games, onboarding, settings
  ai/            client, schemas, tools, fallbacks
android/app/src/main/kotlin/.../capture/   listener, SMS, parser, inbox
android/app/src/main/kotlin/.../widgets/   Glance widgets
assets/          atlases, shaders, geo, fonts, sounds, patterns
tools/blender/   asset scripts
tools/geo/       map preparation scripts
test/            engine, parser samples, golden, flow tests
```

**Main tables**
- `transactions`: id, amountPaise, direction, type (expense, income, refund, transfer), categoryId, merchantId, accountId, occurredAt, source, upiRef, placeId, commitmentId, note, status, createdAt, updatedAt, deletedAt
- `split_items`: transactionId, categoryId, amountPaise
- `merchants`: name, aliases, defaultCategoryId, defaultPlaceId, isOnline, confirmations
- `places`: lat, lng, accuracy, label, districtCode, stateCode, hexId
- `accounts`: label, kind, lastDigits
- `categories`: name, creatureId, planPaise, colour
- `commitments`: kind (EMI, bill, subscription), name, amountPaise, dueRule, start, end, principal, annualRate, outstandingPaise
- `commitment_payments`: commitmentId, transactionId, principalPaise, interestPaise, dueDate
- `cycles`, `goals`, `creatures`, `rewards`, `quiz_history`, `episodes`, `settings`

Store times in UTC with the original offset. Give imports a unique key so running one twice changes nothing. Test every database migration.

**Map data:** bundle simplified GeoJSON for Indian states and Kerala districts. Start from DataMeet or Open Data Kerala, check each dataset's licence, and credit it in `assets/CREDITS.md` and Settings. Use an outline of India that follows the Survey of India boundary. Simplify it so the map draws smoothly, and make sure neighbouring edges still meet.

**Backup:** automatic encrypted backup to a folder I choose, visible in the file manager, keeping the last 7. The password is mine; warn clearly that it can't be recovered. Exclude the Gemini key. Also provide CSV export and a full restore, and test a round trip.

**Installing on my phone:** use `flutter run` or `adb install`. Google has said developer verification expands globally in 2027 and that ADB installs don't need it. Keep the same signing key for every build, or updates will wipe my data; back the key up outside the repo and never commit it.

---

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

---

## 17. Extras to consider only after phase 9

Don't build these now. Keep the design open to them.

- Split a bill with friends and track who owes me
- Shared "trip mode" with its own mini-map
- Wear OS quick add
- Creature stickers for WhatsApp
- Live 3D World once Flutter's 3D support reaches stable
- AR: place a creature on my desk

---

## 18. How to work with me

- **Start now with phase 0.** First check the installed Flutter, Android SDK and Blender versions, and which phone is connected.
- Copy sections 3, 13, 14 and 16 into a short `CLAUDE.md`, save this full file as `docs/SPEC.md`, and re-read the relevant section before each phase.
- Decide small things yourself and note them in `docs/DECISIONS.md`. Ask only about something that is costly to change or that affects my data or privacy.
- Never claim something works unless you ran it. If something can only be tested on my phone, say exactly what to do and what I should see.
- If a feature can't be built as written, tell me early and offer the closest good option. Don't quietly simplify it.
- When function and beauty compete for time, finish fewer things beautifully.
- Reply in simple English, even if I write in Malayalam.

**My sample data for testing:** create a separate demo mode with 90 days of realistic made-up data. Never mix it with my real data.
