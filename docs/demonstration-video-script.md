# Google OAuth Demonstration Video Script

**Purpose:** demonstrate the real Biyas Planner OAuth flow and the use of each requested scope for Google’s sensitive-scope review.  
**Status:** recording not yet completed. This is a script, not a claim that a video has been submitted.  
**Current requirements checked:** 30 November 2026.

Google requires an unlisted YouTube video that shows the OAuth grant process and the actual in-app use of each sensitive scope. The video must show the consent screen, the app name, the client ID in the browser address bar, and the functionality enabled by the scope. See https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification.

---

## Before recording

1. Use the **release or signed test build** that requests the same OAuth client and scopes as production. Do not record a modified build with different scopes.
2. Use a **clean demo Google account** that owns no sensitive calendar data.
3. Replace all personal data with demonstration data:
   - demo tasks: “Review quarterly plan”, “Call the dentist”
   - demo expenses: small round amounts
   - no real names, phone numbers, email addresses, account balances or private notes
4. Turn off notifications and hide the status bar if it shows personal information. Do not show other apps’ notifications.
5. Set the device language to **English** for the consent portion. The app itself may remain in English.
6. Record at 1080p or higher, in landscape or portrait consistently. Keep the mouse/finger taps visible.
7. Upload to YouTube Studio as **Unlisted**. Do not publish it publicly.
8. Do not include passwords, API keys, backup passwords, signing information or private calendar entries.
9. If the Android consent UI does not show a browser address bar, record exactly what the user sees and note it for the reviewer. **Do not fabricate a browser bar or a consent screen.**

---

## Exact recording sequence

### 0:00–0:20 — Opening and app identity

**Show:** the Android home screen, then open Biyas Planner.

**Narration:**
> “This is Biyas Planner, an offline-first personal planner for Android. The app works without a Google account. I’m going to demonstrate the two optional Google integrations: exporting selected plans to a dedicated Google Calendar, and storing encrypted backups in the user’s own Google Drive.”

**On-screen requirement:** the app name and logo are visible.

### 0:20–0:50 — Show that the app works locally first

**Show:** the dashboard, open a task or expense, and show that it is local. Then open **Settings → Google Drive backup** and **Google Calendar sync** while no account is connected.

**Narration:**
> “The planner, tasks, finances and settings are stored locally. Google connection is optional. In Settings, Google Drive backup and Google Calendar sync are both off until I connect an account.”

### 0:50–1:30 — Start Google authorization

**Show:** **Settings → Google Drive backup**, enter a demonstration backup password (do not show the real password; use a placeholder such as `Demo-Backup-Password-2026`), tap **Connect Google Account**, and show the Google account picker and consent screen.

**Narration:**
> “I’ll connect a demo Google account. Biyas Planner requests the basic email address and the Drive app-data scope. The app name on this consent screen should be ‘Biyas Planner’.”

**Required frames:**
- the Google account picker;
- the consent screen with the app name **Biyas Planner**;
- the requested permissions, including Drive app-data;
- the browser address bar with the OAuth client ID, if the platform shows it.

If the consent screen shows “Google hasn’t verified this app”, show it and continue only as a tester would. Do not hide it.

### 1:30–2:20 — Grant Drive access and demonstrate backup

**Show:** grant access, return to the app, show the connected account, tap **Back Up Now**, and show the success state. Open the backup list / restore dialog to show the encrypted backup exists.

**Narration:**
> “After I grant access, the app shows the connected account. I set a separate backup password. The app creates an encrypted backup and uploads it to its own private app-data folder in my Drive. The app cannot see my other Drive files. I can see the app’s own backup in the restore list.”

**Required:** the on-screen result that the backup succeeded, and the app’s own file in the restore list.

### 2:20–3:10 — Demonstrate restore

**Show:** tap **Restore Backup**, select the backup, enter the demonstration password, restore, and show that the planner data is present.

**Narration:**
> “To restore, I select one of the app’s own encrypted backups, enter the backup password, and the app imports the snapshot. The password is required to decrypt the file.”

Do not show a real production backup.

### 3:10–4:30 — Google Calendar authorization and export

**Show:** **Settings → Google Calendar sync**, enable it, tap **Sync with Google Calendar**, and complete any additional Calendar consent. Then open Google Calendar (web or app) and show the dedicated **Biyas Planner** calendar with the demo event.

**Narration:**
> “Calendar synchronization is separate and optional. When I enable it, the app asks for Calendar access so it can create or find a calendar named ‘Biyas Planner’ and write selected planner records into it. It does not import my other calendars.”

**Required frames:**
- the Calendar permission request / consent;
- the dedicated calendar in Google Calendar;
- a demo event whose title matches the planner record.

### 4:30–5:10 — Edit and delete demonstration

**Show:** edit the demo task in Biyas Planner, run **Sync with Google Calendar**, then show the updated event in Google Calendar. Delete the task, sync again, and show that the event is removed.

**Narration:**
> “When I edit the planner record and sync, the mapped Google event updates. When I delete it and sync, the mapped event is removed. This shows the one-way export and the mapping behavior.”

### 5:10–5:40 — Disconnect and revoke

**Show:** turn off automatic calendar synchronization in Calendar settings, then use **Disconnect Account** in the backup section; show that the account is no longer connected. Optionally open `https://myaccount.google.com/connections` and show Biyas Planner in the list (do not complete the revocation in the recording if it would disrupt the demo; show the page).

**Narration:**
> “The user can disable calendar synchronization and disconnect the backup account. At the moment the backup disconnect does not cancel calendar auto-sync by itself, so the calendar switch is turned off first; revoking access in the Google Account stops both immediately. Disconnecting does not delete existing Google Calendar events or Drive backups; those are separate deletions.”

### 5:40–6:20 — Privacy disclosures

**Show:** the public Privacy Policy, the Google integrations page and the Data Deletion page. Point to the Limited Use statement and the scope table.

**Narration:**
> “The public Privacy Policy explains what is sent to Google, why, how long it is kept and how to delete it. The Google integrations page lists the exact scopes and the deletion controls. The app has no developer cloud and no advertising or analytics SDK.”

### 6:20–6:40 — Closing

**Show:** the app dashboard and the official website homepage.

**Narration:**
> “Biyas Planner uses Google Calendar only for the user-requested export and Google Drive only for the user’s encrypted backups. Both integrations are optional and can be disconnected at any time.”

---

## Post-recording checklist

- [ ] Video is unlisted on YouTube.
- [ ] English narration or English captions are present.
- [ ] App name “Biyas Planner” is visible on the consent screen.
- [ ] OAuth client ID is visible in the address bar where the platform provides one.
- [ ] Every requested sensitive scope is demonstrated in the app.
- [ ] Calendar create/update/delete is shown.
- [ ] Drive backup and restore are shown.
- [ ] Consent and disconnect/revocation are shown.
- [ ] No real personal data, passwords, API keys, private calendars or financial records appear.
- [ ] The video does not claim verification has been granted.
- [ ] Link is added to the Verification Center only after the other submission blockers are resolved.
