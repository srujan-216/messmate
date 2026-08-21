# MessMate Flutter Web PWA - Build Script (Windows)
# =================================================
#
# Usage: .\build-pwa.ps1 -Target firebase
#        .\build-pwa.ps1 -Target render

param(
    [string]$Target = "firebase"
)

$ErrorActionPreference = "Stop"

Write-Host "🚀 MessMate Flutter Web PWA - Build Script" -ForegroundColor Cyan
Write-Host "===========================================" -ForegroundColor Cyan
Write-Host ""

# Functions for colored output
function Write-Success {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor Green
}

function Write-Error {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor Red
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor Yellow
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ️  $Message" -ForegroundColor Blue
}

# Pre-build checks
Write-Host "📋 Pre-build Checks" -ForegroundColor Cyan
Write-Host "===================" -ForegroundColor Cyan

# Check Flutter
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    Write-Success "Flutter installed: $flutterVersion"
}
catch {
    Write-Error "Flutter not found!"
    Write-Host "Install Flutter: https://flutter.dev/docs/get-started/install"
    exit 1
}

# Check if web is enabled
$flutterConfig = flutter config
if ($flutterConfig -match "enable_web: true") {
    Write-Success "Web support enabled"
}
else {
    Write-Warning "Web support not enabled"
    Write-Host "Enabling web support..."
    flutter config --enable-web
    Write-Success "Web support enabled"
}

# Check icons
if (-not (Test-Path "web/icons/Icon-192.png") -or -not (Test-Path "web/icons/Icon-512.png")) {
    Write-Warning "PWA icons not found!"
    Write-Host ""
    Write-Host "Please create icons in web/icons/ directory:" -ForegroundColor Yellow
    Write-Host "  - Icon-192.png (192x192)" -ForegroundColor Yellow
    Write-Host "  - Icon-512.png (512x512)" -ForegroundColor Yellow
    Write-Host "  - Icon-180.png (180x180)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Option 1: Use https://www.favicon-generator.org/" -ForegroundColor Yellow
    Write-Host "Option 2: Run: python scripts/generate_icons.py" -ForegroundColor Yellow
    exit 1
}
Write-Success "PWA icons found"

Write-Host ""
Write-Host "🧹 Cleaning" -ForegroundColor Cyan
Write-Host "==========" -ForegroundColor Cyan

flutter clean
Write-Success "Clean complete"

Write-Host ""
Write-Host "🔨 Building Web Release" -ForegroundColor Cyan
Write-Host "======================" -ForegroundColor Cyan

flutter build web --release

if ($LASTEXITCODE -ne 0) {
    Write-Error "Build failed!"
    exit 1
}

Write-Success "Build complete"

Write-Host ""
Write-Host "📊 Build Output" -ForegroundColor Cyan
Write-Host "===============" -ForegroundColor Cyan

$buildSize = (Get-ChildItem -Path "build/web" -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "Build directory size: $([Math]::Round($buildSize, 2)) MB"
Write-Host ""

# Deployment
switch ($Target.ToLower()) {
    "firebase" {
        Write-Host "🔥 Deploying to Firebase" -ForegroundColor Cyan
        Write-Host "=======================" -ForegroundColor Cyan

        try {
            firebase deploy
            Write-Success "Deployed to Firebase"
        }
        catch {
            Write-Warning "Firebase CLI not found or deploy failed"
            Write-Host "Install: npm install -g firebase-tools"
            Write-Host "Then run: firebase deploy"
        }
    }

    "render" {
        Write-Host "🎨 Ready for Render" -ForegroundColor Cyan
        Write-Host "==================" -ForegroundColor Cyan
        Write-Host "Push to GitHub to auto-deploy:"
        Write-Host "  git add -A"
        Write-Host "  git commit -m 'Build: Flutter Web PWA'"
        Write-Host "  git push origin main"
    }

    default {
        Write-Warning "Unknown deployment target: $Target"
        Write-Host "Usage: .\build-pwa.ps1 -Target firebase"
        Write-Host "       .\build-pwa.ps1 -Target render"
    }
}

Write-Host ""
Write-Host "✅ BUILD COMPLETE!" -ForegroundColor Green
Write-Host ""
Write-Host "📱 Your PWA is ready!"
Write-Host "Test locally:"
Write-Host "  cd build\web"
Write-Host "  python -m http.server"
Write-Host "  Visit: http://localhost:8000"
Write-Host ""
