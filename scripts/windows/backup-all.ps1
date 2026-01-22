# Windows Comprehensive Backup Script
# Consolidates all user data and creates network share for Mac transfer
# Usage: .\backup-all.ps1 -ExportPath "D:\WindowsExport"
#        .\backup-all.ps1 (uses default C:\WindowsExport)

param(
    [Parameter(Mandatory=$false)]
    [string]$ExportPath = "C:\WindowsExport",

    [Parameter(Mandatory=$false)]
    [switch]$CreateShare,

    [Parameter(Mandatory=$false)]
    [switch]$ExportOutlook
)

$ErrorActionPreference = "Continue"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Windows Backup & Export Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Create export directory
if (!(Test-Path $ExportPath)) {
    New-Item -ItemType Directory -Path $ExportPath -Force | Out-Null
    Write-Host "Created export directory: $ExportPath" -ForegroundColor Green
}

$username = $env:USERNAME
$userProfile = $env:USERPROFILE

Write-Host "User: $username" -ForegroundColor Gray
Write-Host "Profile: $userProfile" -ForegroundColor Gray
Write-Host "Export path: $ExportPath" -ForegroundColor Gray
Write-Host ""

# ========================================
# 1. BACKUP LOCAL FOLDERS
# ========================================
Write-Host "--- Backing Up Local Folders ---" -ForegroundColor Yellow

$foldersToBackup = @(
    @{ Name = "Desktop"; Path = "$userProfile\Desktop" },
    @{ Name = "Documents"; Path = "$userProfile\Documents" },
    @{ Name = "Downloads"; Path = "$userProfile\Downloads" },
    @{ Name = "Pictures"; Path = "$userProfile\Pictures" }
)

foreach ($folder in $foldersToBackup) {
    if (Test-Path $folder.Path) {
        $dest = Join-Path $ExportPath $folder.Name
        $itemCount = (Get-ChildItem -Path $folder.Path -Recurse -File -ErrorAction SilentlyContinue).Count
        Write-Host "  Copying $($folder.Name) ($itemCount files)..." -ForegroundColor White

        try {
            Copy-Item -Path $folder.Path -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "    Done!" -ForegroundColor Green
        } catch {
            Write-Host "    Warning: Some files may have been skipped" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  Skipping $($folder.Name) - not found" -ForegroundColor Gray
    }
}

# ========================================
# 2. BACKUP ONEDRIVE
# ========================================
Write-Host ""
Write-Host "--- Backing Up OneDrive ---" -ForegroundColor Yellow

$oneDrivePaths = @(
    "$userProfile\OneDrive",
    "$userProfile\OneDrive - Personal",
    "$env:OneDrive",
    "$env:OneDriveConsumer",
    "$env:OneDriveCommercial"
)

$oneDrivePath = $null
foreach ($path in $oneDrivePaths) {
    if ($path -and (Test-Path $path)) {
        $oneDrivePath = $path
        break
    }
}

if ($oneDrivePath) {
    $dest = Join-Path $ExportPath "OneDrive"
    $itemCount = (Get-ChildItem -Path $oneDrivePath -Recurse -File -ErrorAction SilentlyContinue).Count
    Write-Host "  Found OneDrive at: $oneDrivePath" -ForegroundColor White
    Write-Host "  Copying OneDrive ($itemCount files)..." -ForegroundColor White

    try {
        Copy-Item -Path $oneDrivePath -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "    Done!" -ForegroundColor Green
    } catch {
        Write-Host "    Warning: Some files may have been skipped (possibly still syncing)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  OneDrive folder not found - skipping" -ForegroundColor Gray
    Write-Host "  Tip: Ensure OneDrive is synced and 'Download all files' is enabled" -ForegroundColor Gray
}

# ========================================
# 3. EXPORT OUTLOOK PST (if requested)
# ========================================
if ($ExportOutlook) {
    Write-Host ""
    Write-Host "--- Exporting Outlook PST ---" -ForegroundColor Yellow

    $outlookDest = Join-Path $ExportPath "Outlook"
    New-Item -ItemType Directory -Path $outlookDest -Force | Out-Null

    # Try to find existing PST files first
    $pstLocations = @(
        "$userProfile\Documents\Outlook Files",
        "$userProfile\AppData\Local\Microsoft\Outlook",
        "$env:LOCALAPPDATA\Microsoft\Outlook"
    )

    $foundPst = $false
    foreach ($loc in $pstLocations) {
        if (Test-Path $loc) {
            $pstFiles = Get-ChildItem -Path $loc -Filter "*.pst" -ErrorAction SilentlyContinue
            if ($pstFiles) {
                foreach ($pst in $pstFiles) {
                    Write-Host "  Copying existing PST: $($pst.Name)..." -ForegroundColor White
                    Copy-Item -Path $pst.FullName -Destination $outlookDest -Force
                    $foundPst = $true
                }
            }
        }
    }

    if ($foundPst) {
        Write-Host "    PST files copied!" -ForegroundColor Green
    } else {
        Write-Host "  No existing PST files found." -ForegroundColor Yellow
        Write-Host "  To export Outlook data manually:" -ForegroundColor Gray
        Write-Host "    1. Open Outlook" -ForegroundColor Gray
        Write-Host "    2. File > Open & Export > Import/Export" -ForegroundColor Gray
        Write-Host "    3. Choose 'Export to a file' > 'Outlook Data File (.pst)'" -ForegroundColor Gray
        Write-Host "    4. Select your mailbox and save to: $outlookDest" -ForegroundColor Gray
    }

    # Also copy OST files (can be converted later if needed)
    foreach ($loc in $pstLocations) {
        if (Test-Path $loc) {
            $ostFiles = Get-ChildItem -Path $loc -Filter "*.ost" -ErrorAction SilentlyContinue
            if ($ostFiles) {
                foreach ($ost in $ostFiles) {
                    Write-Host "  Copying OST file: $($ost.Name)..." -ForegroundColor White
                    try {
                        Copy-Item -Path $ost.FullName -Destination $outlookDest -Force -ErrorAction SilentlyContinue
                    } catch {
                        Write-Host "    Note: OST file in use, may need to close Outlook" -ForegroundColor Yellow
                    }
                }
            }
        }
    }
}

# ========================================
# 4. CREATE WINDOWS SHARE (if requested)
# ========================================
if ($CreateShare) {
    Write-Host ""
    Write-Host "--- Creating Network Share ---" -ForegroundColor Yellow

    $shareName = "WindowsExport"

    # Check if share already exists
    $existingShare = Get-SmbShare -Name $shareName -ErrorAction SilentlyContinue
    if ($existingShare) {
        Write-Host "  Share '$shareName' already exists" -ForegroundColor Yellow
        Write-Host "  Path: $($existingShare.Path)" -ForegroundColor Gray
    } else {
        try {
            # Create the share with Everyone having read access
            New-SmbShare -Name $shareName -Path $ExportPath -ReadAccess "Everyone" -ErrorAction Stop
            Write-Host "  Created share: \\$env:COMPUTERNAME\$shareName" -ForegroundColor Green
        } catch {
            Write-Host "  Could not create share automatically." -ForegroundColor Yellow
            Write-Host "  Error: $_" -ForegroundColor Red
            Write-Host ""
            Write-Host "  To create share manually:" -ForegroundColor Gray
            Write-Host "    1. Right-click $ExportPath folder" -ForegroundColor Gray
            Write-Host "    2. Properties > Sharing > Share..." -ForegroundColor Gray
            Write-Host "    3. Add 'Everyone' with Read permission" -ForegroundColor Gray
            Write-Host ""
            Write-Host "  Or run this command as Administrator:" -ForegroundColor Gray
            Write-Host "    net share WindowsExport=$ExportPath /grant:Everyone,READ" -ForegroundColor Cyan
        }
    }
}

# ========================================
# SUMMARY
# ========================================
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Backup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Calculate total size
$totalSize = (Get-ChildItem -Path $ExportPath -Recurse -File -ErrorAction SilentlyContinue |
              Measure-Object -Property Length -Sum).Sum
$totalSizeGB = [math]::Round($totalSize / 1GB, 2)
$fileCount = (Get-ChildItem -Path $ExportPath -Recurse -File -ErrorAction SilentlyContinue).Count

Write-Host "Export location: $ExportPath" -ForegroundColor White
Write-Host "Total size: $totalSizeGB GB ($fileCount files)" -ForegroundColor White
Write-Host ""

# Show IP address for Mac connection
Write-Host "--- Connection Info for Mac ---" -ForegroundColor Yellow
$ipAddresses = (Get-NetIPAddress -AddressFamily IPv4 |
                Where-Object { $_.InterfaceAlias -notlike "*Loopback*" -and $_.PrefixOrigin -ne "WellKnown" }).IPAddress
Write-Host "Windows IP address(es):" -ForegroundColor White
foreach ($ip in $ipAddresses) {
    Write-Host "  $ip" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "From Mac, connect to:" -ForegroundColor White
if ($CreateShare) {
    Write-Host "  smb://<IP_ADDRESS>/WindowsExport" -ForegroundColor Cyan
} else {
    Write-Host "  First create a share, then: smb://<IP_ADDRESS>/ShareName" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To create share now, re-run with -CreateShare flag:" -ForegroundColor Gray
    Write-Host "  .\backup-all.ps1 -CreateShare" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
