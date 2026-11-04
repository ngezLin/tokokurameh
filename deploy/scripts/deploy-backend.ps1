<#
.SYNOPSIS
    Builds the Tokoku Rameh Go API locally and deploys the Linux binary over SSH.
.DESCRIPTION
    Builds a Linux AMD64 executable, backs up the Docker-hosted MySQL database,
    transfers the executable and systemd unit, restarts the API, and verifies health.
.EXAMPLE
    .\deploy\scripts\deploy-backend.ps1
    .\deploy\scripts\deploy-backend.ps1 -SkipBackup
#>

[CmdletBinding()]
param(
    [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Resolve-Path "$PSScriptRoot\..\.."
$SshHost = "root@202.10.40.209"
$BinaryPath = "$ProjectRoot\tokokurameh-api-linux-amd64"
$ServiceFile = "$PSScriptRoot\..\tokokurameh-api.service"
$ComposeFile = "$PSScriptRoot\..\docker-compose.prod.yml"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Tokoku Rameh - Production API Binary Deployment" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

Write-Host "`n[1/6] Running pre-flight checks..." -ForegroundColor Yellow
if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    throw "Go is required to build the API binary."
}
if (-not (Get-Command ssh -ErrorAction SilentlyContinue) -or
    -not (Get-Command scp -ErrorAction SilentlyContinue)) {
    throw "OpenSSH client commands 'ssh' and 'scp' are required."
}

$sshCheck = ssh $SshHost "echo connected" 2>&1
if ($LASTEXITCODE -ne 0 -or $sshCheck -notmatch "connected") {
    throw "Failed to connect to $SshHost via SSH: $sshCheck"
}
Write-Host "  [OK] SSH connectivity to $SshHost verified" -ForegroundColor Green

Write-Host "`n[2/6] Building Linux AMD64 API binary locally..." -ForegroundColor Yellow
$previousGoos = $env:GOOS
$previousGoarch = $env:GOARCH
$previousCgo = $env:CGO_ENABLED
try {
    $env:GOOS = "linux"
    $env:GOARCH = "amd64"
    $env:CGO_ENABLED = "0"
    Push-Location "$ProjectRoot\app\api"
    go build -trimpath -ldflags="-s -w" -o $BinaryPath .
    if ($LASTEXITCODE -ne 0) {
        throw "Go build failed."
    }
    Write-Host "  [OK] Linux API binary built" -ForegroundColor Green
} catch {
    if (Test-Path $BinaryPath) {
        Remove-Item $BinaryPath -Force
    }
    throw
} finally {
    Pop-Location
    $env:GOOS = $previousGoos
    $env:GOARCH = $previousGoarch
    $env:CGO_ENABLED = $previousCgo
}

if (-not $SkipBackup) {
    Write-Host "`n[3/6] Creating a timestamped backup of the Docker MySQL database..." -ForegroundColor Yellow
    $backupCommand = 'set -eu; cd /var/www/tokokurameh; backup=backups/backup_$(date +%Y%m%d_%H%M%S).sql; temporary=${backup}.partial; mkdir -p backups; trap ''rm -f $temporary'' EXIT; docker exec tokokurameh-mysql sh -c ''MYSQL_PWD="$MYSQL_PASSWORD" mysqldump --single-transaction --no-tablespaces -u"$MYSQL_USER" "$MYSQL_DATABASE"'' > $temporary; test -s $temporary; grep -q Dump $temporary; mv $temporary $backup; trap - EXIT; ls -lh $backup'
    ssh $SshHost $backupCommand
    if ($LASTEXITCODE -ne 0) {
        if (Test-Path $BinaryPath) {
            Remove-Item $BinaryPath -Force
        }
        throw "Database backup failed; deployment stopped. Use -SkipBackup only after arranging a backup."
    }
    Write-Host "  [OK] Database backup created" -ForegroundColor Green
} else {
    Write-Host "`n[3/6] Skipping database backup (-SkipBackup flag set)" -ForegroundColor DarkGray
}

Write-Host "`n[4/6] Transferring API binary and systemd unit..." -ForegroundColor Yellow
try {
    scp $BinaryPath "${SshHost}:/tmp/tokokurameh-api.new"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to transfer the API binary."
    }
    scp $ServiceFile "${SshHost}:/tmp/tokokurameh-api.service"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to transfer the systemd service unit."
    }
    scp $ComposeFile "${SshHost}:/tmp/tokokurameh-compose.yml"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to transfer the MySQL-only Compose file."
    }
} finally {
    if (Test-Path $BinaryPath) {
        Remove-Item $BinaryPath -Force
    }
}

Write-Host "`n[5/6] Installing the API binary and restarting systemd service..." -ForegroundColor Yellow
$installCommand = @'
set -eu
APP_DIR=/var/www/tokokurameh
SERVICE=tokokurameh-api
OLD_CONTAINER_RUNNING=false
OLD_CONTAINER_EXISTS=false
OLD_CONTAINER_RESTART_POLICY=
ROLLBACK_ENABLED=false
test -s /tmp/tokokurameh-api.new
test -r "$APP_DIR/.env"
install -o root -g root -m 644 /tmp/tokokurameh-compose.yml "$APP_DIR/docker-compose.yml"
if ! id tokokurameh >/dev/null 2>&1; then
    useradd --system --home-dir "$APP_DIR" --shell /usr/sbin/nologin tokokurameh
fi
install -d -o root -g root -m 755 "$APP_DIR/bin"
install -d -o tokokurameh -g tokokurameh -m 755 "$APP_DIR/uploads"
install -o root -g root -m 644 /tmp/tokokurameh-api.service /etc/systemd/system/tokokurameh-api.service
install -o root -g root -m 755 /tmp/tokokurameh-api.new "$APP_DIR/bin/tokokurameh-api.new"
if [ -f "$APP_DIR/bin/tokokurameh-api" ]; then
    cp -p "$APP_DIR/bin/tokokurameh-api" "$APP_DIR/bin/tokokurameh-api.previous"
fi
rollback() {
    result=$?
    if [ "$result" -ne 0 ] && [ "$ROLLBACK_ENABLED" = true ]; then
        systemctl stop "$SERVICE" >/dev/null 2>&1 || true
        if [ -f "$APP_DIR/bin/tokokurameh-api.previous" ]; then
            cp -p "$APP_DIR/bin/tokokurameh-api.previous" "$APP_DIR/bin/tokokurameh-api"
            systemctl restart "$SERVICE" >/dev/null 2>&1 || true
        elif [ "$OLD_CONTAINER_RUNNING" = true ]; then
            if [ -n "$OLD_CONTAINER_RESTART_POLICY" ]; then
                docker update --restart="$OLD_CONTAINER_RESTART_POLICY" tokokurameh-backend >/dev/null 2>&1 || true
            fi
            docker start tokokurameh-backend >/dev/null 2>&1 || true
        fi
    fi
    rm -rf /tmp/tokokurameh-uploads
    rm -f /tmp/tokokurameh-api.new /tmp/tokokurameh-api.service /tmp/tokokurameh-compose.yml
}
trap rollback EXIT
if docker inspect tokokurameh-backend >/dev/null 2>&1; then
    OLD_CONTAINER_EXISTS=true
    OLD_CONTAINER_RESTART_POLICY=$(docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' tokokurameh-backend)
    docker update --restart=no tokokurameh-backend
    if [ "$(docker inspect -f '{{.State.Running}}' tokokurameh-backend)" = "true" ]; then
        OLD_CONTAINER_RUNNING=true
        ROLLBACK_ENABLED=true
        docker stop tokokurameh-backend
    fi
    mkdir -p /tmp/tokokurameh-uploads
    docker cp tokokurameh-backend:/app/uploads/. /tmp/tokokurameh-uploads/
    cp -an /tmp/tokokurameh-uploads/. "$APP_DIR/uploads/"
fi
chown -R tokokurameh:tokokurameh "$APP_DIR/uploads"
ROLLBACK_ENABLED=true
mv -f "$APP_DIR/bin/tokokurameh-api.new" "$APP_DIR/bin/tokokurameh-api"
systemctl daemon-reload
systemctl enable "$SERVICE"
HEALTHY=false
if systemctl restart "$SERVICE"; then
    for attempt in $(seq 1 15); do
        if curl --fail --silent http://127.0.0.1:8080/ping; then
            HEALTHY=true
            break
        fi
        sleep 2
    done
fi
if [ "$HEALTHY" = true ]; then
    if [ "$OLD_CONTAINER_EXISTS" = true ]; then
        docker rm tokokurameh-backend
    fi
    trap - EXIT
    rm -rf /tmp/tokokurameh-uploads
    rm -f /tmp/tokokurameh-api.new /tmp/tokokurameh-api.service /tmp/tokokurameh-compose.yml
    exit 0
fi
echo "API restart or local health check failed." >&2
journalctl -u "$SERVICE" -n 80 --no-pager >&2
exit 1
'@
$installCommand = $installCommand.Replace("`r`n", "`n")
ssh $SshHost $installCommand
if ($LASTEXITCODE -ne 0) {
    throw "Remote install or health check failed. See the systemd journal output above."
}
Write-Host "  [OK] API service restarted and /ping is healthy" -ForegroundColor Green

Write-Host "`n[6/6] Verifying public HTTPS endpoint..." -ForegroundColor Yellow
try {
    $ping = Invoke-RestMethod -Uri "https://api.klampisdepo.com/ping" -Method Get -TimeoutSec 10
    if ($ping.status -ne "ok") {
        throw "Public ping returned an unexpected response: $ping"
    }
    Write-Host "`n==========================================================" -ForegroundColor Green
    Write-Host "  SUCCESS: API binary deployed and verified healthy!" -ForegroundColor Green
    Write-Host "  Live Endpoint: https://api.klampisdepo.com/ping -> status: ok" -ForegroundColor Green
    Write-Host "==========================================================" -ForegroundColor Green
} catch {
    throw "Public HTTPS health check failed: $_"
}
