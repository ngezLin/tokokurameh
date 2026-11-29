<#
.SYNOPSIS
    Builds the Tokoku Rameh Go API locally and deploys the Linux binary over SSH.
.DESCRIPTION
    Creates and downloads a native MySQL backup, transfers the API binary and
    systemd unit, restarts the service, and verifies its health endpoints.
.EXAMPLE
    .\deploy\scripts\deploy-backend.ps1
    .\deploy\scripts\deploy-backend.ps1 -SkipBackup
#>

[CmdletBinding()]
param(
    [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"

$ProjectRoot = (Resolve-Path "$PSScriptRoot\..\..").Path
$SshHost = "root@202.10.40.209"
$BinaryPath = Join-Path $ProjectRoot "tokokurameh-api-linux-amd64"
$ServiceFile = Join-Path $PSScriptRoot "..\tokokurameh-api.service"
$BackupDirectory = Join-Path $env:USERPROFILE "Documents\TokokuRamehBackups"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Tokoku Rameh - Production API Binary Deployment" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

Write-Host "`n[1/5] Running pre-flight checks..." -ForegroundColor Yellow
if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    throw "Go is required to build the API binary."
}
if (-not (Get-Command ssh -ErrorAction SilentlyContinue) -or
    -not (Get-Command scp -ErrorAction SilentlyContinue)) {
    throw "OpenSSH client commands 'ssh' and 'scp' are required."
}

$sshCheck = ssh $SshHost "printf connected" 2>&1
if ($LASTEXITCODE -ne 0 -or $sshCheck -notmatch "connected") {
    throw "Failed to connect to $SshHost via SSH: $sshCheck"
}
Write-Host "  [OK] SSH connectivity to $SshHost verified" -ForegroundColor Green

Write-Host "`n[2/5] Building Linux AMD64 API binary locally..." -ForegroundColor Yellow
$previousGoos = $env:GOOS
$previousGoarch = $env:GOARCH
$previousCgo = $env:CGO_ENABLED
try {
    $env:GOOS = "linux"
    $env:GOARCH = "amd64"
    $env:CGO_ENABLED = "0"
    Push-Location (Join-Path $ProjectRoot "app\api")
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
    Write-Host "`n[3/5] Creating and downloading a native MySQL backup..." -ForegroundColor Yellow
    $backupScript = @'
import datetime
import gzip
import hashlib
import os
import re
import subprocess
import tempfile

app_dir = "/var/www/tokokurameh"
env_values = {}
with open(os.path.join(app_dir, ".env"), "r", encoding="utf-8") as env_file:
    for raw in env_file:
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("export "):
            line = line[7:].lstrip()
        if "=" not in line:
            continue
        key, value = line.split("=", 1)
        if key in {"DB_USER", "DB_PASS", "DB_NAME"}:
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
                value = value[1:-1]
            env_values[key] = value

missing = {"DB_USER", "DB_PASS", "DB_NAME"}.difference(env_values)
if missing:
    raise SystemExit("Missing DB settings: " + ", ".join(sorted(missing)))
if any("\n" in value or "\r" in value for value in env_values.values()):
    raise SystemExit("Database settings contain unsupported line breaks")

def quote_option(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'

backup_dir = os.path.join(app_dir, "backups")
os.makedirs(backup_dir, mode=0o700, exist_ok=True)
os.chown(backup_dir, 0, 0)
os.chmod(backup_dir, 0o700)

timestamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
final_path = os.path.join(backup_dir, "backup_" + timestamp + ".sql.gz")
if os.path.exists(final_path):
    raise SystemExit("Backup already exists; retry after the current second")

config_fd, config_path = tempfile.mkstemp(prefix=".mysql-", dir="/dev/shm")
partial_fd, partial_path = tempfile.mkstemp(prefix=".backup-", suffix=".partial", dir=backup_dir)
os.fchown(config_fd, 0, 0)
os.fchmod(config_fd, 0o600)
os.fchown(partial_fd, 0, 0)
os.fchmod(partial_fd, 0o600)

try:
    with os.fdopen(config_fd, "w", encoding="utf-8") as config:
        config.write("[client]\n")
        config.write("user=" + quote_option(env_values["DB_USER"]) + "\n")
        config.write("password=" + quote_option(env_values["DB_PASS"]) + "\n")
        config.write("host=127.0.0.1\nport=3306\nprotocol=TCP\n")

    command = [
        "mysqldump",
        "--defaults-extra-file=" + config_path,
        "--single-transaction",
        "--quick",
        "--no-tablespaces",
        "--hex-blob",
        "--databases",
        env_values["DB_NAME"],
    ]
    with os.fdopen(partial_fd, "wb") as raw_backup:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw_backup, compresslevel=6) as compressed:
            process = subprocess.Popen(command, stdout=subprocess.PIPE)
            while True:
                chunk = process.stdout.read(1024 * 1024)
                if not chunk:
                    break
                compressed.write(chunk)
            result = process.wait()
    if result != 0:
        raise RuntimeError("mysqldump failed with exit code " + str(result))

    with gzip.open(partial_path, "rb") as check:
        first_line = check.readline()
        last_line = b""
        for line in check:
            last_line = line
    if not first_line.startswith((b"-- MySQL dump", b"-- MariaDB dump")):
        raise RuntimeError("Backup header validation failed")
    if not last_line.startswith(b"-- Dump completed on "):
        raise RuntimeError("Backup completion validation failed")

    os.replace(partial_path, final_path)
    digest = hashlib.sha256()
    with open(final_path, "rb") as backup:
        for chunk in iter(lambda: backup.read(1024 * 1024), b""):
            digest.update(chunk)
    print("BACKUP_PATH=" + final_path)
    print("BACKUP_SHA256=" + digest.hexdigest())
finally:
    try:
        os.unlink(config_path)
    except FileNotFoundError:
        pass
    try:
        os.unlink(partial_path)
    except FileNotFoundError:
        pass
'@
    $backupEncoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($backupScript))
    $backupCommand = "printf %s $backupEncoded | base64 -d | python3 -"
    $backupOutput = & ssh $SshHost $backupCommand 2>&1
    $backupExitCode = $LASTEXITCODE
    if ($backupExitCode -ne 0) {
        if (Test-Path $BinaryPath) {
            Remove-Item $BinaryPath -Force
        }
        throw "Native MySQL backup failed; deployment stopped: $backupOutput"
    }

    $backupPathLine = $backupOutput | Where-Object { "$_" -match "^BACKUP_PATH=" } | Select-Object -First 1
    $backupHashLine = $backupOutput | Where-Object { "$_" -match "^BACKUP_SHA256=" } | Select-Object -First 1
    if (-not $backupPathLine -or -not $backupHashLine) {
        throw "Backup command did not return its path and SHA-256."
    }
    $remoteBackupPath = "$backupPathLine".Substring("BACKUP_PATH=".Length)
    $remoteBackupHash = "$backupHashLine".Substring("BACKUP_SHA256=".Length).ToLowerInvariant()
    if ($remoteBackupPath -notmatch "^/var/www/tokokurameh/backups/backup_[0-9]{8}_[0-9]{6}\.sql\.gz$" -or
        $remoteBackupHash -notmatch "^[a-f0-9]{64}$") {
        throw "Backup command returned an invalid path or hash."
    }

    if (-not (Test-Path $BackupDirectory)) {
        New-Item -ItemType Directory -Path $BackupDirectory -Force | Out-Null
    }
    $principal = "$env:USERDOMAIN\$env:USERNAME"
    & icacls.exe $BackupDirectory /inheritance:r | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Could not restrict the local backup directory."
    }
    & icacls.exe $BackupDirectory /grant:r "$($principal):(OI)(CI)F" 'NT AUTHORITY\SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F' | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Could not set local backup directory permissions."
    }

    $backupRunDirectory = Join-Path $BackupDirectory (Get-Date -Format "yyyyMMdd_HHmmss")
    New-Item -ItemType Directory -Path $backupRunDirectory -Force | Out-Null
    $localBackupPath = Join-Path $backupRunDirectory ([System.IO.Path]::GetFileName($remoteBackupPath))
    $remoteSource = "${SshHost}:$remoteBackupPath"
    & scp $remoteSource $localBackupPath
    if ($LASTEXITCODE -ne 0) {
        throw "Could not download the database backup; the VPS copy remains at $remoteBackupPath."
    }
    $localBackupHash = (Get-FileHash -LiteralPath $localBackupPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($localBackupHash -ne $remoteBackupHash) {
        throw "Local database backup SHA-256 does not match the VPS copy."
    }
    Write-Host "  [OK] Verified off-VPS MySQL backup: $localBackupPath" -ForegroundColor Green
} else {
    Write-Host "`n[3/5] Skipping database backup (-SkipBackup flag set)" -ForegroundColor DarkGray
}

Write-Host "`n[4/5] Transferring API binary and systemd unit..." -ForegroundColor Yellow
try {
    scp $BinaryPath "${SshHost}:/tmp/tokokurameh-api.new"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to transfer the API binary."
    }
    scp $ServiceFile "${SshHost}:/tmp/tokokurameh-api.service"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to transfer the systemd service unit."
    }
} finally {
    if (Test-Path $BinaryPath) {
        Remove-Item $BinaryPath -Force
    }
}

$installCommand = @'
set -eu
APP_DIR=/var/www/tokokurameh
SERVICE=tokokurameh-api
ROLLBACK_ENABLED=false
test -s /tmp/tokokurameh-api.new
test -r "$APP_DIR/.env"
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
    trap - EXIT
    if [ "$result" -ne 0 ] && [ "$ROLLBACK_ENABLED" = true ] && [ -f "$APP_DIR/bin/tokokurameh-api.previous" ]; then
        cp -p "$APP_DIR/bin/tokokurameh-api.previous" "$APP_DIR/bin/tokokurameh-api"
        systemctl restart "$SERVICE" >/dev/null 2>&1 || true
    fi
    rm -f "$APP_DIR/bin/tokokurameh-api.new" /tmp/tokokurameh-api.new /tmp/tokokurameh-api.service
    exit "$result"
}
trap rollback EXIT
mv -f "$APP_DIR/bin/tokokurameh-api.new" "$APP_DIR/bin/tokokurameh-api"
ROLLBACK_ENABLED=true
systemctl daemon-reload
systemctl enable "$SERVICE"
systemctl restart "$SERVICE"
HEALTHY=false
for attempt in $(seq 1 30); do
    if curl --fail --silent http://127.0.0.1:8080/ping >/dev/null; then
        HEALTHY=true
        break
    fi
    sleep 2
done
if [ "$HEALTHY" = true ]; then
    trap - EXIT
    rm -f /tmp/tokokurameh-api.new /tmp/tokokurameh-api.service
    exit 0
fi
echo "API restart or local health check failed." >&2
journalctl -u "$SERVICE" -n 80 --no-pager >&2
exit 1
'@
$installCommand = $installCommand.Replace("`r`n", "`n")
$installEncoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($installCommand))
$remoteInstallCommand = "printf %s $installEncoded | base64 -d | bash -s"
ssh $SshHost $remoteInstallCommand
if ($LASTEXITCODE -ne 0) {
    throw "Remote install or health check failed. See the systemd journal output above."
}
Write-Host "  [OK] API service restarted and /ping is healthy" -ForegroundColor Green

Write-Host "`n[5/5] Verifying public HTTPS endpoint..." -ForegroundColor Yellow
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
