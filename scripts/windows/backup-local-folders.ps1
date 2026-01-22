# Backup Desktop and Documents folders
# Usage: .\backup-local-folders.ps1 -BackupPath "D:\Backup"

param(
    [Parameter(Mandatory=$true)]
    [string]$BackupPath
)

$username = $env:USERNAME
$userProfile = $env:USERPROFILE

$foldersToBackup = @(
    @{ Name = "Desktop"; Path = "$userProfile\Desktop" },
    @{ Name = "Documents"; Path = "$userProfile\Documents" },
    @{ Name = "Downloads"; Path = "$userProfile\Downloads" },
    @{ Name = "Pictures"; Path = "$userProfile\Pictures" }
)

# Create backup directory
$timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$backupDir = Join-Path $BackupPath "LocalBackup_$timestamp"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

Write-Host "Backing up local folders to: $backupDir" -ForegroundColor Cyan
Write-Host "User: $username" -ForegroundColor Gray
Write-Host ""

foreach ($folder in $foldersToBackup) {
    if (Test-Path $folder.Path) {
        $itemCount = (Get-ChildItem -Path $folder.Path -Recurse -File -ErrorAction SilentlyContinue).Count
        Write-Host "Copying $($folder.Name) ($itemCount files)..." -ForegroundColor Yellow
        $dest = Join-Path $backupDir $folder.Name
        Copy-Item -Path $folder.Path -Destination $dest -Recurse -Force
        Write-Host "  Done!" -ForegroundColor Green
    } else {
        Write-Host "Skipping $($folder.Name) - not found" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Backup complete!" -ForegroundColor Green
Write-Host "Location: $backupDir" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Show backup size
$backupSize = (Get-ChildItem -Path $backupDir -Recurse | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "Total size: $([math]::Round($backupSize, 2)) GB" -ForegroundColor Gray
