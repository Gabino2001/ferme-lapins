# Construit le site complet : page d'accueil (landing) à la racine + application Flutter dans /app/
# Utilisation (depuis n'importe où) :  .\scripts\construire-site.ps1
# Puis :  cd site ; vercel --prod
param([string]$Api = "https://ferme-lapins.onrender.com")
$ErrorActionPreference = "Stop"
$racine = Split-Path -Parent $PSScriptRoot

Push-Location "$racine\frontend"
flutter build web --release --pwa-strategy=offline-first --base-href /app/ --dart-define=API_URL=$Api
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "La compilation Flutter a échoué" }
Pop-Location

$site = "$racine\site"
if (Test-Path $site) { Remove-Item -Recurse -Force $site }
New-Item -ItemType Directory -Force "$site\app" | Out-Null
Copy-Item -Recurse "$racine\frontend\build\web\*" "$site\app"
Copy-Item -Recurse "$racine\landing\*" $site
if (Test-Path "$site\app\vercel.json") { Remove-Item "$site\app\vercel.json" }   # seul vercel.json de la racine compte

Write-Host ""
Write-Host "Site prêt dans : $site"
Write-Host "Pour le tester en local :  cd site ; npx serve ."
Write-Host "Pour le publier        :  cd site ; vercel --prod"
