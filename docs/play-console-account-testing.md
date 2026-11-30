# Google Play Console Account and Testing Guide

**Status:** informational. No Play Console account was created, no fee was paid, and no testers were fabricated.

---

## 1. Account registration

1. Go to https://play.google.com/console and sign in with the Google account that should own the app.
2. Choose **Individual** developer account (the app is by an individual, not a registered company).
3. Pay Google’s one-time developer registration fee. The published fee has been **US$25**, but check the live checkout page; Google may change it and local taxes may apply.
4. Complete identity verification:
   - legal name;
   - address;
   - contact email and phone;
   - government ID or other documents requested by Google;
   - developer public details.
5. Complete any device/phone verification Play Console requires.
6. Accept the Developer Distribution Agreement and Play policies.

Do not use a company name, office address or registration number that does not exist. The public developer name may be a personal name or a studio name; it must be accurate.

---

## 2. Create the app

1. **All apps → Create app**.
2. Default language: **English (United States)** or English (United Kingdom); add Urdu as a second listing language.
3. App name: **Biyas Planner**.
4. App or game: **App**.
5. Free or paid: **Free**.
6. Accept the declarations.
7. Set the package name when prompted. It must be `com.techaccuracy.biyasplanner`; a package name cannot be changed after the first upload.

---

## 3. Store setup before testing

Complete these in **Grow → Store presence → Main store listing** and **Policy → App content**:

- app name, short description, full description (see `play-store-listing.md`);
- app icon, feature graphic, screenshots (see `screenshot-checklist.md`);
- category: **Productivity**;
- contact email and website;
- privacy policy URL: `https://abdullahbinzafar329-collab.github.io/privacy.html`;
- ads declaration: **No ads** (current build);
- content rating questionnaire;
- target audience: **13+**, not child-directed;
- Data Safety;
- app access instructions;
- government/financial/health/news declarations;
- permission declarations (exact alarms, full-screen intent, foreground services).

---

## 4. Testing tracks

### Internal testing

- Up to 100 testers by email.
- Fast rollout; no Google review for the first internal release in most cases.
- Use it to verify the signed AAB, crash-free startup, permissions and Play integrity.
- Testers install from the Play link, not from a shared APK.

### Closed testing

- Create a closed track and a tester list.
- New personal developer accounts created on or after **13 November 2023** must have **at least 12 testers opted in continuously for 14 days** before production access is considered.
- Testers must actually opt in and remain opted in. If the count falls below 12, the 14-day period restarts once the count is restored.
- Do not fabricate testers, use purchased installs or automate opt-ins.

### Production

- Production access is locked for new personal accounts until the closed-test requirement and Google’s production-access review are complete.
- After the 14-day test, apply for production access in Play Console, answer the questions about the test, feedback and app readiness, and wait for Google’s decision.
- Production releases are reviewed by Google. Review can take days and can result in rejection or requests for changes.

Source: https://support.google.com/googleplay/android-developer/answer/14151465 (checked 30 November 2026). Requirements vary by account type and creation date; follow the live Play Console instructions.

---

## 5. A legitimate 14-day testing plan

1. Recruit 12–15 real people who will use the app: friends, family, colleagues or a local community. Do not use fake accounts.
2. Share the closed-test opt-in link and confirm each person has joined.
3. Ask each tester to use the app for at least 14 consecutive days and keep it installed.
4. Give them a short feedback form:
   - first-run and lock setup;
   - dashboard, tasks, habits;
   - expense/ledger/KHAPA entry;
   - prayer/Qibla/Quran;
   - theme/profile switching and widgets;
   - backup/restore (with demo data);
   - any crash, permission denial or confusing screen.
5. Fix critical issues, upload new builds to the closed track, and note the fixes.
6. Keep evidence of the tester count, dates, feedback and fixes.
7. Apply for production access only after the 14-day period and after addressing serious feedback.

Do not promise testers payment, ratings or reviews in exchange for installs.

---

## 6. Current status

| Item | Status |
|---|---|
| Play Console account | Not created in this task |
| Registration fee | Not paid |
| Identity verification | Not started |
| App created in Play Console | No |
| Internal testing | No |
| Closed testing / 12 testers | No |
| Production access | No |
| Play review | No |
| Published listing | No |

Do not describe the app as available on Google Play until the listing is approved and public.
