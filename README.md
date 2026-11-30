# Biyas Planner — Official Website

The official public website for **Biyas Planner**, an offline-first Android planner for productivity, personal finances, faith and everyday organization.

- **Live site:** https://abdullahbinzafar329-collab.github.io/
- **Languages:** English (default) and Urdu with a right-to-left layout
- **Hosting:** GitHub Pages, free static hosting
- **Design:** Premium Glass, derived from the app's own rose, blush, porcelain and champagne palette
- **No backend, no database, no analytics, no paid services**

This repository is separate from the Android and iOS application repositories. It does not contain application source code, signing material, API credentials or private configuration.

---

## Structure

```text
.
├─ config/site.config.json       # the single place to set contact details and links
├─ content/
│  ├─ en/                        # English page bodies
│  └─ ur/                        # Urdu page bodies
├─ templates/layout.html         # shared head, header, footer
├─ assets/
│  ├─ css/site.css               # design system
│  ├─ js/site.js                 # navigation, reveals, language preference
│  ├─ fonts/                     # self-hosted variable fonts (OFL)
│  └─ img/                       # logo, icons, social image, app artwork
├─ tools/build.ps1               # static site builder
├─ static/                       # files copied verbatim to the site root
├─ docs/                         # OAuth, Play and maintenance documentation
└─ .github/workflows/pages.yml   # build and deploy to GitHub Pages
```

The build writes to `_site/`, which is generated and not committed.

---

## Build locally

Windows PowerShell 5.1 or PowerShell 7:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
```

or, where the execution policy already allows scripts:

```powershell
pwsh ./tools/build.ps1
```

Open `_site/index.html` directly, or serve the folder:

```powershell
python -m http.server 8080 --directory _site
```

The site uses root-absolute links (`/features.html`) because it is hosted at the root of a GitHub Pages user site. For local file preview, a local web server is recommended.

---

## Configure the site

Edit **`config/site.config.json`** only. The build injects these values into every page.

| Field | Purpose |
|---|---|
| `developerDisplayName` | Public developer name. Leave blank to use “the independent developer of Biyas Planner”. |
| `supportEmail` | General support address. |
| `privacyEmail` | Privacy and data-request address. |
| `generalEmail` | Optional general enquiries address. |
| `securityEmail` | Security-disclosure address. |
| `playStoreUrl` | Official Google Play URL. Leave blank until the listing is public. |
| `androidReleaseStatus` | Informational status. |
| `androidVersion`, `androidVersionCode` | Version shown on the site. |
| `privacyEffective`, `termsEffective`, `lastUpdated` | Policy dates. |
| `searchConsoleVerification` | Google Search Console meta-tag token, if that method is used. |
| `analytics` | Left disabled; no analytics provider is bundled. |

**Do not put secrets in this file.** Everything in this repository is public and browser-delivered.

After editing, rebuild and commit. The GitHub Actions workflow rebuilds and deploys on every push to `main`.

### Contact fields

If `supportEmail` or `privacyEmail` is empty, the site shows a clearly labelled “configuration notice” and “pending configuration” labels. This is deliberate: no email address is invented. Complete these fields before submitting the site for Google OAuth brand verification or using it as the Play Store support/privacy contact.

---

## Deployment

The workflow `.github/workflows/pages.yml`:

1. checks out the repository;
2. runs the PowerShell builder;
3. uploads `_site/` as a Pages artifact;
4. deploys it to GitHub Pages.

Repository **Settings → Pages → Build and deployment → Source** must be set to **GitHub Actions**. The workflow can also be run manually with `workflow_dispatch`.

HTTPS is provided by GitHub Pages. There is no server to maintain.

---

## Editing pages

Each page has a body fragment in `content/en/` and `content/ur/`, named for its slug (`index.html`, `features.html`, `privacy.html`, and so on). `templates/layout.html` provides the shared document, header, footer and icon sprite.

The builder handles:

- `<html lang>` / `dir`;
- canonical, hreflang and Open Graph metadata;
- navigation and footer links in the correct language;
- self-hosted font preloads;
- structured data;
- `sitemap.xml` and `robots.txt`.

To add a page:

1. create the EN and UR bodies;
2. add the slug and metadata to the `$Pages` array in `tools/build.ps1`;
3. add it to the navigation or footer arrays if needed;
4. rebuild and check the generated links.

---

## Languages

- English is the default language for first-time visitors.
- Urdu pages live under `/ur/` with `lang="ur"` and `dir="rtl"`.
- Legal pages are static and complete without JavaScript.
- The language switch stores a preference in `localStorage`; it does not force a redirect.
- Urdu typography uses self-hosted Noto Nastaliq Urdu for display and Noto Naskh Arabic for body text.

---

## Google Search Console

1. Add a **URL-prefix** property: `https://abdullahbinzafar329-collab.github.io/`.
2. Choose the HTML-file method or the meta-tag method.
3. For the meta tag, set `searchConsoleVerification` in the config.
4. For the HTML file, place the genuine file supplied by Google in `static/`. The builder copies it to the site root. Do not invent a filename or token.
5. Rebuild, push, deploy, then verify in Search Console.

A **Domain** property (DNS) is not available for a `github.io` host. See `docs/google-search-console.md` for the authorized-domain caveat.

---

## Application preservation

This repository was created and is maintained without modifying the Android or iOS application repositories. It copies only public-facing branding and artwork needed for the website. No application signing keys, credentials, private source or user data are included.

## Licence

Website source © the Biyas Planner developer. Brand assets are part of the Biyas Planner application. Fonts are licensed under the SIL Open Font License; see `assets/fonts/OFL-*.txt`.
