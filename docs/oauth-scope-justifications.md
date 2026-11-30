# OAuth Scope Justifications — Copy-Ready

Use these texts in the Google Auth Platform data-access request. They describe the current Android implementation (version 1.4.0). Do not claim a scope is used for a purpose that is not implemented.

---

## 1. `https://www.googleapis.com/auth/calendar`

**Justification text:**

> Biyas Planner is an offline-first personal planner. Users can optionally export selected planner records — alarms, reminders, scheduled messages, tasks, countdowns and habits — into a dedicated secondary Google Calendar named “Biyas Planner”. The app uses the Calendar scope to locate or create that dedicated calendar and to create, update and delete events in it when the user runs a sync. Synchronization is one-way from Biyas Planner to Google Calendar; the app does not import or display the user’s other calendars or read their event content. The user controls the feature with an on/off switch, category switches and a manual sync action, and can disconnect the Google account or revoke access at any time. The Calendar scope is used only for this user-visible scheduling feature.

**Least-privilege note for the reviewer (if asked):**

> The implementation currently uses the Calendar scope. Access in code is limited to the app’s dedicated calendar and its calendar-list metadata. A narrower Calendar scope for app-created calendars is under review as an application change; it is not yet shipped.

**Why not a narrower scope today:** the current code lists calendars to avoid creating duplicate “Biyas Planner” calendars and then writes events to that calendar. A migration to `calendar.app.created` requires Android code and testing changes, which are outside this website task.

---

## 2. `https://www.googleapis.com/auth/drive.appdata`

**Justification text:**

> Biyas Planner gives users an optional encrypted backup feature. When the user connects Google Drive and sets a backup password, the app creates a backup envelope of its planner records, encrypts it on the device with PBKDF2-HMAC-SHA256 and AES-256-GCM, and uploads it to the application’s private Google Drive app-data folder (`appDataFolder`). The scope is used only to upload, list, download and prune files that Biyas Planner itself created in that private folder. The app cannot browse or read the user’s other Drive files. No developer server receives the backup. The user controls the feature, chooses the backup password and can disconnect the account or revoke access at any time.

**Why this scope:** `drive.appdata` is the narrowest Drive scope for app-private configuration/backup data and does not grant access to the user’s general Drive files.

---

## 3. `email` (Google Sign-In)

**Justification text:**

> The basic email scope is requested through Google Sign-In only to display which Google account is connected and to associate the optional calendar synchronization with that account. It is not used for marketing, analytics, profiling or account creation. Biyas Planner does not request Gmail, Contacts or profile-photo access.

---

## 4. Common review notes

- **Optional:** none of the Google integrations is required; the app works fully without a Google account for its core planner, finances, faith tools, widgets and local backups.
- **User control:** the app provides in-app disconnect and sync/backup toggles; users can also revoke access at `https://myaccount.google.com/connections`.
- **Storage:** no developer-operated server or database exists. Google data stays in the user’s Google account; only small operational mappings (account email, calendar ID, event ID, timestamps) are kept locally.
- **Deletion:** users can delete planner records, Google Calendar events, the dedicated calendar and local app data. The current app does not expose per-file deletion for Drive backups; the automatic retention keeps at most three. This limitation is disclosed publicly and is an app-level release-readiness item.
- **Limited Use:** the privacy policy contains the prescribed Google API Services User Data Policy / Limited Use statement and does not permit advertising, resale or unrelated profiling.
