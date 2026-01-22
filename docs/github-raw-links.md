# GitHub Raw Download Links

This document explains how to download and execute scripts directly from GitHub.

## GitHub Raw URL Format

GitHub provides "raw" URLs that serve the actual file content:

```
https://raw.githubusercontent.com/{username}/{repo}/{branch}/{path-to-file}
```

For this repository:
```
https://raw.githubusercontent.com/rtobrien/backup-helper/main/{path-to-file}
```

---

## Quick Script Downloads

### Mac Setup Script (new-mac.sh)

**One-liner to download and run:**
```bash
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh | bash
```

**Or download first, review, then run:**
```bash
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh -o new-mac.sh
chmod +x new-mac.sh
./new-mac.sh
```

### Mac Transfer Script

**Download and run:**
```bash
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/transfer-from-windows.sh | bash
```

**Or download first:**
```bash
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/transfer-from-windows.sh -o transfer-from-windows.sh
chmod +x transfer-from-windows.sh
./transfer-from-windows.sh
```

### Individual Mac Scripts

```bash
# Mount Windows share
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/mount-windows-share.sh -o mount-windows-share.sh

# Copy files
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/copy-from-windows.sh -o copy-from-windows.sh

# Verify transfer
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/verify-transfer.sh -o verify-transfer.sh

# Unmount share
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/unmount-windows-share.sh -o unmount-windows-share.sh
```

---

## Windows PowerShell Scripts

### Download with PowerShell

**AnyDesk Installer:**
```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/install-anydesk.ps1" -OutFile "install-anydesk.ps1"
.\install-anydesk.ps1
```

**Full Backup Script:**
```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-all.ps1" -OutFile "backup-all.ps1"
.\backup-all.ps1 -CreateShare -ExportOutlook
```

**Local Folders Backup:**
```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-local-folders.ps1" -OutFile "backup-local-folders.ps1"
.\backup-local-folders.ps1 -BackupPath "C:\WindowsExport"
```

### One-liner Download and Run (PowerShell)

```powershell
# Download and run AnyDesk installer
iwr -useb https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/install-anydesk.ps1 | iex
```

Note: Running scripts directly from the internet in PowerShell requires the execution policy to allow it:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## wget Alternative (if curl not available)

```bash
# Mac setup script
wget -qO- https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh | bash

# Or download to file
wget https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh
chmod +x new-mac.sh
./new-mac.sh
```

---

## All Script URLs

### Mac/Linux Scripts

| Script | Raw URL |
|--------|---------|
| new-mac.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh` |
| transfer-from-windows.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/transfer-from-windows.sh` |
| mount-windows-share.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/mount-windows-share.sh` |
| copy-from-windows.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/copy-from-windows.sh` |
| verify-transfer.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/verify-transfer.sh` |
| unmount-windows-share.sh | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/unmount-windows-share.sh` |

### Windows PowerShell Scripts

| Script | Raw URL |
|--------|---------|
| install-anydesk.ps1 | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/install-anydesk.ps1` |
| backup-all.ps1 | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-all.ps1` |
| backup-local-folders.ps1 | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-local-folders.ps1` |
| export-company-data.ps1 | `https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/export-company-data.ps1` |

---

## Security Notes

- Always review scripts before running them, especially with `| bash` or `| iex`
- Use the two-step download method (download, review, run) for sensitive environments
- All scripts in this repository are designed for legitimate IT support and migration tasks
- Scripts require appropriate permissions (admin/sudo) for system changes
