# Website Maintenance Guide

**Site:** https://abdullahbinzafar329-collab.github.io/  
**Repository:** https://github.com/abdullahbinzafar329-collab/abdullahbinzafar329-collab.github.io  
**Hosting:** GitHub Pages (free)  
**Build:** `tools/build.ps1` → `_site/` → GitHub Actions Pages deployment

---

## 1. The only file you normally need to edit

`config/site.config.json` controls:

- developer display name;
- support, privacy, general and security emails;
- the Play Store URL;
- app version and version code;
- policy effective dates;
- the Search Console meta token;
- analytics (leave disabled);
- base URL and social image.

After editing, rebuild and push. The deploy workflow rebuilds automatically on push to `main`.

### Complete the contact details

Open `config/site.config.json` and fill:

```json
"developerDisplayName": "Your public developer name",
"supportEmail": "support@example.com",
"privacyEmail": "privacy@example.com",
"securityEmail": "security@example.com",
"generalEmail": ""
```

Use real, monitored mailboxes. Do not invent an address. The site displays a “configuration notice” while `supportEmail` or `privacyEmail` is empty; this is intentional and must be resolved before OAuth verification or Play submission.

No phone number, office address or company registration is required or invented.

---

## 2. Rebuild and preview

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
```

The output is `_site/`. Preview with any static server, for example:

```powershell
python -m http.server 8080 --directory _site
```

Then open `http://localhost:8080/`.

Windows PowerShell 5.1 requires the build script to keep its UTF-8 BOM; do not re-save it as ANSI. PowerShell 7 reads it without a BOM, but the BOM is harmless.

---

## 3. Deploy

The repository uses **GitHub Actions** as the Pages source.

1. Commit your changes to `main`.
2. The `Deploy website` workflow runs `tools/build.ps1`, uploads `_site/` and deploys it.
3. Check the workflow run under **Actions**.
4. Verify the live page after deployment (GitHub Pages can take a minute to propagate).

If Pages is not configured:

1. **Settings → Pages**.
2. **Build and deployment → Source: GitHub Actions**.
3. Run the workflow manually with **Run workflow**.

Do not switch to “Deploy from a branch” unless you also commit `_site/`; the repository intentionally does not commit generated output.

---

## 4. Editing content

Each page has two body fragments:

- `content/en/<slug>.html`
- `content/ur/<slug>.html`

Shared structure is in `templates/layout.html`. CSS is `assets/css/site.css`; JavaScript is `assets/js/site.js`.

Page metadata and navigation are in `tools/build.ps1` (`$Pages`, `$Nav`, `$NavSlugs`). If you add a page, add it there, create both language bodies, add it to the footer arrays, rebuild, and test both languages.

### Language rules

- English is the default and lives at the root.
- Urdu lives under `/ur/` and uses `dir="rtl"`.
- Legal content must remain equivalent in both languages.
- Do not make legal pages depend on JavaScript.
- Urdu typography uses Noto Nastaliq Urdu for headings and Noto Naskh Arabic for body text.

### Policy dates

When you publish a material change, update:

- `privacyEffective` or `termsEffective`;
- `lastUpdated`;
- the change description in the relevant page body.

Use the real publication date, not a placeholder.

### Play Store URL

When the listing is live:

```json
"playStoreUrl": "https://play.google.com/store/apps/details?id=com.techaccuracy.biyasplanner"
```

Rebuild and push. The download page and header will then show the official link instead of the “in preparation” status. Update the version fields to match the released build.

### Screenshots

Add genuine screenshots under `assets/img/screenshots/` and update both gallery pages. Do not use generated mockups. See `docs/screenshot-checklist.md`.

---

## 5. Deploying a new page

1. Add metadata to `$Pages` in `tools/build.ps1`.
2. Add body files in both `content/en/` and `content/ur/`.
3. Add the page to `$NavSlugs` if it belongs in the header; add it to the footer arrays too.
4. Rebuild.
5. Check the sitemap, canonical, hreflang, both language switch links and the mobile navigation.
6. Validate HTML and check contrast/focus.

The builder generates `sitemap.xml`, `robots.txt`, `site.webmanifest` and `404.html`.

---

## 6. Search Console

See `docs/google-search-console.md`.

Short version:

- Property: `https://abdullahbinzafar329-collab.github.io/` (URL-prefix).
- HTML file method: put the genuine Google file in `static/`; the build copies it to the root.
- Meta tag method: set `searchConsoleVerification` in the config.
- Verify, then submit `sitemap.xml`.

Do not invent a verification token.

---

## 7. Analytics

Analytics is **disabled** and no provider is bundled. The site is fully functional without it.

If analytics is ever approved:

1. Choose a privacy-focused provider and document cost, data collection, retention and consent requirements.
2. Update the Privacy Policy in both languages and this website’s disclosures.
3. Add the provider only with the owner’s explicit authorization.
4. Do not add advertising trackers, cross-site tracking, fingerprinting, session recording or unnecessary cookies.
5. Re-test the site with analytics blocked.

Do not describe analytics as anonymous without verifying the provider’s actual behaviour.

---

## 8. Custom domain later

1. Obtain the domain with owner approval.
2. Add it in GitHub Pages settings and configure DNS.
3. Add the domain to `static/CNAME` if your deployment method requires it.
4. Change `baseUrl` in `config/site.config.json`.
5. Rebuild and verify all canonical URLs/sitemap.
6. Add the domain to Search Console and Google Auth Platform.
7. Re-run brand verification.

The site uses root-absolute internal links, so no page redesign is required.

---

## 9. Costs

- GitHub Pages hosting: **free** within GitHub’s usage limits.
- Custom domain: **optional**, paid by the owner if chosen.
- Analytics: **none** currently.
- Play Console registration: a one-time Google fee, paid by the owner; separate from hosting.
- OAuth verification: free; restricted-scope security assessment (not indicated here) may have a cost.

No paid hosting, database, CMS, form service or analytics subscription is used.

---

## 10. Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| Build fails with a parse error around Urdu text | `tools/build.ps1` was saved without a UTF-8 BOM and Windows PowerShell read it as ANSI. Re-save as UTF-8 with BOM. |
| CSS/images 404 | Assets were not copied, or a root-absolute path is wrong. Check `_site/assets/` and the `{{ROOT}}` replacement. |
| Language switch goes to the wrong file | The page slug is missing from `$Pages`, or the `ur/` directory was not generated. |
| Pages workflow fails at build | Check the `pwsh` step log; run the script locally with PowerShell 7. |
| Pages shows 404 after deploy | Confirm Pages source is GitHub Actions and the workflow’s deploy job succeeded. |
| Contact details still say pending | `supportEmail`/`privacyEmail` are empty, or the build was not re-run after editing config. |
| Search Console cannot verify | The verification file is not at the site root or the meta token is wrong; confirm the live HTML. |
| OAuth says “Domain not found” | The `github.io` host may not be accepted as an authorized domain; see the OAuth guide. |

---

## 11. Security rules for this repository

- Everything here is public. Never commit tokens, API keys, keystores, passwords, `.env` files, private certificates or user data.
- The website has no backend and no form service.
- Do not add third-party scripts without a privacy review.
- Keep the `static/` folder limited to public verification files and other intentionally public assets.
- Do not copy Android source, signing material or private configuration into this repository.

---

## 12. Pre-publish checklist

- [ ] Contact emails configured and tested.
- [ ] Privacy, terms and deletion pages accurate in both languages.
- [ ] Google integration scope table matches the app.
- [ ] No claim of Google verification, Play availability or iOS availability that is untrue.
- [ ] All internal links resolve; no unresolved `{{TOKEN}}`.
- [ ] Mobile and desktop layouts checked.
- [ ] Urdu RTL checked, including navigation and tables.
- [ ] Reduced-motion and keyboard focus checked.
- [ ] `sitemap.xml`, `robots.txt` and canonical URLs correct.
- [ ] No secrets, no personal data, no fabricated screenshots.
