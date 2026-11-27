# Builds the PRODUCTION site and stages it for Firebase Hosting.
# It does NOT deploy. Deploying is a separate, manual, approved step.
#
#   ./hosting/firebase/build.ps1                     # no canonical URLs
#   $env:SITE_URL = 'https://www.example.com'; ./hosting/firebase/build.ps1
$ErrorActionPreference = 'Stop'
$hostingDir = $PSScriptRoot
$root = Resolve-Path (Join-Path $hostingDir '..\..')
Push-Location $root
try {
  # Start from an empty build\web: an incremental build over output from a
  # different configuration can skip web files (favicon, manifest, service
  # worker).
  $buildWeb = Join-Path $root 'build\web'
  if (Test-Path $buildWeb) { Remove-Item -Recurse -Force $buildWeb -Confirm:$false }
  # --wasm: Chrome/Edge get the faster-starting WebAssembly build (measured:
  # Lighthouse mobile blocking time 1252 ms -> 611 ms); other browsers fall
  # back to the JavaScript build automatically.
  $flutterArgs = @('build', 'web', '--release', '--no-web-resources-cdn', '--csp', '--wasm')
  if ($env:SITE_URL) { $flutterArgs += "--dart-define=SITE_URL=$($env:SITE_URL)" }
  # Careers form email (EmailJS): public IDs only, see docs/careers-emailjs-setup.md.
  foreach ($name in 'EMAILJS_SERVICE_ID', 'EMAILJS_TEMPLATE_ID', 'EMAILJS_PUBLIC_KEY', 'EMAILJS_QUOTE_TEMPLATE_ID', 'EMAILJS_ENQUIRY_TEMPLATE_ID', 'EMAILJS_MAX_RESUME_KB') {
    $value = [Environment]::GetEnvironmentVariable($name)
    if ($value) { $flutterArgs += "--dart-define=$name=$value" }
  }
  # Never PREVIEW_UNVERIFIED here: production hides unverified content.
  # Native stderr (informational messages) must not abort the script in
  # Windows PowerShell 5.1; success is judged by the exit code.
  $ErrorActionPreference = 'Continue'
  & flutter @flutterArgs 2>&1 | ForEach-Object { "$_" }
  $ErrorActionPreference = 'Stop'
  if ($LASTEXITCODE -ne 0) { throw "flutter build failed ($LASTEXITCODE)" }

  # Phase 7: static, crawlable HTML per route (+ robots.txt, sitemap.xml).
  $seoArgs = @('run', 'tool/seo/generate_static_pages.dart', 'build/web')
  if ($env:SITE_URL) { $seoArgs += "--site-url=$($env:SITE_URL)" }
  $ErrorActionPreference = 'Continue'
  & dart @seoArgs 2>&1 | ForEach-Object { "$_" }
  $ErrorActionPreference = 'Stop'
  if ($LASTEXITCODE -ne 0) { throw "static page generation failed ($LASTEXITCODE)" }

  $public = Join-Path $hostingDir 'public'
  if (Test-Path $public) { Remove-Item -Recurse -Force $public -Confirm:$false }
  Copy-Item -Recurse (Join-Path $root 'build\web') $public
  Write-Host "Staged production build in $public"
} finally {
  Pop-Location
}
