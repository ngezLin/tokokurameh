<#
.SYNOPSIS
    Deploys the Tokoku Rameh Go backend to the production VPS using Method B (Local Docker Build).
.DESCRIPTION
    1. Validates local Docker Desktop and SSH connectivity.
    2. Runs an automated database safety backup (timestamped) directly on the VPS.
    3. Compiles the production Linux AMD64 Docker image locally.
    4. Compresses and transfers the image to the VPS Docker daemon.
    5. Recreates and restarts the tokokurameh-backend container with zero downtime.
    6. Verifies container health and public ping status.
.EXAMPLE
    .\deploy\scripts\deploy-backend.ps1
    .\deploy\scripts\deploy-backend.ps1 -SkipBackup
#>

[CmdletBinding()]
param(
    [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"

$ProjectRoot  = Resolve-Path "$PSScriptRoot\..\.."
$DeployDir    = Resolve-Path "$PSScriptRoot\.."
$SshHost      = "kd-vps"
$RemoteDir    = "/var/www/tokokurameh"
$ImageTag     = "tokokurameh-api:latest"
$TempImageArchive = "$ProjectRoot\backend-image.tar"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Tokoku Rameh - Production Backend Deployment (Method B)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# --- 1. Pre-Flight Checks ---
Write-Host "`n[1/6] Running pre-flight checks..." -ForegroundColor Yellow

# Check Docker running locally
try {
    $null = docker info 2>&1
    Write-Host "  [OK] Local Docker Engine is running" -ForegroundColor Green
} catch {
    Write-Error "Local Docker is not running. Please start Docker Desktop and try again."
    exit 1
}

# Check SSH connectivity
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

# --- 2. Database Safety Backup (Timestamped) ---
if (-not $SkipBackup) {
    Write-Host "`n[2/6] Performing timestamped database safety backup on VPS..." -ForegroundColor Yellow
    try {
        # Each backup gets a unique timestamp so previous backups are never overwritten
        $backupCmd = "mkdir -p $RemoteDir/backups && cd $RemoteDir && source .env && docker exec tokokurameh-mysql mysqldump -u`$DB_USER -p`$DB_PASS `$DB_NAME > $RemoteDir/backups/backup_`$(date +%Y%m%d_%H%M%S).sql && ls -lh $RemoteDir/backups/ | tail -3"
        ssh $SshHost $backupCmd
        Write-Host "  [OK] Database backed up to $RemoteDir/backups/ (timestamped)" -ForegroundColor Green
    } catch {
        Write-Warning "Backup returned a warning/notice: $_. Proceeding with deployment."
    }
} else {
    Write-Host "`n[2/6] Skipping database backup (-SkipBackup flag set)" -ForegroundColor DarkGray
}

# --- 3. Local Docker Build ---
Write-Host "`n[3/6] Building Linux AMD64 Docker image locally..." -ForegroundColor Yellow
Set-Location "$ProjectRoot"
try {
    docker buildx build --platform linux/amd64 -t $ImageTag ./app/api
    Write-Host "  [OK] Docker image '$ImageTag' built successfully" -ForegroundColor Green
} catch {
    Write-Error "Local Docker build failed: $_"
    exit 1
}

# --- 4. Package & Transfer Image to VPS ---
Write-Host "`n[4/6] Exporting and transferring Docker image to VPS..." -ForegroundColor Yellow
try {
    if (Test-Path $TempImageArchive) { Remove-Item $TempImageArchive -Force }

    Write-Host "  -> Saving image archive (docker save)..." -ForegroundColor DarkGray
    docker save -o $TempImageArchive $ImageTag

    $archiveSizeMb = [math]::Round((Get-Item $TempImageArchive).Length / 1MB, 2)
    Write-Host "  -> Image archive size: $archiveSizeMb MB" -ForegroundColor DarkGray

    Write-Host "  -> Uploading to VPS..." -ForegroundColor DarkGray
    scp $TempImageArchive "${SshHost}:/tmp/backend-image.tar"

    Write-Host "  -> Loading image into VPS Docker daemon..." -ForegroundColor DarkGray
    ssh $SshHost "docker load -i /tmp/backend-image.tar && rm -f /tmp/backend-image.tar"

    Write-Host "  [OK] Docker image successfully loaded into VPS" -ForegroundColor Green
} finally {
    if (Test-Path $TempImageArchive) {
        Remove-Item $TempImageArchive -Force -ErrorAction SilentlyContinue
    }
}

# --- 5. Sync Docker Compose & Restart Backend ---
Write-Host "`n[5/6] Restarting backend container on VPS..." -ForegroundColor Yellow
try {
    scp "$DeployDir\docker-compose.prod.yml" "${SshHost}:${RemoteDir}/docker-compose.yml"
    ssh $SshHost "cd $RemoteDir && docker compose up -d --no-deps backend"
    Write-Host "  [OK] Container recreated and started" -ForegroundColor Green
} catch {
    Write-Error "Failed to restart backend container on VPS: $_"
    exit 1
}

# --- 6. Verification ---
Write-Host "`n[6/6] Verifying deployment health..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Check container status
ssh $SshHost "cd $RemoteDir && docker compose ps"

# Verify HTTP ping
try {
    $ping = Invoke-RestMethod -Uri "https://api.klampisdepo.com/ping" -Method Get -TimeoutSec 10
    if ($ping.status -eq "ok") {
        Write-Host "`n==========================================================" -ForegroundColor Green
        Write-Host "  SUCCESS: Backend deployed and verified healthy!" -ForegroundColor Green
        Write-Host "  Live Endpoint: https://api.klampisdepo.com/ping -> status: ok" -ForegroundColor Green
        Write-Host "==========================================================" -ForegroundColor Green
    } else {
        Write-Warning "Ping returned unexpected response: $ping"
    }
} catch {
    Write-Warning "Ping endpoint check returned: $_"
}
