#!/usr/bin/env bash
# Builds the PRODUCTION site and stages it for Firebase Hosting.
# It does NOT deploy. Deploying is a separate, manual, approved step.
#
#   hosting/firebase/build.sh
#   SITE_URL=https://www.example.com hosting/firebase/build.sh
set -euo pipefail
hosting_dir="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$hosting_dir/../.." && pwd)"
cd "$root"
# Start from an empty build/web: an incremental build over output from a
# different configuration can skip web/ files (favicon, manifest, service
# worker).
rm -rf "$root/build/web"
args=(build web --release --no-web-resources-cdn --csp --wasm)
if [[ -n "${SITE_URL:-}" ]]; then args+=("--dart-define=SITE_URL=$SITE_URL"); fi
# Careers form email (EmailJS): public IDs only, see docs/careers-emailjs-setup.md.
for name in EMAILJS_SERVICE_ID EMAILJS_TEMPLATE_ID EMAILJS_PUBLIC_KEY EMAILJS_QUOTE_TEMPLATE_ID EMAILJS_ENQUIRY_TEMPLATE_ID EMAILJS_MAX_RESUME_KB; do
  if [[ -n "${!name:-}" ]]; then args+=("--dart-define=$name=${!name}"); fi
done
# Never PREVIEW_UNVERIFIED here: production hides unverified content.
flutter "${args[@]}"
# Phase 7: static, crawlable HTML per route (+ robots.txt, sitemap.xml).
seo_args=(run tool/seo/generate_static_pages.dart build/web)
if [[ -n "${SITE_URL:-}" ]]; then seo_args+=("--site-url=$SITE_URL"); fi
dart "${seo_args[@]}"
rm -rf "$hosting_dir/public"
cp -r "$root/build/web" "$hosting_dir/public"
echo "Staged production build in $hosting_dir/public"
