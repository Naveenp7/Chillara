<div align="center">

<img src="docs/readme/banner.webp" width="100%" alt="Chillara. Every rupee feeds somebody. A phone shows a floating island full of small clay creatures, with more of them standing on a beach.">

<br><br>

<a href="https://github.com/Naveenp7/Chillara/releases/latest/download/Chillara.apk"><img src="docs/readme/download.webp" width="380" alt="Download the app: APK for Android 11 or newer, 78 MB"></a>

[How to install](#install) · [Privacy](#your-money-stays-yours) · [All releases](https://github.com/Naveenp7/Chillara/releases) · [Build it](#build-it-yourself)

</div>

<br>

**Chillara** is Malayalam for loose change. It is an Android money tracker without the spreadsheet: spend on lunch and Biri the clay pot gets fed, fill the tank and Theepori the fire gecko gets a snack. By the end of the month you know where your money went, because you know who ate it.

No account. No ads. No server. It works with the internet switched off.

<br>

<img src="docs/readme/throw.webp" width="100%" alt="Type it. Throw it. Done. Flick the coins at a creature and the expense is saved.">

<br><br>

<table>
<tr>
<td width="50%" align="center"><img src="docs/readme/clip-throw.webp" width="300" alt="Animation: 240 rupees typed, the coins thrown into Biri the pot, and today's safe amount going down"></td>
<td width="50%" align="center"><img src="docs/readme/clip-days.webp" width="300" alt="Animation: the island shrinks into a week of islands, then a month, then lands on one day"></td>
</tr>
<tr>
<td align="center"><b>Lunch, logged.</b><br>The coins land and today's safe amount moves.</td>
<td align="center"><b>Today, this week, the month.</b><br>One world, seen from further away.</td>
</tr>
</table>

<br>

<img src="docs/readme/cast.webp" width="100%" alt="The fourteen creatures and what they eat: Biri food, Chaya tea and snacks, Thenga groceries, Autto travel, Theepori fuel, Chakram vehicle, Kavar shopping, Minnu bills, Loopy subscriptions, Thulasi health, Popo fun, Aana family, Nidhi savings, Mystery not sure yet">

Nobody here starves, dies or tells you off. Miss a day and nothing is lost. Spend too much and they get round and sleepy.

<br>

<img src="docs/readme/days.webp" width="100%" alt="Every day is an island. The week and month views.">

<br><br>

<img src="docs/readme/where.webp" width="100%" alt="See where it all went. The raised map of Kerala and the salary river.">

<br><br>

<img src="docs/readme/buy.webp" width="100%" alt="Can I buy this? The price check and the garage.">

<br><br>

<img src="docs/readme/friends.webp" width="100%" alt="Friends who owe you sail back. Three boats, one for each friend.">

<br><br>

<img src="docs/readme/know.webp" width="100%" alt="They keep a diary about you. A creature close up, and its weekly diary.">

<br>

## UPI payments log themselves

<img src="docs/readme/upi.webp" width="100%" alt="You pay as usual, an egg arrives, you hand it to a creature">

If you allow it, Chillara notices payment notifications and bank messages on the phone and turns each one into an egg. The same payment arriving as an app notification *and* an SMS is counted once. Give a shop to a creature and next time it knows.

It is off until you turn it on. Everything else works without it.

## And also

- **Safe today**: what you can spend today without touching bills, EMIs or savings
- **EMIs and salary on their own**: set them once and each is recorded on its day. If the bank message turns up too, it still counts once
- **Garage**: your vehicle fills in as you pay the EMI, with the real interest shown to the paisa
- **Voice, bill photos and "Ask Chillu"**: speech and bills work without AI; add your own Gemini key for more
- **Home screen widgets**, a quick tile, shortcuts and gentle reminders
- **The Den**: a daily quiz from your own spending, two small games and a monthly movie you can save
- **App lock** and one encrypted **backup** file that only your password opens

## Your money stays yours

| | |
|---|---|
| **Where data lives** | In an encrypted database on your phone. There is no Chillara server. |
| **Internet** | Chillara itself goes online only for Google's Gemini, and only after you add your own key. Without a key, voice entry uses your phone's own speech service, which may go online. |
| **What Gemini can see** | The question or bill you give it and the few totals needed. Never raw bank messages, account digits or UPI IDs. |
| **Moving money** | It can't. It never asks for a UPI PIN, card number, OTP or bank login. |
| **Bank messages** | Read on the phone. Anything that isn't a payment is dropped at once and never stored. |
| **Tracking** | No ads, no analytics. |

Every amount on screen is worked out by tested code from what you logged. AI may put a number into words, but never make one up.

## Install

You need **Android 11 or newer** on a 64-bit phone.

1. **[Download Chillara.apk](https://github.com/Naveenp7/Chillara/releases/latest/download/Chillara.apk)** on your phone and open it.
2. Android asks whether your browser may install apps. Allow it for this one time.
3. Say hello to Chillu. You can type a salary or skip it.

**If Play Protect blocks it:** in India, Google blocks apps from outside the Play Store that can read SMS or notifications, whoever made them. Chillara asks for these for its optional UPI feature. Please leave Play Protect on. You can install from a computer instead, with USB debugging on:

```
adb install Chillara.apk
```

Curious before you commit? **Settings → Demo mode** fills the island with made-up money, kept apart from yours. Every picture on this page was taken that way.

## Build it yourself

Flutter 3.47 or newer and the Android SDK.

```
git clone https://github.com/Naveenp7/Chillara.git
cd Chillara
flutter pub get
flutter run
```

Android needs a signing key. Make one with `keytool`, then create `android/key.properties` (git ignores it):

```
storeFile=C:/path/to/your.jks
storePassword=...
keyAlias=...
```

| Folder | What's in it |
|---|---|
| `lib/engine` | The money maths, in whole paise, free of any screen |
| `lib/features` | One folder for each place in the app |
| `android/.../capture` | The UPI reader, in Kotlin |
| `assets/patterns/upi.json` | Bank message patterns. Add your bank here, no code needed |
| `tools/blender` | Python scripts that model, light and render every creature |

```
flutter test
bash tools/kotlin_tests.sh
```

## Good to know

- This is an early version, made for one person in Kerala and shared because it is fun. The map knows India's states and Kerala's districts.
- Bank patterns were tested with made-up messages. If yours isn't recognised, **Settings → UPI capture → Improve parser** hides your details and gives you a sample to share.
- Keep a backup. Without your password nobody can open it, and that includes me.

## Credits

Creatures, icon and sounds were made for this app. Map outlines come from the [DataMeet India community](https://github.com/datameet/maps) (CC BY 4.0 and CC BY 2.5 India), simplified. Type is Baloo Chettan 2, Manrope and Noto Sans Malayalam (SIL OFL 1.1). Details in [CREDITS](assets/CREDITS.md).
