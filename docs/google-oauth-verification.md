# Google OAuth Verification Guide — Biyas Planner

**Prepared:** 30 November 2026  
**Application:** Biyas Planner (`com.techaccuracy.biyasplanner`)  
**Website:** https://abdullahbinzafar329-collab.github.io/  
**Status:** preparation only — **not submitted, not approved, not verified**

This guide is based on the current Android source (read-only audit) and Google’s published requirements checked on 30 November 2026. It does not modify the Google Cloud project. Do not submit declarations or click final submission controls on the owner’s behalf without explicit authorization.

---

## 1. What Google is being asked to verify

| Item | Value |
|---|---|
| App name on consent screen | **Biyas Planner** |
| Platform | Android |
| OAuth user type | **External** |
| Sensitive scope | `https://www.googleapis.com/auth/calendar` |
| Non-sensitive API scope | `https://www.googleapis.com/auth/drive.appdata` |
| Basic sign-in scope | `email` (Google Sign-In `requestEmail()`) |
| Restricted scopes | None identified in source |
| Verification needed | Brand verification + sensitive-scope verification |
| Play Store review | Separate process; not part of OAuth verification |

The warning users currently see (“Google hasn’t verified this app”) is Google’s standard unverified-app screen for sensitive-scope access. It cannot be removed by website changes, by switching the OAuth project to Production, or by publishing to Google Play. It is removed only when Google completes the applicable verification and the app requests the approved scopes.

---

## 2. Exact live URLs to enter

| Field | Value | Notes |
|---|---|---|
| Application homepage | `https://abdullahbinzafar329-collab.github.io/` | Public, describes the app, links to policies |
| Privacy Policy URL | `https://abdullahbinzafar329-collab.github.io/privacy.html` | English; Urdu version at `/ur/privacy.html` |
| Terms of Service URL | `https://abdullahbinzafar329-collab.github.io/terms.html` | Optional field |
| Data deletion URL | `https://abdullahbinzafar329-collab.github.io/data-deletion.html` | Use where a deletion/account URL is requested |
| Support URL | `https://abdullahbinzafar329-collab.github.io/support.html` | Contact details must be completed |
| Google integrations explanation | `https://abdullahbinzafar329-collab.github.io/google-integrations.html` | Useful as documentation link |
| Proposed authorized domain | `abdullahbinzafar329-collab.github.io` | **No** protocol, **no** path, **no** trailing slash |
| Logo | `https://abdullahbinzafar329-collab.github.io/assets/img/oauth-logo-120.png` | 120×120 PNG, 5 KB, square |

**Fields still requiring the developer’s own information:** user support email and developer contact email. They are intentionally blank in `config/site.config.json` and show as “pending configuration” until supplied. Brand verification will not pass with a placeholder email.

---

## 3. Authorized-domain blocker: github.io

Google’s brand-verification documentation requires ownership verification of the **top private domain** used in the app-home-page, privacy-policy and terms URLs. Its example: `https://sub.example.com/product` requires verifying `example.com`. See https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification (last updated 10 November 2026).

`github.io` is a public suffix. A user site at `https://abdullahbinzafar329-collab.github.io/` is a subdomain of a third-party hosting platform. Google’s own guidance warns against hosting the homepage and privacy policy on a platform where subdomain ownership cannot be verified, and there are recent reports of the Auth Platform returning “Domain not found: `<name>.github.io`” even after a Search Console URL-prefix property is verified.

**Conclusion:** the GitHub Pages hostname is a **high-risk authorized domain**. It may be rejected. Search Console can verify the exact URL prefix, but that does not prove ownership of the `github.io` domain and does not guarantee that the Auth Platform accepts it.

**What is not being done:** no custom domain has been purchased and no paid service has been added. If Google rejects the hostname, the realistic options are:

1. use an owned domain (custom domain) with GitHub Pages, then re-verify in Search Console and update the OAuth branding fields; or
2. keep the free GitHub Pages site and defer OAuth verification, accepting that the unverified-app warning remains.

This is a real blocker for the OAuth milestone. It is **not** a blocker for publishing the website, linking it as the Play Store privacy policy, or using it as the official product site.

---

## 4. Google Auth Platform configuration steps

Use the Google account that owns the Cloud project and the OAuth client. Do not create a new project unless the existing one cannot be recovered.

### 4.1 Branding page

1. Open **Google Auth Platform → Branding** (the current Auth Platform interface; older links redirect from the OAuth consent screen).
2. Set **App name**: `Biyas Planner`.
3. Upload **App logo**: `assets/img/oauth-logo-120.png` (square, 120×120, under 1 MB).
4. Set **User support email** to the real support address. This field is mandatory.
5. Set **Developer contact information** to a real, monitored email.
6. Set **Application home page**: `https://abdullahbinzafar329-collab.github.io/`.
7. Set **Privacy policy**: `https://abdullahbinzafar329-collab.github.io/privacy.html`.
8. Set **Terms of service**: `https://abdullahbinzafar329-collab.github.io/terms.html`.
9. Add **Authorized domain**: `abdullahbinzafar329-collab.github.io` (bare hostname).
10. Click **Verify branding**. The automated check usually finishes in minutes; manual review can take a few business days.
11. If it passes, click **Publish branding**. A verification result is valid for 7 days; publish within that window.

The home page must be publicly accessible without login and must clearly describe the app. It is. The privacy policy must be on the same domain as the home page. It is.

### 4.2 Search Console ownership

1. Open https://search.google.com/search-console/.
2. Add a **URL-prefix** property: `https://abdullahbinzafar329-collab.github.io/`.
3. Prefer the **HTML file** method, or the **HTML meta tag** method.
4. HTML file: place the genuine file Google supplies in `static/`. The build copies it to the site root. Rebuild, push, and deploy.
5. Meta tag: paste only the token value into `searchConsoleVerification` in `config/site.config.json`. The build adds the meta tag to every page.
6. Return to Search Console and click **Verify**.

Do not invent a token or a verification file. If the property is already verified under a different Google account, add the account used for the Cloud project as an owner or editor.

### 4.3 Data Access

1. Open **Google Auth Platform → Data Access**.
2. Add `https://www.googleapis.com/auth/calendar`.
3. Add `https://www.googleapis.com/auth/drive.appdata`.
4. Keep the basic `email` sign-in access if it appears.
5. Remove any scope the app does not actually call.
6. Confirm how each scope is classified in the console. The published documentation classifies Calendar as sensitive and Drive app-data as non-sensitive; the console is the final authority.
7. Prepare the justification text from `docs/oauth-scope-justifications.md`.

### 4.4 Verification Center

1. Open **Google Auth Platform → Verification Center** (or OAuth verification center).
2. Confirm the published branding status is present.
3. Provide the scope justifications.
4. Provide up to three documentation links. Good candidates:
   - `https://abdullahbinzafar329-collab.github.io/google-integrations.html`
   - `https://abdullahbinzafar329-collab.github.io/privacy.html`
   - `https://abdullahbinzafar329-collab.github.io/data-deletion.html`
5. Add the unlisted YouTube demonstration video link (see `docs/demonstration-video-script.md`).
6. Submit only after the five blockers in section 8 are addressed.

---

## 5. OAuth audience configuration

The app is intended for public Android distribution, so the intended user type is **External**.

| Setting | Meaning | Relevant behavior |
|---|---|---|
| **Testing** | Only listed test users can authorize. | Tester warning remains. User cap applies. Refresh-token lifetime is limited (currently seven days for external testing apps). Test users must be managed manually. |
| **Production** | Any Google account can authorize (subject to verification). | Switching to Production does **not** remove the unverified-app warning while sensitive scopes are unverified. Verification must be completed. |
| **Internal** | Only users in a Google Workspace organization. | Not applicable to a public individual app. |

Do not leave the production app in Testing while telling users to connect; test-user limits and token expiry will break scheduled calendar sync and backup. Do not switch to Production as a substitute for verification.

The Android code obtains Google Calendar access through `GoogleAuthUtil` with an `oauth2:` token request, and Drive access through Google Sign-In. Both use the same connected account identity in the app. The app does not store Google access tokens; it obtains them when a sync or backup runs.

---

## 6. Verification categories are separate

| Process | What it covers | Not the same as |
|---|---|---|
| Brand verification | App name, logo, homepage, privacy policy, authorized domain ownership | Scope review |
| Sensitive-scope verification | Why `auth/calendar` is necessary, the demo video, privacy practices | Play Store review |
| Restricted-scope verification / security assessment | Only for restricted scopes (Gmail, full Drive, etc.) — none found here | Brand verification |
| Google Play review | Store listing, Data Safety, permissions, policy compliance, testing | OAuth verification |

A website and a privacy policy alone do not constitute OAuth compliance. The app’s actual data handling and deletion controls are part of the review.

---

## 7. Submission checklist

- [ ] Google Cloud project located; owner/editor access confirmed.
- [ ] Android OAuth client exists for package `com.techaccuracy.biyasplanner` with the correct release SHA-1 fingerprint.
- [ ] Branding fields completed with a real support email and developer contact.
- [ ] OAuth logo 120×120 uploaded.
- [ ] Homepage, privacy and terms URLs load publicly over HTTPS.
- [ ] Authorized domain added (risk documented).
- [ ] Search Console property verified by an account associated with the Cloud project.
- [ ] Data Access scopes match the source exactly; unused scopes removed.
- [ ] Scope justifications completed.
- [ ] Demonstration video recorded from the real app, unlisted on YouTube, English narration.
- [ ] Video shows consent screen app name, client ID in the address bar, Calendar usage and Drive backup usage.
- [ ] Video contains no real calendar, financial or personal data.
- [ ] Privacy policy discloses Google data access, use, storage, sharing, retention and deletion, including the Limited Use wording.
- [ ] Deletion limitation for individual Drive backups disclosed; app-level fix approved or scheduled.
- [ ] Calendar scope minimization decision recorded (keep broad scope with justification, or approve `calendar.app.created` change).
- [ ] Play Store publication is not claimed as complete anywhere.

---

## 8. Remaining blockers

1. **Authorized domain** — `github.io` may be rejected. Requires a decision on a custom domain.
2. **Support/developer email** — not yet configured on the site; brand verification requires a real address.
3. **Demonstration video** — not recorded.
4. **Google Cloud access** — no project inspection or submission has been performed in this task.
5. **App-level deletion gap** — individual Drive backup deletion is not exposed in the app.
6. **Scope breadth** — `auth/calendar` is broader than the dedicated-calendar use case; justification or a narrower-scope update is needed.
7. **Verification status** — do not change the public site to say “verified” until Google approves. The site currently states that verification is not complete.
8. **Disconnect behaviour** — the backup “Disconnect Account” action does not cancel calendar auto-sync. The public pages disclose this and direct users to the calendar switch or revocation. An app-level fix is required for a clean verification demonstration.

---

## 9. After approval

- Update `content/en/google-integrations.html` and `content/ur/google-integrations.html` to replace the “not yet verified” status with the verification outcome.
- Update the FAQ answer about the warning.
- Do not use a Google verification badge or imply Google endorsement; verification is not an endorsement.
- Keep the privacy policy and data flows accurate if scopes change.
- Re-run brand verification after changing the app name, logo, homepage, privacy URL or authorized domains.

---

## 10. Sources

- Brand verification — https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification (updated 10 Nov 2026)
- Sensitive-scope verification — https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification
- Restricted-scope verification — https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification
- Google API Services User Data Policy — https://developers.google.com/terms/api-services-user-data-policy
- OAuth verification FAQ — https://support.google.com/cloud/answer/9110914
- Search Console — https://search.google.com/search-console/about
- Drive scopes — https://developers.google.com/workspace/drive/api/guides/api-specific-auth
- Calendar scopes — https://developers.google.com/workspace/calendar/api/auth

Checked 30 November 2026. Re-check before submission.
