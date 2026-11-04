<#
.SYNOPSIS
    Compiles the Tokoku Rameh Flutter Android APK and uploads it to the production VPS.
.DESCRIPTION
    1. Sets up the unified D: drive pub cache to prevent Gradle cross-drive errors.
    2. Runs Flutter code generation (Freezed & Drift) if needed.
    3. Compiles the production release APK.
    4. Stops Gradle daemons after the build to release Java memory.
    5. Uploads app-release.apk to /var/www/tokokurameh/ on the VPS via scp.
    6. Verifies remote file size and permissions.
.EXAMPLE
    .\deploy\scripts\build-upload-apk.ps1
    .\deploy\scripts\build-upload-apk.ps1 -RunCodeGen
    .\deploy\scripts\build-upload-apk.ps1 -SkipUpload
#>

[CmdletBinding()]
param(
    [switch]$RunCodeGen,
    [switch]$SkipUpload
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Resolve-Path "$PSScriptRoot\..\.."
$MobileDir   = "$ProjectRoot\app\mobile"
$PubCacheDir = "$ProjectRoot\.pub-cache"
$SshHost     = "root@202.10.40.209"
$RemotePath  = "/var/www/tokokurameh/app-release.apk"
$ApkPath     = "$MobileDir\build\app\outputs\flutter-apk\app-release.apk"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Tokoku Rameh - Mobile APK Build & VPS Upload" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# --- 1. Pre-Flight Checks ---
Write-Host "`n[1/5] Checking environment & SSH connectivity..." -ForegroundColor Yellow

if (-not (Test-Path "$MobileDir\pubspec.yaml")) {
    Write-Error "Mobile directory not found at: $MobileDir"
    exit 1
}

try {
    $null = flutter --version 2>&1
    Write-Host "  [OK] Flutter SDK detected" -ForegroundColor Green
} catch {
    Write-Error "Flutter is not found on PATH. Please ensure Flutter is installed and configured."
    exit 1
}

if (-not $SkipUpload) {
    try {
        $sshCheck = ssh $SshHost "echo connected" 2>&1
        if ($sshCheck -match "connected") {
            Write-Host "  [OK] SSH connectivity to $SshHost verified" -ForegroundColor Green
        } else {
            throw $sshCheck
        }
    } catch {
        Write-Error "Failed to connect to $SshHost via SSH: $_"
        exit 1
    }
}

# --- 2. Environment Setup ---
Write-Host "`n[2/5] Setting up Pub cache on D: drive..." -ForegroundColor Yellow
$env:PUB_CACHE = $PubCacheDir
Write-Host "  [OK] PUB_CACHE set to: $env:PUB_CACHE" -ForegroundColor Green

Set-Location $MobileDir

# --- 3. Optional Code Generation ---
if ($RunCodeGen) {
    Write-Host "`n[3/5] Running Freezed & Drift code generator..." -ForegroundColor Yellow
    dart run build_runner build --delete-conflicting-outputs
    Write-Host "  [OK] Code generation complete" -ForegroundColor Green
} else {
    Write-Host "`n[3/5] Skipping code generation (pass -RunCodeGen if models changed)" -ForegroundColor DarkGray
}

# --- 4. Build Release APK ---
Write-Host "`n[4/5] Building production release APK..." -ForegroundColor Yellow
$pubspecContent = Get-Content "$MobileDir\pubspec.yaml" -Raw
$appVersion = "1.1.0"
if ($pubspecContent -match 'version:\s*([0-9]+\.[0-9]+\.[0-9]+)') {
    $appVersion = $Matches[1]
}
$buildDate = Get-Date -Format "ddMMyyyy"
Write-Host "  -> Version: v$appVersion | Build Date: $buildDate" -ForegroundColor Cyan
try {
    flutter build apk --release --dart-define=APP_VERSION=$appVersion --dart-define=BUILD_DATE=$buildDate
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter APK build failed with exit code $LASTEXITCODE."
    }
} finally {
    Write-Host "`nStopping Gradle daemons to release Java memory..." -ForegroundColor Yellow
    Push-Location "$MobileDir\android"
    try {
        & .\gradlew.bat --stop
        if ($LASTEXITCODE -ne 0) {
            throw "Gradle daemon shutdown failed with exit code $LASTEXITCODE."
        }
        Write-Host "  [OK] Gradle daemons stopped" -ForegroundColor Green
    } finally {
        Pop-Location
    }
}

if (-not (Test-Path $ApkPath)) {
    Write-Error "APK file was not created at expected location: $ApkPath"
    exit 1
}

$apkSizeMb = [math]::Round((Get-Item $ApkPath).Length / 1MB, 2)
Write-Host "  [OK] APK compiled successfully: $ApkPath ($apkSizeMb MB)" -ForegroundColor Green

# --- 5. Upload to VPS ---
if (-not $SkipUpload) {
    Write-Host "`n[5/5] Uploading APK to VPS ($($SshHost):$RemotePath)..." -ForegroundColor Yellow
    scp $ApkPath "${SshHost}:${RemotePath}"
    
    Write-Host "  -> Verifying remote file on VPS..." -ForegroundColor DarkGray
    $remoteCheck = ssh $SshHost "ls -lh $RemotePath"
    Write-Host "  $remoteCheck" -ForegroundColor DarkGray

    Write-Host "`n==========================================================" -ForegroundColor Green
    Write-Host "  SUCCESS: Tokoku Rameh APK deployed to VPS!" -ForegroundColor Green
    Write-Host "  Remote path: $RemotePath" -ForegroundColor Green
    Write-Host "==========================================================" -ForegroundColor Green
} else {
    Write-Host "`n[5/5] Upload skipped (-SkipUpload flag set)" -ForegroundColor DarkGray
}

Set-Location $ProjectRoot
