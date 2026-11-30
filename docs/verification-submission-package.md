# Google OAuth Verification Submission Package

**Application:** Biyas Planner  
**Package:** `com.techaccuracy.biyasplanner`  
**Prepared:** 30 November 2026  
**Status:** draft package only. Nothing has been submitted to Google. Do not claim submission or approval until it occurs.

Use this document to assemble the data-access request in the Google Auth Platform Verification Center. It is based on a read-only audit of Android version 1.4.0.

---

## 1. Application overview

**App name:** Biyas Planner  
**Platform:** Android  
**Developer type:** individual developer in Pakistan  
**Price:** free; no active purchases  
**Distribution:** Google Play release is being prepared; the app is not yet published  
**Core purpose:** an offline-first personal planner that combines daily planning, tasks and habits, alarms and reminders, personal finance records (daily expenses, ledger, KHAPA budgets), faith tools (prayer tracking, Namaz timings, Qibla, Quran PDF reading and a religious library) and deep personalization (six interface profiles, themes, backgrounds, wallpapers and native widgets).

**Website:** https://abdullahbinzafar329-collab.github.io/  
**Privacy Policy:** https://abdullahbinzafar329-collab.github.io/privacy.html  
**Terms of Service:** https://abdullahbinzafar329-collab.github.io/terms.html  
**Data deletion:** https://abdullahbinzafar329-collab.github.io/data-deletion.html  
**Google integrations explanation:** https://abdullahbinzafar329-collab.github.io/google-integrations.html  
**Support:** https://abdullahbinzafar329-collab.github.io/support.html

---

## 2. Application purpose and Google integration summary

Biyas Planner asks for Google access for two optional, user-initiated features:

1. **Google Calendar export.** The user can export selected planner records (alarms, reminders, scheduled messages, tasks, countdowns and habits) to a dedicated secondary calendar named “Biyas Planner”. The app locates or creates that calendar and creates, updates and deletes its events. Synchronization is one-way (app → Google Calendar); the app does not import or display the user’s other calendars.
2. **Google Drive backup.** The user can create password-encrypted backups in the app’s private Google Drive `appDataFolder`. The app uploads, lists, downloads and prunes only its own backup files. The developer cannot read them.

Google Sign-In basic email access is used only to display the connected account and associate calendar mappings with it.

The app is fully usable without a Google account, including local security, tasks, finances, faith tools, widgets and local backups.

---

## 3. Exact scope inventory

| Scope | Service | Classification | Feature |
|---|---|---|---|
| `https://www.googleapis.com/auth/calendar` | Google Calendar API v3 | Sensitive | Dedicated-calendar export |
| `https://www.googleapis.com/auth/drive.appdata` | Google Drive API v3 | Non-sensitive | Encrypted app-data backups |
| `email` (Google Sign-In `requestEmail()`) | Google Sign-In | Non-sensitive | Display connected account |

No restricted scopes were found. See `docs/scope-audit.md` for the full inventory and the narrower-scope review.

---

## 4. Data access, storage, transmission and retention

### Calendar

- **Accessed:** calendar list summaries and access roles; the app’s own calendar and event IDs.
- **Sent to Google:** event title, detail, start/end time, time zone, calendar ID.
- **Stored locally:** account email, calendar ID, Google event ID, status, timestamps (mapping only). Access tokens are not persisted by the app.
- **Stored by Google:** events in the user’s Google Calendar.
- **Retention:** until the user deletes the event/calendar or a sync deletes the mapped event.
- **Deletion:** delete planner records and sync; delete events or the dedicated calendar in Google Calendar; revoke access.

### Drive

- **Accessed:** only files created by Biyas Planner in the app-data folder.
- **Uploaded:** an encrypted JSON backup envelope. Encryption: PBKDF2-HMAC-SHA256 (120,000 iterations) + AES-256-GCM.
- **Stored locally:** account email, backup password (local), frequency, last backup time.
- **Stored by Google:** up to three encrypted backup files in `appDataFolder`.
- **Retention:** automatic pruning keeps three; files remain until removed by the app/retention or Google controls.
- **Deletion:** the app currently lacks a per-backup delete action; this is disclosed as an app-level limitation.

### Email

- **Accessed:** the connected account’s email address.
- **Stored locally:** yes.
- **Sent to developer:** no.

---

## 5. User consent and control

- Google authorization is never requested on first launch; it is initiated from the Google Drive backup or Google Calendar settings.
- The consent screen shows the app name **Biyas Planner** and the requested scopes.
- The user sets a separate backup password.
- The user can toggle automatic backup and automatic calendar sync, choose calendar categories, run manual syncs, and disconnect the account.
- The user can revoke access at `https://myaccount.google.com/connections`.
- Disconnecting or revoking does not delete existing calendar events or backup files; the public Data Deletion page explains the separate deletions.
- The app does not create a developer account or send planner data to a developer server.

---

## 6. Privacy policy and Limited Use

The public Privacy Policy:

- describes the access, use, storage, sharing and retention of Google user data;
- contains the prescribed Limited Use statement;
- explains that Google user data is not sold, used for advertising, or used for unrelated profiling;
- explains that Google data is not automatically forwarded to the optional external API integrations;
- identifies the developer as an individual in Pakistan and provides privacy contact fields.

Required wording included:

> Biyas Planner’s use and transfer to any other app of information received from Google APIs will adhere to the Google API Services User Data Policy, including the Limited Use requirements.

The site also hosts the statement in Urdu. The policy is not a substitute for technical compliance; the deletion gap and scope breadth are disclosed.

---

## 7. Website and domain verification

- Homepage: `https://abdullahbinzafar329-collab.github.io/`
- Privacy: `https://abdullahbinzafar329-collab.github.io/privacy.html`
- Terms: `https://abdullahbinzafar329-collab.github.io/terms.html`
- Authorized domain to attempt: `abdullahbinzafar329-collab.github.io`
- Search Console property: `https://abdullahbinzafar329-collab.github.io/` (URL-prefix)
- Verification: not performed. See `docs/google-search-console.md`.
- Authorized-domain risk: `github.io` is a third-party subdomain. Google’s brand-verification guidance requires the top private domain and warns against platforms where subdomain ownership cannot be verified. The hostname may be rejected; a custom domain may be required.

---

## 8. Branding values

| Field | Value |
|---|---|
| App name | Biyas Planner |
| App logo | `assets/img/oauth-logo-120.png` (120×120, PNG, ~5 KB) |
| User support email | **pending developer configuration** |
| Developer contact email | **pending developer configuration** |
| Homepage | `https://abdullahbinzafar329-collab.github.io/` |
| Privacy Policy | `https://abdullahbinzafar329-collab.github.io/privacy.html` |
| Terms of Service | `https://abdullahbinzafar329-collab.github.io/terms.html` |
| Authorized domain | `abdullahbinzafar329-collab.github.io` (to attempt) |
| Data deletion URL | `https://abdullahbinzafar329-collab.github.io/data-deletion.html` |
| Support URL | `https://abdullahbinzafar329-collab.github.io/support.html` |

Complete the email fields before clicking **Verify branding**.

---

## 9. Demonstration video

Script: `docs/demonstration-video-script.md`  
Status: not recorded.  
Requirements: unlisted YouTube video, English narration, consent screen with app name and client ID where visible, Calendar create/update/delete, Drive backup/restore, disconnect/revocation, privacy disclosures, no real personal data.

---

## 10. Submission checklist

- [ ] Cloud project identified; owner access confirmed.
- [ ] Android OAuth client exists for the package and release SHA-1.
- [ ] Branding fields complete with real support and developer emails.
- [ ] Logo uploaded.
- [ ] Homepage, privacy and terms publicly reachable.
- [ ] Authorized domain accepted by the console (not just Search Console).
- [ ] Search Console property verified by an associated account.
- [ ] Data Access scopes match the app exactly.
- [ ] Justifications copied and reviewed.
- [ ] Video recorded, unlisted, and checked for personal data.
- [ ] Privacy policy and deletion page accurate.
- [ ] App-level deletion gap disclosed; remediation decision recorded.
- [ ] Calendar scope breadth decision recorded.
- [ ] No claim of verification in the app or on the site.

---

## 11. Known blockers

1. Authorized domain may be rejected because it is a `github.io` subdomain.
2. Support/privacy emails are not configured on the site.
3. Demonstration video not recorded.
4. Google Cloud project not inspected; OAuth client and SHA-1 not confirmed in this task.
5. Individual Drive backup deletion is not exposed in the app.
6. Calendar scope is broader than the dedicated-calendar use case; justification is honest but a reviewer may require narrowing.
7. Google Play publication is separate and has its own blockers (target API 36, signing/AAB).
8. The backup “Disconnect Account” action does not currently cancel calendar auto-sync; the site discloses this and directs users to the calendar switch or revocation. An app-level fix is needed for a clean consent story.

---

## 12. Do not submit until

The owner has reviewed the blockers, supplied the contact emails, recorded the video, and decided how to handle the authorized-domain and deletion issues. This package does not authorize anyone to submit on the owner’s behalf.
