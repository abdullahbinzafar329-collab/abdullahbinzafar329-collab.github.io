# Screenshot Capture Checklist

**Why this exists:** the website and Play listing must use genuine screenshots from the released Android app. The repository contains no interface screenshots, and this project did not fabricate any. This checklist tells the developer exactly what to capture and how to keep the images safe.

**Current status:** no genuine app screenshots captured. The website gallery shows the app’s real built-in background artwork instead.

---

## 1. Before capturing

- Install the **release or signed test build**, not a debug build with developer overlays.
- Use a clean device with no personal notifications visible.
- Create a demonstration profile with invented data:
  - name: “Demo”
  - tasks: “Review quarterly plan”, “Call the dentist”, “Buy groceries”
  - expenses: small round amounts, clearly not real
  - ledger books: “Household”, “Travel”
  - KHAPA: a demo monthly budget
  - habits: “Walk 20 minutes”, “Read 10 pages”
  - no real phone numbers, emails, account numbers, calendar entries, journal text or photos of people.
- Turn on **Do Not Disturb** or hide notification content.
- Set a clean status bar (time, Wi-Fi, battery only; no personal notifications).
- Set the app language to English for the primary set, and optionally repeat key screens in Urdu.
- Set the device to a common resolution (e.g., 1080×2400 or 1440×3120) and capture at the highest native resolution.
- Use the app’s screenshot function or Android’s built-in screenshot; do not composite a fake device frame around a mockup.

---

## 2. Required screens (phone)

Capture at least these, in each of the three main profiles where the screen is meaningfully different:

| # | Screen | What to show | Profile(s) |
|---|---|---|---|
| 1 | Dashboard | Daily summary, prayer/habit progress, agenda cards | Classic, Modern Minimal, Premium Glass |
| 2 | Calendar / agenda | A day with demo tasks and a countdown | Classic, Premium Glass |
| 3 | Tasks | A few tasks, one completed, subtasks visible | Classic |
| 4 | Habits | Daily habit and quantity habit progress | Classic |
| 5 | Daily Expenses | A small list and a period summary | Classic, Premium Glass |
| 6 | Ledger | Two books and a transfer | Classic |
| 7 | KHAPA | Budget with remaining/over-budget view | Classic |
| 8 | Namaz / prayer | Prayer times and completion tracking | Premium Glass |
| 9 | Qibla | Finder screen, no real location label if it reveals a home address | Classic |
| 10 | Quran | Reader with a bookmark/annotation (use a public-domain demo page) | Premium Glass |
| 11 | Religious library | Ayat/Dua cards with source labels | Premium Glass |
| 12 | Interface profile selector | All six profile names visible | Any |
| 13 | Theme customization | Presets and custom colours | Any |
| 14 | Widgets | Home screen showing 2–3 native widgets with demo data | Classic / Glass |
| 15 | Wallpaper Studio | A design preview, no personal photo | Glass |
| 16 | Settings / Google integration | The optional Google section, with no real account email visible (use a demo account or blur it) | Classic |

Optional: Memories, Focus & Mood, Countdown, Notes, Scheduled Messages, Local API settings (with no token visible).

---

## 3. Play Store sizes

Google Play accepts screenshots with a side between 320 px and 3,840 px, in 16:9 or 9:16 orientation. Provide:

- **Phone:** 2–8 screenshots, portrait, 1080×1920 or 1080×2400.
- **7-inch tablet:** optional, 2–8, e.g. 1200×1920 or 1920×1200.
- **10-inch tablet:** optional, 2–8, e.g. 1600×2560 or 2560×1600.
- **Feature graphic:** 1024×500 (already prepared).
- **App icon:** 512×512 (already prepared).

Do not stretch screenshots or add fake status bars, ratings, awards or Google Play badges.

---

## 4. Website gallery use

When genuine screenshots exist:

1. Place them under `assets/img/screenshots/` with descriptive names (`dashboard-premium-glass.png`, etc.).
2. Use WebP or optimized PNG, target under 300 KB each.
3. Add them to `content/en/gallery.html` and `content/ur/gallery.html` with meaningful `alt` text.
4. Keep the existing artwork gallery; label screenshots as screenshots and artwork as artwork.
5. Do not add screenshots that show real user data, even blurred; use demo data from the start.
6. Update the prose that currently says screenshots will be added.

---

## 5. Privacy checklist

- [ ] No real email address, phone number or contact name.
- [ ] No real bank, card, account or transaction data.
- [ ] No real calendar entries or location.
- [ ] No passwords, API tokens, QR codes or recovery codes.
- [ ] No personal photos or journal text.
- [ ] No notification content from other apps.
- [ ] No Google account avatar that identifies a real person.
- [ ] No debug build watermark or “DEBUG” badge.

If a screenshot accidentally contains personal data, delete it and recapture; do not attempt to paint over it and publish.

---

## 6. Naming and storage

Suggested naming:

```text
dashboard-classic.png
dashboard-minimal.png
dashboard-glass.png
calendar-glass.png
expenses-classic.png
ledger-classic.png
khapa-classic.png
prayer-glass.png
quran-glass.png
profiles.png
widgets-home.png
settings-google.png
```

Store originals outside the public repository. Only publish the final, sanitized, optimized exports.
