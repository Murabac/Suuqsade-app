# Build release APK for friend testing (WhatsApp share)
param(
    [string]$ApiBaseUrl = "http://suuqsade.dispatchagency1.com/public"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "Building Suuqsade beta APK"
Write-Host "API base URL: $ApiBaseUrl"
Write-Host "API endpoint: $ApiBaseUrl/api"
Write-Host ""

flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=$ApiBaseUrl

$apk = Join-Path $PSScriptRoot "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apk) {
    $dest = Join-Path $PSScriptRoot "dist\Suuqsade-beta.apk"
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    Copy-Item $apk $dest -Force
    Write-Host ""
    Write-Host "Done!"
    Write-Host "APK: $dest"
    Write-Host "Share this file on WhatsApp."
} else {
    Write-Error "Build finished but APK not found at $apk"
}
