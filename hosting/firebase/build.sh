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
args=(build web --release --no-web-resources-cdn --csp)
if [[ -n "${SITE_URL:-}" ]]; then args+=("--dart-define=SITE_URL=$SITE_URL"); fi
# Never PREVIEW_UNVERIFIED here: production hides unverified content.
flutter "${args[@]}"
rm -rf "$hosting_dir/public"
cp -r "$root/build/web" "$hosting_dir/public"
echo "Staged production build in $hosting_dir/public"
