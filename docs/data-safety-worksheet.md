# Google Play Data Safety Worksheet — Biyas Planner

**Status:** working worksheet, **not submitted**. Several answers require the developer’s confirmation.  
**App version audited:** 1.4.0 (versionCode 9)  
**Date:** 30 November 2026

Google’s Data Safety definitions are not the same as “data stored on the device”. Google generally treats data as **collected** when the developer’s app retrieves it off the device. Data transferred to the user’s own Google account or to a service the user configures is a separate question that needs a deliberate answer, not an assumption. See https://support.google.com/googleplay/answer/11416267.

This worksheet separates what the app does from what the form should say. It does not submit a declaration on the owner’s behalf.

---

## 1. Data inventory

| Data type | Accessed by the app? | Stored on device? | Leaves the device? | Developer can access? | Notes |
|---|---|---|---|---|---|
| Name / email (Google account) | Yes, if Google connected | Yes (email) | Google authorization only | No | Used to show the connected account and key calendar mappings |
| Contacts (name, phone, email) | Yes, for recipient selection | Yes, in the scheduled-message record | Only to WhatsApp/email app when the user sends | No | `READ_CONTACTS` |
| Financial info (expenses, ledger, KHAPA) | User-entered | Yes | Only if the user enables Drive backup or an external integration | No | Local-first; not a bank connection |
| Calendar events | Created in Google Calendar | Mapping only | Yes, to Google Calendar | No | One-way export; no reading of event content |
| Location (approximate/precise) | Qibla only | No (used in memory) | No | No | Not persisted; no background location |
| Photos / camera | Camera preview only | No | No | No | No capture in the Qibla feature |
| Files and documents (Quran PDFs, imports, attachments) | User-selected | Yes (URI references and imported content) | Only if included in a backup or external integration | No | No broad storage permission |
| Notes, journals, memories, messages | User-entered | Yes, encrypted fields | Only if the user enables a backup/integration | No | AES-GCM via Android Keystore |
| App activity / planner records | User-entered | Yes | Optional backup/integration | No | Tasks, habits, focus, mood, widgets |
| Device or other IDs | Integration device UUID | Yes | Only to a user-owned backend | No | No advertising ID, no analytics ID |
| Diagnostics / crash logs | No | No | No | No | No crash-reporting SDK |
| Advertising data | No | No | No | No | No ads |

---

## 2. Recommended position (conservative)

Google’s form asks whether the app **collects or shares** required data types. A conservative reading is that optional off-device transfers should be disclosed even when the developer cannot read the data, because the data does leave the device.

**Recommended preliminary answers for owner review:**

| Form area | Recommended answer | Why |
|---|---|---|
| Does the app collect or share required data? | **Yes** (conservative) | Calendar data is sent to Google Calendar, and backup data is sent to Google Drive, when the user enables those features. External integrations can send task/expense data to user-configured services. |
| Data types | Calendar; Financial info; Files and docs; App activity; Personal info (email); Contacts | Subject to the precise form categories and owner confirmation |
| Collected vs shared | Calendar/Drive backups: **shared** with Google as a service provider for app functionality; external integrations: **shared** with the provider the user configures | User-initiated, optional |
| Purpose | App functionality (calendar export, backup/restore, user-requested integrations) | No advertising, analytics, personalisation or profiling |
| Optional or required | **Optional** for Google, contacts and integrations; local finance/planner data is required for the feature but remains on-device | Google is not required to use the app |
| Encrypted in transit | **Yes** for Google (HTTPS) and remote integrations (HTTPS required). Local API is loopback HTTP by default; LAN TLS is optional and user-supplied. | Do not overstate encryption for loopback HTTP |
| Encrypted at rest | Calendar events: Google’s storage; Drive backups: app-level AES-GCM; local sensitive fields: AES-GCM; the Room database as a whole is not app-level encrypted | Answer the form’s specific question accurately |
| Deletion supported | Local data: yes. Calendar events: yes via Google Calendar. Drive backups: automatic retention to three, but **no per-file in-app delete** | The deletion gap must not be described as fully supported |
| Account deletion | Not applicable; no developer account is created | Explain the distinction |
| Data sold | No | |
| Data used for advertising | No | |
| Data used for tracking | No | |
| Independent security review | No | Do not claim one |

**Do not submit this preliminary position until the owner has reviewed it and the Drive deletion gap is resolved or explicitly accepted.**

---

## 3. Alternative “local-only” position

Some developers take the position that data is not “collected” when it never reaches the developer and is only stored in the user’s own Google account under the user’s control. That position may be defensible for some categories, but it is risky here because:

- Google Calendar and Google Drive are third-party services from the app’s perspective;
- the app initiates the transfer;
- optional external integrations can send data to services the developer does not control;
- Google’s reviewers may treat an optional off-device transfer as a disclosure requirement.

If the owner prefers this position, document the reasoning, confirm it against the current Play Data Safety guidance and, ideally, obtain legal advice. **Do not mark “no data collected” solely because the data is optional.**

---

## 4. Per-category worksheet

### 4.1 Personal info — email address

- Accessed: only when Google is connected.
- Purpose: display the connected account; associate calendar mappings.
- Optional: yes.
- Shared: with Google as part of authorization; not with the developer.
- Deletion: disconnect/clear app data; revoke Google access.
- Recommended Play answer: if Google integration is disclosed, include email under personal info with app functionality, optional, not for advertising.

### 4.2 Contacts

- Accessed: to select a WhatsApp/email recipient.
- Stored: selected recipient name/number/email in the scheduled message record.
- Shared: to WhatsApp/email only when the user sends.
- Optional: the feature is optional; the permission can be denied.
- Deletion: delete the message; clear app data.
- Note: consider replacing `READ_CONTACTS` with the Android contact picker to simplify this answer.

### 4.3 Financial info

- User-entered expenses, ledger and KHAPA records; no bank connection.
- Local; optional backup/integration.
- Purpose: app functionality (record keeping, reports).
- Not used for advertising, creditworthiness or lending.
- Deletion: delete records; clear app data; Drive limitation applies to backups.

### 4.4 Calendar

- App writes selected planner events to a dedicated Google Calendar.
- Purpose: app functionality (calendar export).
- Optional: yes.
- Shared: with Google, at the user’s initiation.
- Deletion: Google Calendar controls.
- No reading of other calendars or event content into the app.

### 4.5 Location

- Foreground Qibla bearing only; not stored; not sent.
- If the form asks, this is app functionality; optional permission.
- No background location.

### 4.6 Photos, videos, files and documents

- Quran PDFs and imported documents are user-selected via the document picker.
- The app does not scan the gallery or request broad storage access.
- Backup metadata may reference document URIs; the backup does not necessarily include the full PDF bytes.
- Deletion: delete the document reference/bookmarks; clear app data.

### 4.7 Notes / messages / app activity

- User-entered content; local; sensitive fields encrypted.
- Optional backup/integration.
- Purpose: app functionality only.

### 4.8 Device or other IDs

- A random UUID for the optional integration backend device identity.
- No advertising ID, no analytics installation ID, no fingerprinting.
- Purpose: integration pairing/security.
- Not shared unless the user pairs a backend.

### 4.9 Diagnostics

- No crash reporting, no analytics, no performance SDK.

---

## 5. Security practices section

| Question | Answer |
|---|---|
| Is data encrypted in transit? | Yes for Google and remote integrations (HTTPS). Local API defaults to loopback HTTP; optional LAN TLS uses a user-supplied certificate. |
| Is data encrypted at rest? | Sensitive local fields and Drive backups are app-level encrypted; the Room database as a whole is not. Do not answer a blanket “all data encrypted”. |
| Do you provide a way for users to request data deletion? | Local data can be deleted in-app/clear storage. Google data is controlled by the user. A per-backup delete control is missing. |
| Do you have an independent security review? | No. |
| Do you follow the Families policy? | No; the app is not child-directed. |

---

## 6. Declarations outside Data Safety

- **Ads:** No ads currently. If ads are added, update this form, the Privacy Policy and the Play ads declaration.
- **Account creation:** No developer account. Do not claim an account-deletion mechanism that does not exist.
- **Financial features:** This is a personal expense tracker, not a bank/lending/investment service. Answer Play’s financial-features declarations accurately; do not select regulated financial services.
- **Health:** Not a health app.
- **Government:** No.
- **News:** No.
- **Target audience:** 13+, not child-directed.
- **Content rating:** Complete the IARC questionnaire.

---

## 7. Open questions for the owner

1. Should optional Google Drive backups be declared as “collected/shared”, or is the user-owned-account argument accepted?
2. Should external integrations be declared, given they are optional and user-configured?
3. Will the Drive per-backup deletion control be added before submission?
4. Will `READ_CONTACTS` be replaced by the system contact picker?
5. Is the app’s target audience 13+ or 18+?
6. Will advertising be introduced before the first Play release? (If yes, the form and policy must change.)
7. Has the Play Console account already passed the 12-tester/14-day requirement?

No Data Safety declaration has been submitted.
