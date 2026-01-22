# Microsoft 365 Data Export Guide

Complete guide for exporting Outlook email, calendar, Teams chat history, OneDrive files, and company data from Microsoft 365.

## Table of Contents

1. [Outlook Email & Calendar Export (PST)](#outlook-email--calendar-export-pst)
2. [Teams Chat History Export](#teams-chat-history-export)
3. [Teams Channels Data Export](#teams-channels-data-export)
4. [OneDrive Files Download](#onedrive-files-download)
5. [Shared Files Export (OneDrive/SharePoint)](#shared-files-export-onedrivesharepoint)
6. [Full Company Data Export](#full-company-data-export)
7. [Desktop and Documents Backup](#desktop-and-documents-backup)

---

## Outlook Email & Calendar Export (PST)

### Prerequisites

- **Classic Outlook** (desktop application) - NOT the "New Outlook" or web version
- Microsoft 365 account with active mailbox
- Sufficient disk space (PST files can be large)

### Step 1: Check Outlook Version

1. Open Outlook
2. Look at the top-left corner
3. If you see a toggle for "New Outlook" - make sure it's **OFF** (use Classic Outlook)
4. Classic Outlook has **File** menu in the ribbon

### Step 2: Disable Cached Exchange Mode (For Full History)

By default, Outlook only caches recent emails. To export your complete history:

1. In Outlook, go to **File** > **Account Settings** > **Account Settings**
2. Select your email account and click **Change**
3. Uncheck **"Use Cached Exchange Mode"** or set the slider to **"All"**
4. Click **Next** > **Finish**
5. **Restart Outlook** and wait for it to sync all emails (this may take time depending on mailbox size)

**Alternative**: Set the Mail to keep offline slider to **All** if available.

### Step 3: Export to PST File

1. Go to **File** > **Open & Export** > **Import/Export**
2. Select **"Export to a file"** > **Next**
3. Select **"Outlook Data File (.pst)"** > **Next**
4. Select your mailbox root folder (usually your email address at the top)
5. **Important**: Check **"Include subfolders"** to export everything
6. Click **Next**
7. Choose a save location (e.g., `C:\Backup\outlook-backup.pst`)
8. Select **"Replace duplicates with items exported"**
9. Optionally set a password (or leave blank)
10. Click **Finish**

### What Gets Exported

When you select the root mailbox with "Include subfolders":
- **Inbox** - All received emails
- **Sent Items** - All sent emails
- **Calendar** - All appointments and meetings
- **Contacts** - All saved contacts
- **Tasks** - All tasks
- **Notes** - All notes
- **Drafts** - Unsent drafts
- **Custom folders** - Any folders you created

### Verifying the Export

1. The PST file should appear at your chosen location
2. File size will vary (could be several GB for large mailboxes)
3. You can open the PST in Outlook later via **File** > **Open & Export** > **Open Outlook Data File**

---

## Teams Chat History Export

### Permission Requirements

To export Teams chat history, different methods require different permissions:

| Method | Permission Level | What Can Be Exported |
|--------|-----------------|---------------------|
| Personal Export (GDPR) | Standard User | Your own chats only |
| Teams Chat Exporter | Standard User | Chats you have access to |
| Content Search | Global Admin or Compliance Admin | Organization-wide |
| eDiscovery | eDiscovery Manager role | Organization-wide with legal hold |

### Required Roles for Admin Export

For full organization export, you need one of these Microsoft 365 roles:
- **Global Administrator**
- **Compliance Administrator**
- **eDiscovery Manager** (in Microsoft Purview)

To check/assign roles:
1. Go to [Microsoft 365 Admin Center](https://admin.microsoft.com)
2. Navigate to **Users** > **Active Users**
3. Select the user > **Manage roles**

### Method 1: Personal Data Export (Standard User)

1. Go to [privacy.microsoft.com/account](https://privacy.microsoft.com/account)
2. Sign in with your Microsoft 365 account
3. Click **Download your data**
4. Select data to export (includes Teams chats)
5. Wait for export to complete (may take hours/days)
6. Download the export package

### Method 2: Microsoft Purview eDiscovery Export (Admin)

This is the recommended method for comprehensive audit exports.

#### Setting Up eDiscovery

1. Go to [Microsoft Purview Compliance Portal](https://compliance.microsoft.com)
2. Navigate to **eDiscovery** > **Standard** or **Premium**
3. Click **Create a case**
4. Name your case (e.g., "Employee Offboarding - [Name]")
5. Add yourself as a member

#### Creating a Search

1. Open your case
2. Go to **Searches** > **New search**
3. Configure the search:
   - **Name**: Descriptive name
   - **Locations**: Select **Exchange mailboxes** and **Teams messages**
   - **Specific users**: Enter the user's email address
   - **Keywords**: Leave blank for all content, or specify search terms
   - **Date range**: Set if needed
4. Click **Submit**
5. Wait for search to complete

#### Exporting Results

1. Select your completed search
2. Click **Export results**
3. Choose export options:
   - **Output format**: PST or individual messages
   - **Include versions**: Yes for full history
4. Click **Export**
5. Download using the eDiscovery Export Tool (Windows only)

### Method 3: Content Search for 1:1 and Group Chats

1. Go to [Microsoft Purview](https://compliance.microsoft.com)
2. Navigate to **Content search** > **New search**
3. Add conditions:
   - **Location**: Teams messages
   - **Participants**: Specific users
   - **Type**: Teams chat
4. Run the search and export results

### Method 4: Teams Chat Exporter (Browser Extension - Fallback)

For users without admin access, this browser extension can export visible chats.

**Chrome Extension**: [Teams Chat Exporter](https://chrome.google.com/webstore/detail/teams-chat-exporter)

1. Install the extension
2. Open Teams in browser (teams.microsoft.com)
3. Navigate to a chat
4. Click the extension icon
5. Choose export format (HTML, JSON, or Text)
6. Download the export

**Limitations**:
- Only exports chats you scroll through
- May not capture all historical data
- Manual process for each chat

---

## Teams Channels Data Export

### For Channel Members

1. Open the Teams channel
2. Click the **Files** tab
3. Click **Open in SharePoint**
4. In SharePoint, select all files
5. Click **Download** (creates a ZIP file)

### For Admins (Full Channel Export)

Use the same eDiscovery process as for chat history:

1. In Purview, create a content search
2. Location: **SharePoint sites** (Teams channels are SharePoint sites)
3. Select the Team's SharePoint site
4. Export all content

### Channel Conversations

Channel conversations are stored differently than 1:1 chats. To export:

1. In eDiscovery content search
2. Add location: **Teams channel messages**
3. Specify the Team/Channel
4. Export as HTML or PST

---

## OneDrive Files Download

### Method 1: OneDrive Sync Client (Recommended)

#### Ensure All Files Are Downloaded

1. Click the **OneDrive cloud icon** in your system tray (bottom right)
2. Click **Settings** (gear icon) > **Settings**
3. Go to **Sync and backup** tab
4. Under **Files On-Demand**, click **Download all files**

Or selectively:

1. Open File Explorer
2. Navigate to your OneDrive folder
3. Right-click the OneDrive folder
4. Select **Always keep on this device**

#### Copy Files to Backup Location

Once synced, simply copy the entire OneDrive folder:

```
Default location: C:\Users\[Username]\OneDrive - [Organization]
```

Copy to your backup destination (e.g., external drive or network share).

### Method 2: Web Download

1. Go to [onedrive.com](https://onedrive.com)
2. Sign in with your Microsoft 365 account
3. Select all files/folders (Ctrl+A)
4. Click **Download**
5. Wait for ZIP file to download

**Note**: Web download has a 15GB limit per download.

---

## Shared Files Export (OneDrive/SharePoint)

### Finding Shared Files

#### In OneDrive Web

1. Go to [onedrive.com](https://onedrive.com)
2. Click **Shared** in the left sidebar
3. View **Shared with me** - files others shared with you
4. View **Shared by me** - files you shared with others

#### Exporting Shared Files

1. Navigate to each shared folder
2. Select files you need
3. Click **Download**
4. Repeat for all shared locations

### SharePoint Sites

1. Go to [sharepoint.com](https://sharepoint.com) or your organization's SharePoint
2. Click **My sites** to see sites you're a member of
3. Navigate to each site's **Documents**
4. Download needed files

### Bulk Export (Admin)

For full SharePoint/OneDrive export across the organization, use:

1. **SharePoint Admin Center** > **Migration** for large exports
2. **Microsoft Graph API** for scripted exports (see Company Data Export section)

---

## Full Company Data Export

For legal compliance and complete data ownership, use PowerShell scripting with Microsoft Graph API.

### Prerequisites

- Global Admin or appropriate admin role
- PowerShell 7+
- Microsoft Graph PowerShell SDK

### Install Microsoft Graph PowerShell

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
```

### Export Script

Save as `export-company-data.ps1`:

```powershell
# Microsoft 365 Full Company Data Export Script
# Requires: Global Admin or appropriate delegated permissions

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

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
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

        # Download files (simplified - for full download, use Graph API download endpoints)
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
```

### Running the Export

```powershell
# Export all users
.\export-company-data.ps1 -ExportPath "D:\CompanyBackup"

# Export specific users
.\export-company-data.ps1 -ExportPath "D:\CompanyBackup" -Users "user1@company.com","user2@company.com"
```

### Alternative: Microsoft 365 Admin Export

For simpler exports without scripting:

1. Go to [Microsoft 365 Admin Center](https://admin.microsoft.com)
2. Navigate to **Reports** > **Usage**
3. Or use **Settings** > **Org settings** > **Organization profile** > **Data location**

For legal holds and compliance exports:

1. Go to [Microsoft Purview](https://compliance.microsoft.com)
2. Use **Data lifecycle management** > **Microsoft 365** > **Retention**
3. Or **eDiscovery** for targeted exports

---

## Desktop and Documents Backup

### For OneDrive-Synced Folders

If Desktop and Documents are synced to OneDrive (common in enterprise):

1. They're already backed up when you export OneDrive
2. Check: **OneDrive Settings** > **Backup** to see if these folders are synced

### For Local-Only Folders

#### Find Your Folders

Default locations:
- Desktop: `C:\Users\[Username]\Desktop`
- Documents: `C:\Users\[Username]\Documents`

#### Manual Copy

1. Open File Explorer
2. Navigate to `C:\Users\[Username]`
3. Copy **Desktop** and **Documents** folders to your backup location

#### PowerShell Script

Save as `backup-local-folders.ps1`:

```powershell
# Backup Desktop and Documents folders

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

foreach ($folder in $foldersToBackup) {
    if (Test-Path $folder.Path) {
        Write-Host "Copying $($folder.Name)..." -ForegroundColor Yellow
        $dest = Join-Path $backupDir $folder.Name
        Copy-Item -Path $folder.Path -Destination $dest -Recurse -Force
        Write-Host "  Done!" -ForegroundColor Green
    } else {
        Write-Host "Skipping $($folder.Name) - not found" -ForegroundColor Gray
    }
}

Write-Host "`nBackup complete!" -ForegroundColor Green
Write-Host "Location: $backupDir" -ForegroundColor Cyan
```

Run with:
```powershell
.\backup-local-folders.ps1 -BackupPath "D:\Backup"
```

---

## Quick Reference Checklist

- [ ] Export Outlook to PST (with Cached Exchange Mode disabled for full history)
- [ ] Export Teams chats via Purview eDiscovery or personal export
- [ ] Download Teams channel files from SharePoint
- [ ] Sync and copy all OneDrive files
- [ ] Export shared files from OneDrive/SharePoint
- [ ] Run company data export script (if admin)
- [ ] Copy Desktop and Documents folders
- [ ] Verify all exports completed successfully
- [ ] Store backups in secure location
