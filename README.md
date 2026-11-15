# Ranjana Group — Corporate Website (Flutter Web)

B2B corporate and product-catalogue website for Ranjana Group (used oil
re-refining and refined oil products).

## Toolchain

- Flutter 3.41.5 (stable), Dart 3.11.3
- Riverpod (DI/state), GoRouter (routing), Dio (future API), url_launcher, `web`

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter build web --release
```

## Project structure

```
lib/
  app/        app root, theme (design tokens), router (Phase 2)
  core/       constants, responsive utilities, errors, network, utils, shared widgets
  features/   feature-first modules (data / domain / presentation where needed)
test/         mirrors lib/; test/helpers/responsive_harness.dart = layout checks
              at 320–1920px, portrait/landscape, 1x/2x text scale
```

## Content rules (mandatory)

- **No invented company facts.** All business data lives in
  `lib/core/constants/company_info.dart`. Unknown values are `null` and render
  as `PLACEHOLDER — BUSINESS DATA REQUIRED`.
- Sample products and news are labelled **DEMO DATA** in the UI.
- Certifications are only shown once verified documents are supplied.
- The enquiry form uses a mock submission and tells the user explicitly that
  nothing was sent, until a real backend is connected.

## Design tokens

- Colours: `lib/app/theme/app_colors.dart` (contrast verified by tests).
  Raw gold `#C99A3B` is for fills/accents only, never text on light
  backgrounds — use `AppColors.goldText`.
- Typography: Montserrat (headings) + Inter (body), bundled in `assets/fonts`
  (SIL OFL), responsive sizes per breakpoint.
- Brand icons (social media, WhatsApp): Font Awesome Free, CC BY 4.0 — see
  `THIRD_PARTY_NOTICES.md`.
- Breakpoints: xs <375, mobile <600, tablet <1024, laptop <1440,
  desktop <1920, xl ≥1920.

## Social media & WhatsApp configuration

- WhatsApp number: `CompanyInfo.whatsappNumber` (international format,
  e.g. `+91 …`); default chat message: `lib/core/constants/whatsapp_config.dart`.
- Social profile URLs: `lib/core/constants/social_links.dart`.
- Until verified values are entered, production builds hide the floating
  WhatsApp button and all social icons; preview builds
  (`--dart-define=PREVIEW_UNVERIFIED=true`) show disabled, labelled
  placeholders.

## Hosting

Firebase Hosting configuration is isolated in `hosting/firebase/` (see its README). Build with `./hosting/firebase/build.ps1`. Nothing is deployed automatically.

