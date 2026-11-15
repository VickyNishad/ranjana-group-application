# Firebase Hosting (isolated)

Everything Firebase-specific lives in this folder. The Flutter app itself has
no Firebase dependency, so switching hosts means replacing only this folder.

| File | Purpose |
|---|---|
| `firebase.json` | Clean URLs (static page per route), security headers (CSP etc.), caching |
| `.firebaserc.example` | Project alias template — **placeholder project id** |
| `build.ps1` / `build.sh` | Production build, staged into `public/` (git-ignored) |

## Build (local, safe)

```powershell
./hosting/firebase/build.ps1
# with the production domain once chosen (enables canonical URLs):
$env:SITE_URL = 'https://www.<your-domain>'; ./hosting/firebase/build.ps1
```

The build uses:
- `--no-web-resources-cdn`: the rendering engine (CanvasKit) is served from
  this site instead of Google's CDN.
- `--csp`: no dynamic code evaluation, so the strict Content-Security-Policy
  in `firebase.json` works.

## Preview locally (no login, no Firebase project)

```powershell
cd hosting/firebase
firebase emulators:start --only hosting --project demo-ranjana
```

`demo-` project ids run entirely offline.

## Deploy — NOT done; requires explicit approval

Prerequisites the business must provide/approve first:
1. A Firebase project (Spark/free plan is sufficient for static hosting;
   no billing account needed).
2. Copy `.firebaserc.example` to `.firebaserc` and set the real project id.
3. Production domain (optional) and DNS access, then rebuild with `SITE_URL`.
4. Verified business data replacing placeholders.

Then, from this folder: `firebase deploy --only hosting`.

## Notes

- **Static pages (Phase 7):** the build script runs
  `tool/seo/generate_static_pages.dart`, which writes one HTML file per route
  (`products.html`, `products/base-oil.html`, …) with its own title,
  description, robots, Open Graph and crawlable links, plus `robots.txt`
  (and `sitemap.xml` + canonical URLs when `SITE_URL` is set). With
  `cleanUrls`, `/products` serves `products.html`; unknown URLs get
  `404.html` with a real **HTTP 404**. Demo news articles are `noindex`.
- **Caching:** HTML/JS/JSON and the engine are `no-cache` (revalidated with
  ETags on each visit, so a new release is picked up immediately); images,
  fonts and icons are cached for one day because their file names are not
  content-hashed.
- **CSP:** `https://fonts.gstatic.com` is allowed only for Flutter's
  fallback fonts. Verified in Chrome: the only off-origin request is the
  Flutter engine's default Roboto fallback font (one small `.woff2`). It
  can be self-hosted later (engine `fontFallbackBaseUrl`) if no third-party
  requests at all are required, e.g. for privacy policy reasons.
