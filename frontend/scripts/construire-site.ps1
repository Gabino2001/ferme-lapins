# Construit le site complet : page d'accueil (landing) à la racine + application Flutter dans /app/
# Utilisation (depuis n'importe où) :  .\frontend\scripts\construire-site.ps1
# Le dossier frontend\site contient la landing à la racine et Flutter dans /app/.
param([string]$Api = "https://ferme-lapins.onrender.com")
$ErrorActionPreference = "Stop"
$depot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$frontend = Join-Path $depot "frontend"
$site = Join-Path $frontend "site"

Push-Location $frontend
try {
    flutter build web --release --pwa-strategy=offline-first --base-href /app/ --dart-define="API_URL=$Api"
    if ($LASTEXITCODE -ne 0) { throw "La compilation Flutter a échoué" }
} finally {
    Pop-Location
}

$siteParent = (Resolve-Path $frontend).Path
$siteTarget = [System.IO.Path]::GetFullPath($site)
if (-not $siteTarget.StartsWith($siteParent, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Le dossier de sortie est hors de frontend : $siteTarget"
}
if (Test-Path $site) { Remove-Item -LiteralPath $site -Recurse -Force }
New-Item -ItemType Directory -Force "$site\app" | Out-Null
Copy-Item -Recurse "$frontend\build\web\*" "$site\app"
Copy-Item -Recurse "$frontend\landing\*" $site
if (Test-Path "$site\app\vercel.json") { Remove-Item "$site\app\vercel.json" }   # seul vercel.json de la racine compte

Write-Host ""
Write-Host "Site prêt dans : $site"
Write-Host "Glisse le dossier frontend\site dans Vercel Drop pour le publier."
