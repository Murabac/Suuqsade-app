# Build Flutter web app
param(
    [ValidateSet("netlify", "bluehost")]
    [string]$Profile = "netlify"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if ($Profile -eq "netlify") {
    $ApiBaseUrl = "https://suuqsade.abdirahmaan.dev"
    $BaseHref = "/"
    $LiveUrl = "https://suuqsade.abdirahmaan.dev/"
} else {
    $ApiBaseUrl = "http://suuqsade.dispatchagency1.com/public"
    $BaseHref = "/public/app/"
    $LiveUrl = "http://suuqsade.dispatchagency1.com/public/app/"
}

Write-Host "Building Suuqsade web ($Profile)"
Write-Host "API base URL: $ApiBaseUrl"
Write-Host "Base href:    $BaseHref"
Write-Host "Live URL:     $LiveUrl"
Write-Host ""

flutter pub get
flutter build web --release `
    --base-href=$BaseHref `
    --dart-define=API_BASE_URL=$ApiBaseUrl

$src = Join-Path $PSScriptRoot "build\web"
$dest = Join-Path $PSScriptRoot "dist\web"

if (Test-Path $dest) {
    Remove-Item $dest -Recurse -Force
}
Copy-Item $src $dest -Recurse -Force
Copy-Item (Join-Path $PSScriptRoot "netlify.toml") $dest -Force

Write-Host ""
Write-Host "Done!"
Write-Host "Deploy folder: dist\web\"
Write-Host "Netlify: upload dist\web or set publish directory to dist/web"
Write-Host "Live URL: $LiveUrl"
