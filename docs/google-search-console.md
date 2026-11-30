# Google Search Console Domain Verification

**Site:** https://abdullahbinzafar329-collab.github.io/  
**Host:** GitHub Pages user site  
**Status:** property not yet added; verification not yet performed

---

## 1. Property type

Use a **URL-prefix property**:

```text
https://abdullahbinzafar329-collab.github.io/
```

Do **not** use a Domain property for this host. A Domain property requires DNS ownership of the domain, and `github.io` is controlled by GitHub, not by the developer.

A URL-prefix property verifies the exact URL prefix. It does **not** establish ownership of the whole `github.io` domain. That distinction matters for Google OAuth’s Authorized domains field (see section 5).

---

## 2. Supported verification methods

For a GitHub Pages URL-prefix property, the practical methods are:

1. **HTML file upload** (recommended).
2. **HTML meta tag**.
3. Google Analytics / Google Tag Manager — not applicable; the site uses no analytics.
4. DNS — not available for this host.

### Method A — HTML file (recommended)

1. In Search Console, add the property and choose **HTML file**.
2. Download the genuine verification file Google supplies. It will be named something like `google<hash>.html`.
3. Place the file in this repository’s `static/` directory.
4. Run the site build. The file is copied to the root of `_site/`.
5. Commit and push to `main`. The Pages workflow deploys it.
6. Open `https://abdullahbinzafar329-collab.github.io/<filename>.html` and confirm it is publicly reachable.
7. Return to Search Console and click **Verify**.

Do not rename the file, edit its contents, or invent a verification token.

### Method B — HTML meta tag

1. In Search Console, choose **HTML tag** and copy only the `content` value of the meta tag.
2. Put that value in `config/site.config.json`:

```json
"searchConsoleVerification": "the-value-google-gave-you"
```

3. Rebuild, commit and push.
4. Confirm the meta tag is present in the deployed HTML source, for example:

```html
<meta name="google-site-verification" content="...">
```

5. Return to Search Console and click **Verify**.

The builder adds the meta tag to every page when the config value is non-empty.

---

## 3. Ownership and account association

The Google account that verifies the property should be the same account, or an owner/editor of the Google Cloud project used for the OAuth client. Google’s brand-verification guidance requires this association. If the site is verified under a different account, add the project owner as an owner or editor of the Search Console property.

---

## 4. What to verify after deployment

- [ ] `https://abdullahbinzafar329-collab.github.io/` returns HTTP 200 over HTTPS.
- [ ] The verification file or meta tag is present on the deployed site.
- [ ] `robots.txt` does not block the verification path.
- [ ] The property shows **Verified** in Search Console.
- [ ] `sitemap.xml` is submitted (optional but useful).
- [ ] The Urdu pages and legal pages are indexable.

The repository already contains `robots.txt` with `Allow: /` and a sitemap reference.

---

## 5. GitHub Pages and Google OAuth Authorized domains

This is the important limitation:

- Search Console can verify `https://abdullahbinzafar329-collab.github.io/`.
- Google Auth Platform’s **Authorized domains** field expects a domain you can verify as a top private domain. Google’s brand-verification documentation says that a homepage at `https://sub.example.com/product` requires verifying `example.com`.
- `github.io` is a public suffix. Google’s guidance warns against hosting the homepage/privacy policy on a third-party platform where subdomain ownership cannot be verified, and recent reports show “Domain not found” for `*.github.io` in Auth Platform.
- Therefore, successful Search Console verification may still not make `abdullahbinzafar329-collab.github.io` acceptable as an OAuth authorized domain.

**Do not claim the authorized domain is accepted until the Google Auth Platform accepts it.** This is a separate check that requires access to the Cloud project.

If Google rejects the hostname, the options are:

1. use a custom domain with GitHub Pages (not purchased in this task), verify it in Search Console, update `baseUrl` in the config, and update the OAuth branding fields; or
2. defer OAuth verification and keep the free GitHub Pages site.

---

## 6. If a custom domain is added later

1. Buy/obtain the domain with explicit owner approval.
2. Add the domain to GitHub Pages (repository **Settings → Pages → Custom domain**).
3. Create the DNS records GitHub specifies; enable **Enforce HTTPS**.
4. Add a `CNAME` file at the site root through `static/` if required by the deployment method.
5. Update `baseUrl` in `config/site.config.json` to the new origin.
6. Rebuild, deploy, and verify every canonical URL and the sitemap.
7. Add and verify the domain in Search Console (Domain property or URL-prefix).
8. Update Google Auth Platform homepage, privacy policy, terms and authorized domain.
9. Re-run brand verification.

The site uses root-absolute links, so it works on a custom domain without redesign. Only the config base URL and the OAuth/branding values need updating.

---

## 7. Current status

| Item | Status |
|---|---|
| Search Console property | Not added |
| Verification file / meta tag | Not supplied |
| Ownership verification | Not performed |
| Authorized domain acceptance by Google Auth Platform | Not tested; high risk |
| Sitemap submitted | Not submitted |
