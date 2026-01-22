# Microsoft 365 Full Company Data Export Script
# Requires: Global Admin or appropriate delegated permissions
# Usage: .\export-company-data.ps1 -ExportPath "D:\CompanyBackup"
#        .\export-company-data.ps1 -ExportPath "D:\CompanyBackup" -Users "user1@company.com","user2@company.com"

param(
    [Parameter(Mandatory=$true)]
    [string]$ExportPath,

    [Parameter(Mandatory=$false)]
    [string[]]$Users  # Optional: specific users, or all if not specified
)

# Ensure export directory exists
if (!(Test-Path $ExportPath)) {
    New-Item -ItemType Directory -Path $ExportPath -Force
}

# Check if Microsoft.Graph module is installed
if (!(Get-Module -ListAvailable -Name Microsoft.Graph)) {
    Write-Host "Microsoft Graph PowerShell SDK not found. Installing..." -ForegroundColor Yellow
    Install-Module Microsoft.Graph -Scope CurrentUser -Force
}

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
Write-Host "You will be prompted to sign in with your admin account." -ForegroundColor Gray
Connect-MgGraph -Scopes @(
    "User.Read.All",
    "Files.Read.All",
    "Mail.Read",
    "Sites.Read.All",
    "TeamSettings.Read.All",
    "ChannelMessage.Read.All"
)

# Get users to export
if ($Users) {
    $targetUsers = $Users | ForEach-Object {
        Get-MgUser -UserId $_
    }
} else {
    Write-Host "Getting all users..." -ForegroundColor Cyan
    $targetUsers = Get-MgUser -All
}

Write-Host "Found $($targetUsers.Count) users to process" -ForegroundColor Green

foreach ($user in $targetUsers) {
    Write-Host "`nProcessing: $($user.DisplayName) ($($user.UserPrincipalName))" -ForegroundColor Yellow

    $userExportPath = Join-Path $ExportPath $user.UserPrincipalName.Replace("@", "_at_")
    New-Item -ItemType Directory -Path $userExportPath -Force | Out-Null

    # Export OneDrive files
    try {
        Write-Host "  Exporting OneDrive files..." -ForegroundColor Gray
        $driveItems = Get-MgUserDriveRoot -UserId $user.Id -ExpandProperty children

        # Save file list
        $driveItems | ConvertTo-Json -Depth 10 | Out-File (Join-Path $userExportPath "onedrive-files.json")

        Write-Host "  OneDrive file list exported" -ForegroundColor Green
    } catch {
        Write-Host "  Could not access OneDrive: $_" -ForegroundColor Red
    }

    # Export user info
    try {
        $user | ConvertTo-Json -Depth 5 | Out-File (Join-Path $userExportPath "user-info.json")
    } catch {
        Write-Host "  Could not export user info: $_" -ForegroundColor Red
    }
}

# Export SharePoint sites
Write-Host "`nExporting SharePoint site list..." -ForegroundColor Cyan
try {
    $sites = Get-MgSite -All
    $sites | ConvertTo-Json -Depth 5 | Out-File (Join-Path $ExportPath "sharepoint-sites.json")
    Write-Host "SharePoint sites exported" -ForegroundColor Green
} catch {
    Write-Host "Could not export SharePoint sites: $_" -ForegroundColor Red
}

# Export Teams list
Write-Host "`nExporting Teams list..." -ForegroundColor Cyan
try {
    $teams = Get-MgGroup -Filter "resourceProvisioningOptions/any(x:x eq 'Team')" -All
    $teams | ConvertTo-Json -Depth 5 | Out-File (Join-Path $ExportPath "teams-list.json")
    Write-Host "Teams list exported" -ForegroundColor Green
} catch {
    Write-Host "Could not export Teams: $_" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Export completed to: $ExportPath" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

# Disconnect
Disconnect-MgGraph
