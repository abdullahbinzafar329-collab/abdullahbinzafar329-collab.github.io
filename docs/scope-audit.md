# Google OAuth Scope Audit — Biyas Planner

**Application:** Biyas Planner  
**Package:** `com.techaccuracy.biyasplanner`  
**Version audited:** 1.4.0 (versionCode 9)  
**Audit type:** read-only source inspection of the Android repository  
**Audit date:** 30 November 2026  
**Scope source files:** `DriveClient.kt`, `GoogleCalendarClient.kt`, `CloudBackupRepository.kt`, `CalendarSyncRepository.kt`, `CloudBackupSection.kt`, `CalendarSyncSection.kt`

> This document records what the current Android source requests. It does not modify the application, its OAuth client or its scopes. Google’s Cloud Console Data Access page remains the authoritative declaration for the project.

---

## 1. Exact scopes found in application source

| # | Scope | Google API | Where it appears | Feature |
|---|---|---|---|---|
| 1 | `https://www.googleapis.com/auth/calendar` | Google Calendar API v3 | `GoogleCalendarClient.SCOPE`; used by `CalendarSyncRepository` via `GoogleAuthUtil.getToken(..., "oauth2:<scope>")` | One-way export of planner records to a dedicated “Biyas Planner” calendar |
| 2 | `https://www.googleapis.com/auth/drive.appdata` | Google Drive API v3 | `DriveClient.SCOPE`; requested through `GoogleSignInOptions.requestScopes(Scope(...))`; used by `CloudBackupRepository` | Password-encrypted backups in the app’s private Drive `appDataFolder` |
| 3 | `email` (Google Sign-In basic email scope, requested through `requestEmail()`) | Google Sign-In | `CloudBackupSection.kt` (`GoogleSignInOptions.DEFAULT_SIGN_IN.requestEmail()`) | Display the connected account and associate calendar mappings with it |

No Gmail, Contacts, Drive full-file, Calendar read-only, Tasks, Fitness or other API scopes were found in the source.

### Important verification note

The source has no `google-services.json` and no explicit `openid` or `profile` request. Google Sign-In may still record the basic sign-in scopes in the Cloud project. The **Data Access** page of the Google Auth Platform project must be inspected and any unused scope removed there. Do not declare a scope merely because this document lists the source usage; do not omit a scope that the console shows as requested.

The application also supports **user-supplied OAuth 2.0 providers** for optional external integrations (authorization code + PKCE, public client). Those are not Google scopes and do not access Google user data.

---

## 2. Classification and verification impact

| Scope | Google classification (checked 30 Nov 2026) | Verification implications |
|---|---|---|
| `auth/calendar` | **Sensitive** | Brand verification + sensitive-scope verification. A demonstration video and per-scope justification are required. No restricted-scope security assessment is indicated by the published calendar classification. |
| `drive.appdata` | **Non-sensitive** | No sensitive-scope review or restricted-scope security assessment. It is still Google user data and remains subject to the Google API Services User Data Policy. |
| `email` (Sign-In) | **Non-sensitive** | No additional scope review. It appears on the consent screen as the primary email address. |

**Restricted scopes:** none found. No annual restricted-scope security assessment is indicated by this audit. This must be confirmed on the Cloud Console Data Access page, because Google can reclassify scopes and the app has never been submitted.

**Sources:**
- Drive scope classifications: https://developers.google.com/workspace/drive/api/guides/api-specific-auth
- Calendar scopes: https://developers.google.com/workspace/calendar/api/auth
- Sensitive scope verification: https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification
- Restricted scope verification: https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification
- User Data Policy (last updated 15 Feb 2024): https://developers.google.com/terms/api-services-user-data-policy
- OAuth verification FAQ: https://support.google.com/cloud/answer/9110914

---

## 3. Per-scope data inventory

### 3.1 `https://www.googleapis.com/auth/calendar`

| Question | Actual behavior in the source |
|---|---|
| What Google data is accessed? | Calendar list entries (summary and access role) to find or create a calendar named “Biyas Planner”. Event IDs returned from insert operations. |
| What is created/updated/deleted? | Events in the dedicated calendar: create, update (`PUT`), delete. Events are matched through a local mapping table. |
| Is event content read? | The app does not list or read events from Google Calendar. It reads the calendar list metadata and its own insert/update responses. |
| What data is sent to Google? | Event title, detail, start/end time, device time zone, calendar ID, event ID on update/delete. |
| What is stored locally? | `calendar_sync_mappings`: activity key, account email, calendar ID, Google event ID, status, timestamps. Google access tokens are not persisted by the app. |
| Where is it stored? | Google Calendar (user’s account) and the app’s local Room database (mapping only). |
| Transmission direction | One-way: Biyas Planner → Google Calendar. No Google → planner import. |
| Trigger | Manual “Sync now”, or optional automatic WorkManager sync at most hourly when enabled. |
| Retention | Events remain until deleted in Google Calendar or by a later sync; mappings until the planner record is deleted or the app data is cleared. |
| Revocation | Disable auto-sync, disconnect the account in the app, or revoke at `https://myaccount.google.com/connections`. Existing events are not deleted by revocation. |
| Narrower scope possible? | Yes, in principle: `https://www.googleapis.com/auth/calendar.app.created` is designed for apps that create secondary calendars and manage events in them. It would require Android changes and re-testing (and may still need a calendar-list read to locate an existing app-created calendar). This is a recommendation, not a change made here. |
| Least-privilege finding | The requested scope is broader than the feature’s actual data use. The app only operates on its own dedicated calendar, but holds full calendar scope. Record this in the verification justification and the app-level remediation list. |

### 3.2 `https://www.googleapis.com/auth/drive.appdata`

| Question | Actual behavior in the source |
|---|---|
| What Google data is accessed? | Files created by Biyas Planner in the Drive `appDataFolder`. |
| Can it read other Drive files? | No. The app-data scope is limited to the application’s private app-data folder and does not permit browsing the rest of Drive. |
| What is uploaded? | A JSON envelope containing the app snapshot encrypted with the user’s backup password (PBKDF2-HMAC-SHA256 120,000 iterations, AES-256-GCM). File name `biyas-cloud-backup-<timestamp>.enc`. |
| What is listed/downloaded/deleted? | The app lists its own backup files, downloads a selected file for restore, and deletes older files after a successful upload (retention: three). |
| What is stored locally? | Account email, backup encryption password (local preferences), backup frequency, last backup timestamp. Google access tokens are not persisted by the app. |
| Transmission direction | Biyas Planner ↔ the user’s own Google Drive app-data folder. No developer server. |
| Retention | At most three encrypted backup files; older files are removed automatically. A per-backup delete control is not currently exposed in the app. |
| Revocation | Disconnect the account in the app or revoke at `https://myaccount.google.com/connections`. Revocation does not delete existing files. |
| Narrower scope possible? | `drive.appdata` is already the minimal Drive scope for this use case. `drive.file` would be broader and would not directly target the hidden app-data folder. |
| Least-privilege finding | Scope choice is appropriate. Deletion UX is the gap, not the scope. |

### 3.3 `email` (Google Sign-In)

| Question | Actual behavior |
|---|---|
| What is accessed? | The connected account’s email address. |
| Why? | Show which account is connected; key calendar mappings by account; reuse the account for the Calendar token request. |
| Stored? | Yes, locally in app preferences and calendar mapping rows. |
| Sent to developer? | No. |
| Narrower? | This is the basic sign-in scope; it is already minimal. No Gmail or Contacts access is requested. |

---

## 4. Onward-transfer and Limited Use checks

| Check | Finding |
|---|---|
| Is Google user data sold? | No. |
| Used for advertising or profiling? | No advertising or analytics SDK in the app; no profiling code found. |
| Forwarded to external API integrations automatically? | No. Outgoing integrations send tasks, expenses and countdowns configured by the user. Calendar data is not included in those payloads, and the app does not read Google Calendar event content. |
| Human access? | The developer has no server and no access to the user’s Google data. No human reads it except the user in the app, a security investigation requiring it, or a legal requirement. |
| Limited Use disclosure in the privacy policy? | Yes — the prescribed wording is included in the English and Urdu Privacy Policy and on the Google integrations page. |
| Data deletion path? | Local records, Google Calendar events and Google Drive files are controlled by the user. The Drive per-backup deletion control is missing (app-level blocker). |

The written policy alone is not technical compliance. The deletion UX gap and the broad Calendar scope are application-level issues, not website issues.

---

## 5. Recommendations (require developer approval; not implemented)

1. **Replace `auth/calendar` with `calendar.app.created`** (plus any strictly necessary calendar-list read) after verifying that the app can still find or create its dedicated calendar. This reduces the sensitive-scope footprint and strengthens the least-privilege justification.
2. **Expose a “Delete cloud backup” action** for individual Drive app-data files, and offer deletion on disconnect with an explicit confirmation. This closes the user-deletion gap.
3. **Store the backup encryption password with Android Keystore encryption** rather than plain app preferences, or derive automatic backups without retaining the password. This is a security improvement, not a scope issue.
4. **Remove `READ_CONTACTS`** if the Android contact picker (`ACTION_PICK`) can replace the custom contact list; this reduces the permission surface and Play review risk.
5. **Consider coarse location only** for Qibla bearing, if the accuracy is sufficient; this reduces the location permission surface.
6. **Declare scopes explicitly in the Cloud project** and remove anything the app does not call.
7. **Do not change any scope or application behavior without a new Android release and explicit owner approval.**

---

## 6. Sources and check date

All classifications and requirements were checked on **30 November 2026** against:

- Google Drive API scopes — https://developers.google.com/workspace/drive/api/guides/api-specific-auth
- Google Calendar API scopes — https://developers.google.com/workspace/calendar/api/auth
- Sensitive scope verification — https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification
- Restricted scope verification — https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification
- Brand verification (last updated 10 Nov 2026) — https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification
- Google API Services User Data Policy — https://developers.google.com/terms/api-services-user-data-policy
- OAuth App Verification FAQ — https://support.google.com/cloud/answer/9110914

Requirements can change. Re-check these pages before submitting, and use the Cloud Console’s Data Access page as the final authority for what the project actually declares.
