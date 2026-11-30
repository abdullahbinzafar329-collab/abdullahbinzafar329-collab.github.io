# Google Play Store Readiness Audit — Biyas Planner

**Audit date:** 30 November 2026  
**Source inspected:** Android repository, read-only  
**App:** Biyas Planner  
**Package:** `com.techaccuracy.biyasplanner`  
**Version:** 1.4.0 (versionCode 9)  
**Status:** **not release-ready** — several blockers require application-level changes and owner approval

This report documents the current state only. No Android file, workflow, identifier, signing configuration or dependency was modified.

---

## 1. Build and identity

| Item | Current value | Assessment |
|---|---|---|
| Application ID | `com.techaccuracy.biyasplanner` | Stable; use this for the Play listing |
| Source namespace | `com.biyas.planner` | Internal; does not need to match the application ID |
| Version name | `1.4.0` | Must be incremented for each Play release |
| Version code | `9` | Must increase monotonically |
| compileSdk | 35 | Needs review for Android 16 |
| targetSdk | 35 | **Blocker:** from 31 August 2026, new apps and updates must target Android 16 (API 36) |
| minSdk | 26 (Android 8.0) | Acceptable |
| Language | Kotlin / Jetpack Compose | Fine |
| Build output in repo | Debug APK in `dist/` and CI debug APK workflow | Not a Play artifact |
| AAB | No signed AAB produced by the workflows | **Blocker:** Play requires an Android App Bundle for new apps |
| Release signing | `release` uses the checked-in `app/ci-debug.keystore` with a known test password | **Blocker:** not a production upload key; must not be used for Play |

### Target API requirement

Google Play’s target API requirement states that from **31 August 2026**, new apps and app updates must target Android 16 (API level 36), with narrow exceptions for Wear OS, Automotive, TV and XR. This app targets 35. It cannot be submitted as-is on the audit date.

Source: https://developer.android.com/google/play/requirements/target-sdk (checked 30 Nov 2026).

**Required action (needs approval):** raise `compileSdk` and `targetSdk` to 36, update AndroidX/Compose/AGP as needed, test edge-to-edge and behaviour changes on Android 16, rebuild and re-run tests. Do not change the application ID, version code policy or signing configuration as part of that work without a release plan.

---

## 2. Signing and release artifact

Current state:

- `signingConfigs.ciInstall` uses `app/ci-debug.keystore`, alias `biyas-ci`, with a test password committed in the build file.
- Both `debug` and `release` build types use that key.
- `.github/workflows/build-apk.yml` builds and uploads a **debug APK**.
- `.github/workflows/release-apk.yml` builds a **debug APK** and attaches it to a GitHub Release.
- No `bundleRelease` artifact, no Play App Signing registration, no upload-key secrets.

This is suitable for private GitHub test distribution only, not for Google Play.

**Required before Play:**

1. Generate a new upload keystore outside the repository.
2. Store the keystore and passwords in a secure secret store (GitHub Actions secrets or Play Console upload-key flow), never in git.
3. Configure a release signing config that reads secrets from the environment.
4. Build a signed `.aab` (`bundleRelease`).
5. Enrol in **Play App Signing** and upload the first AAB.
6. Keep a secure offline backup of the upload key and Play App Signing recovery material.
7. Increment the version code for every upload.

A proposed workflow is in `docs/release-signing-guide.md`. It is a plan, not an implemented change.

---

## 3. Permissions and platform-sensitive features

The manifest declares:

| Permission | Type | Use in app | Play/Android consideration |
|---|---|---|---|
| `POST_NOTIFICATIONS` | Runtime (Android 13+) | Alarms, reminders, countdowns, messages | Request in context; app has a permission review screen |
| `SCHEDULE_EXACT_ALARM` | Special access | Exact alarms and reminders | Play policy; Android 14+ denies by default. App checks capability and falls back. Declare the core alarm/reminder use in Play Console. |
| `USE_FULL_SCREEN_INTENT` | Special access | Full-screen alarm ringing | Play restricted permission; only for calling/alarm apps. Must declare; review may require the feature to justify it. |
| `RECEIVE_BOOT_COMPLETED` | Normal | Restore schedules after boot | Standard |
| `VIBRATE` | Normal | Alarm/notification vibration | Standard |
| `FOREGROUND_SERVICE` | Normal | Alarm playback; user-started local API | Declare foreground service types and use |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | Normal | Alarm ringing service | FGS type declaration |
| `FOREGROUND_SERVICE_DATA_SYNC` | Normal | Local API session | FGS type declaration; Android 15 time limits apply |
| `READ_CONTACTS` | Dangerous | Pick WhatsApp/email recipients | Sensitive data; Data Safety; consider replacing with the system contact picker to remove the permission |
| `ACCESS_COARSE_LOCATION` | Dangerous | Qibla finder | Prominent in-app rationale; no background location |
| `ACCESS_FINE_LOCATION` | Dangerous | Qibla finder | Consider whether coarse location is sufficient |
| `CAMERA` | Dangerous | Qibla camera preview | In-app rationale; no capture in the current feature |
| `SET_WALLPAPER` | Normal | Wallpaper Studio | Standard |
| `INTERNET` | Normal | Google, Namaz timings, imports, integrations | Standard |

No `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE`, background location, SMS, call log, or accessibility service is declared.

### Full-screen intent and exact alarms

These are the highest-risk Play declarations. The app is a planner with alarms and reminders, which is a plausible eligible use, but Google reviews the actual behaviour. The app already handles denied exact-alarm access by falling back to inexact scheduling. Before submission:

- confirm the full-screen alarm is a core, user-visible alarm function;
- complete the Play Console declaration for exact alarms and full-screen intents;
- test on Android 14/15/16 with the permission denied;
- do not use full-screen intents for promotional or non-alarm purposes.

### Contacts and location

`READ_CONTACTS` is used to build a contact list for scheduled WhatsApp/email messages. This is a broad permission for selecting a recipient. Android’s `ACTION_PICK` contact picker would avoid it. Location is used only for the Qibla bearing; coarse location may be sufficient. These are optional improvements, not yet implemented.

---

## 4. Data safety and privacy

- The app creates **no developer-managed account**.
- No developer server, cloud database or sync service exists.
- No advertising SDK and no analytics SDK are present in the current build.
- Android auto-backup is disabled (`allowBackup="false"`).
- Google Drive backup and Google Calendar sync are optional.
- External API integrations are optional and disabled by default.

Data categories to assess for the Data Safety form: personal info (Google email), financial info, calendar, contacts, location, photos/documents, notes, app activity, device or other IDs. The worksheet is in `docs/data-safety-worksheet.md`; several answers need owner confirmation because Google’s definitions treat optional off-device transfers differently from local processing.

**Deletion gap:** the app does not expose deletion of an individual Google Drive backup. The automatic retention keeps three. This is an application-level blocker for a clean deletion story and is disclosed on the public site.

**Disconnect gap:** `disconnectGoogleAccount()` clears the Drive backup preferences and cancels the backup worker, but it does not cancel the separate calendar-sync worker or clear its stored account/auto-sync flag. The UI also hides the calendar controls once the shared connected-email state is cleared. The website therefore does not claim that the backup disconnect stops calendar sync; it directs users to the calendar switch or Google revocation. A single app-level disconnect action is required for a clean consent story.

**Play account deletion:** the “account deletion” requirement applies to apps that let users create an account. Biyas Planner does not create one. Still, the listing must not imply a developer account, and the app needs clear in-app deletion controls for local data. Local deletion exists; cloud-backup deletion does not yet.

---

## 5. Store listing content

Prepared in `docs/play-store-listing.md` (English and Urdu).

- **Title:** Biyas Planner (12 characters)
- **Category recommendation:** Productivity
- **Short description:** within 80 characters
- **Full description:** within 4,000 characters
- **Website:** https://abdullahbinzafar329-collab.github.io/
- **Privacy Policy:** https://abdullahbinzafar329-collab.github.io/privacy.html
- **Support email:** pending developer configuration
- **Ads:** none currently
- **Pricing:** free; no active purchases

No ratings, download counts, Google affiliation, verification claims or “available now” claims are included.

---

## 6. Graphic assets

| Asset | Status |
|---|---|
| App icon 512×512 | Prepared: `assets/img/icon-512.png` (needs Play-specific export check: 32-bit PNG, ≤1 MB, square) |
| Feature graphic 1024×500 | Prepared: `assets/img/feature-graphic.png` |
| Phone screenshots | **Missing** — must be captured from the actual app |
| 7-inch tablet screenshots | Optional; missing |
| 10-inch tablet screenshots | Optional; missing |
| Promotional video | Optional; not produced |

The current website deliberately does not use generated mockups as app screenshots. A precise capture checklist is in `docs/screenshot-checklist.md`.

---

## 7. Account, testing and production access

These requirements depend on when the Play Console account was created and its account type.

- **Registration fee:** Google Play’s developer registration fee is a one-time payment (currently US$25). It has **not** been paid in this task.
- **Identity verification:** individual developer identity and contact information must be verified in Play Console.
- **Device verification:** Play Console may require a verification device and phone number.
- **New personal accounts:** personal developer accounts created on or after **13 November 2023** must run a closed test with **at least 12 testers opted in continuously for 14 days** before applying for production access. Verify the account’s creation date and current Console instructions.
- **Production access:** after the test, answer Google’s questions about the test, feedback and readiness. Google reviews the request.
- **Testing plan:** recruit 12+ real testers (not fabricated), give them the closed-test link, ask them to use the app for 14 days, collect specific feedback, fix issues, and keep evidence. Do not use fake accounts or automated installs.

Source: https://support.google.com/googleplay/android-developer/answer/14151465 (checked 30 Nov 2026). Requirements can vary; follow the Play Console’s live instructions.

---

## 8. Content rating and target audience

- Complete the IARC content-rating questionnaire in Play Console. The app has no violence, sexual content, gambling, user-to-user communication or public content feeds. It includes religious content, financial record-keeping and optional external imports.
- Recommended target audience: **13+**, not child-directed. Do not select “Designed for Families” unless the app is actually designed and compliant for children.
- The app stores personal financial and religious information; a child-directed classification would be inappropriate.
- Re-check the rating after any future ads or user-generated content.

---

## 9. Policy declarations to complete

- [ ] Privacy Policy URL
- [ ] Ads declaration: “No ads”
- [ ] App access instructions (no login required; optional Google connection)
- [ ] Content rating questionnaire
- [ ] Target audience and content
- [ ] Data Safety form
- [ ] Government app declaration: no
- [ ] Financial features declaration: answer accurately; this is a personal expense tracker, not a bank/lending/investment service
- [ ] Health apps declaration: no
- [ ] News app declaration: no
- [ ] COVID-19 contact tracing: no
- [ ] Data deletion: no developer account; local deletion described
- [ ] Sensitive permissions: exact alarms, full-screen intent, foreground services
- [ ] Photo/video permissions: no broad media permission
- [ ] Location: foreground only, Qibla
- [ ] Contacts: scheduled-message recipient selection

---

## 10. Release blockers and required owner decisions

| # | Blocker | Type | Owner decision |
|---|---|---|---|
| 1 | targetSdk 35; Android 16 (API 36) required | App change | Approve upgrade + QA |
| 2 | No production signing key; release uses test key | Signing | Approve key generation and secret storage |
| 3 | No signed AAB / bundle workflow | Build | Approve release workflow |
| 4 | No Play App Signing enrolment | Play | Owner action after AAB |
| 5 | No per-backup Drive deletion | App change | Approve deletion UX |
| 6 | Calendar scope broader than needed | Compliance | Approve narrower scope or justify |
| 7 | Screenshots missing | Content | Capture from release build |
| 8 | Support/privacy email missing on site | Content | Owner supplies |
| 9 | Google OAuth verification not complete | Google | Separate process |
| 10 | Play Console account and 12-tester test not set up | Account | Owner action |
| 11 | Full-screen intent/exact alarm declarations | Policy | Complete in Console and ensure eligibility |
| 12 | Backup password stored locally without Keystore | Security | Approve hardening |
| 13 | “Disconnect Account” does not cancel calendar auto-sync | App change | Approve fix; until then disclose and use the calendar switch/revocation |

Do not submit a production release until items 1–4 are resolved. Items 5–6 should be resolved or explicitly accepted before OAuth verification. Item 10 is required by Play for new personal accounts.

---

## 11. Recommended release sequence

1. Approve and implement Android 16 target upgrade; run tests; verify permissions and insets.
2. Generate a production upload key and configure secret-based signing; build a signed AAB.
3. Enrol in Play App Signing; upload to internal testing.
4. Resolve or accept the Drive deletion and Calendar scope issues; re-run the OAuth audit.
5. Capture genuine screenshots and finish the store listing.
6. Complete Data Safety, content rating, target audience and permission declarations.
7. Run the closed test (12 testers, 14 days, if required) and collect feedback.
8. Apply for production access.
9. Publish the Play listing; update `config/site.config.json` with `playStoreUrl` and rebuild the site.
10. Only then describe the app as available on Google Play.

---

## 12. Sources checked 30 November 2026

- Target API requirement — https://developer.android.com/google/play/requirements/target-sdk
- App testing requirements for new personal accounts — https://support.google.com/googleplay/android-developer/answer/14151465
- Data safety — https://support.google.com/googleplay/answer/11416267
- Play Console registration fee — https://support.google.com/googleplay/android-developer/answer/6112435
- Play App Signing — https://support.google.com/googleplay/android-developer/answer/9842756
- Full-screen intent policy — https://support.google.com/googleplay/android-developer/answer/13392821
- Exact alarm permission — https://developer.android.com/about/versions/14/changes/schedule-exact-alarms
- Foreground service types — https://developer.android.com/develop/background-work/services/fgs/service-types

Policies change. Confirm each item in Play Console before submitting.
