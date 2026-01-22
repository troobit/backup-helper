# Windows to Mac Migration Guide

Complete step-by-step guide for migrating data from a Windows PC to a Mac, including remote support setup, data backup, and file transfer.

## Overview

This guide covers:
1. Setting up remote access (AnyDesk)
2. Backing up Windows data (Outlook, OneDrive, local files)
3. Preparing the Mac for file transfer
4. Transferring files over the network
5. Verifying the transfer

---

## Prerequisites

**Windows PC:**
- Internet connection
- Administrator access (for some operations)
- Sufficient disk space for exports

**Mac:**
- macOS Sonoma or later
- Administrator access
- On the same network as the Windows PC (for file transfer)

---

## Step 1: Set Up Remote Access (AnyDesk)

This allows a Mac user to remotely assist the Windows user throughout the process.

### On Windows:

1. **Download AnyDesk**
   - Go to [anydesk.com/download](https://anydesk.com/download)
   - Click "Download Now" for Windows
   - Run `AnyDesk.exe` from Downloads

2. **Get Your AnyDesk Address**
   - Look for "This Desk" in the AnyDesk window
   - Note the 9-digit number (e.g., `123 456 789`)
   - Share this with your support person

3. **Accept Connection**
   - When the Mac user connects, click "Accept"
   - You can disconnect anytime

**Or use PowerShell:**
```powershell
Invoke-WebRequest -Uri "https://download.anydesk.com/AnyDesk.exe" -OutFile "$env:TEMP\AnyDesk.exe"
Start-Process "$env:TEMP\AnyDesk.exe"
```

### On Mac:

1. **Install AnyDesk** (run in Terminal):
   ```bash
   brew install --cask anydesk
   ```

2. **Connect to Windows**
   - Open AnyDesk
   - Enter the Windows user's 9-digit address
   - Click "Connect"

**Full documentation:** [docs/anydesk-windows-setup.md](docs/anydesk-windows-setup.md)

---

## Step 2: Back Up Windows Data

### Option A: Automated Backup Script (Recommended)

Download and run the comprehensive backup script:

```powershell
# Download the script
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-all.ps1" -OutFile "backup-all.ps1"

# Run with all options
.\backup-all.ps1 -ExportPath "C:\WindowsExport" -CreateShare -ExportOutlook
```

This script:
- Backs up Desktop, Documents, Downloads, Pictures
- Copies OneDrive files
- Exports Outlook PST files (if found)
- Creates a network share for Mac access

### Option B: Manual Backup

#### 2.1 Export Outlook Email & Calendar

1. Open **Outlook** (Classic, not New Outlook)
2. Go to **File** > **Open & Export** > **Import/Export**
3. Select **Export to a file** > **Outlook Data File (.pst)**
4. Select your mailbox root, check **Include subfolders**
5. Save to `C:\WindowsExport\Outlook\outlook-backup.pst`

**For full email history:** First go to **File** > **Account Settings** > **Account Settings** > **Change**, and set cached mode to **All**.

#### 2.2 Download OneDrive Files

1. Click the OneDrive cloud icon in system tray
2. Go to **Settings** > **Sync and backup**
3. Under Files On-Demand, click **Download all files**
4. Wait for sync to complete
5. Copy `C:\Users\[Username]\OneDrive` to `C:\WindowsExport\OneDrive`

#### 2.3 Backup Local Folders

Copy these folders to `C:\WindowsExport`:
- `C:\Users\[Username]\Desktop`
- `C:\Users\[Username]\Documents`
- `C:\Users\[Username]\Downloads`
- `C:\Users\[Username]\Pictures`

**Full documentation:** [docs/microsoft-365-backup-guide.md](docs/microsoft-365-backup-guide.md)

---

## Step 3: Create Windows Network Share

Make the backup folder accessible over the network:

### Using the Script

If you ran `backup-all.ps1 -CreateShare`, the share is already created.

### Manual Method

1. Right-click `C:\WindowsExport` folder
2. Select **Properties** > **Sharing** tab
3. Click **Share...**
4. Type `Everyone`, click **Add**
5. Set permission to **Read**
6. Click **Share** > **Done**

### Get Windows IP Address

Open Command Prompt and run:
```cmd
ipconfig | findstr IPv4
```

Note the IP address (e.g., `192.168.1.105`)

**Full documentation:** [docs/network-file-transfer-guide.md](docs/network-file-transfer-guide.md)

---

## Step 4: Prepare the Mac

### Option A: Automated Setup (Recommended)

Run the setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh | bash
```

This script:
- Installs Homebrew
- Enables SSH and Screen Sharing
- Configures firewall
- Installs AnyDesk

### Option B: Manual Setup

1. **Enable Remote Login (SSH)**
   - System Settings > General > Sharing
   - Turn on **Remote Login**

2. **Enable Screen Sharing**
   - System Settings > General > Sharing
   - Turn on **Screen Sharing**

3. **Install Homebrew**
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

4. **Install AnyDesk**
   ```bash
   brew install --cask anydesk
   ```

**Full documentation:** [docs/mac-device-preparation.md](docs/mac-device-preparation.md)

---

## Step 5: Transfer Files to Mac

### Option A: Complete Transfer Script (Recommended)

```bash
# Download and run
curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/transfer-from-windows.sh -o transfer-from-windows.sh
chmod +x transfer-from-windows.sh
./transfer-from-windows.sh
```

The script will prompt for:
- Windows IP address
- Windows username
- Windows password

It automatically:
1. Mounts the Windows share
2. Shows what will be transferred
3. Copies all files with progress
4. Verifies the transfer
5. Optionally unmounts the share

### Option B: Manual Transfer

#### Connect to Windows Share

**Via Finder:**
1. Press **Cmd+K** (Connect to Server)
2. Enter: `smb://192.168.1.105/WindowsExport` (use your Windows IP)
3. Click **Connect**
4. Enter Windows username and password
5. The share appears in Finder

**Via Terminal:**
```bash
mkdir -p ~/WindowsShare
mount_smbfs "//WindowsUser@192.168.1.105/WindowsExport" ~/WindowsShare
```

#### Copy Files

**Via Finder:**
1. Open the mounted Windows share
2. Open a second Finder window to destination (e.g., Documents)
3. Drag files from share to destination

**Via Terminal (recommended for large transfers):**
```bash
rsync -avh --progress ~/WindowsShare/ ~/Documents/WindowsBackup/
```

**Full documentation:** [docs/network-file-transfer-guide.md](docs/network-file-transfer-guide.md)

---

## Step 6: Verify Transfer

### Using the Script

```bash
./scripts/verify-transfer.sh ~/WindowsShare ~/Documents/WindowsBackup
```

### Manual Verification

Compare file counts and sizes:
```bash
# File count
find ~/WindowsShare -type f | wc -l
find ~/Documents/WindowsBackup -type f | wc -l

# Total size
du -sh ~/WindowsShare
du -sh ~/Documents/WindowsBackup
```

---

## Step 7: Cleanup

### Unmount Windows Share

**Via Finder:**
- Right-click the share in sidebar, click **Eject**

**Via Terminal:**
```bash
umount ~/WindowsShare
```

### Remove AnyDesk (Optional)

On Windows:
- Control Panel > Programs > Uninstall AnyDesk

On Mac:
```bash
brew uninstall --cask anydesk
```

---

## Quick Reference: Script URLs

### Mac Scripts

| Script | One-liner |
|--------|-----------|
| Mac Setup | `curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/new-mac.sh \| bash` |
| Transfer | `curl -fsSL https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/transfer-from-windows.sh -o transfer.sh && chmod +x transfer.sh && ./transfer.sh` |

### Windows Scripts (PowerShell)

| Script | Command |
|--------|---------|
| AnyDesk | `irm https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/install-anydesk.ps1 \| iex` |
| Full Backup | `iwr https://raw.githubusercontent.com/rtobrien/backup-helper/main/scripts/windows/backup-all.ps1 -OutFile backup.ps1; .\backup.ps1 -CreateShare` |

**Full URL reference:** [docs/github-raw-links.md](docs/github-raw-links.md)

---

## Troubleshooting

### Can't Connect to Windows Share

- Verify both devices are on the same network
- Check Windows IP address is correct (`ipconfig` in Command Prompt)
- Ensure Windows file sharing is enabled
- Try disabling Windows firewall temporarily

### Transfer is Slow

- Use wired Ethernet if possible
- Close bandwidth-heavy applications
- Large numbers of small files transfer slower than fewer large files

### Some Files Won't Copy

- Check for files in use (close applications)
- Some system files are protected
- Try running scripts as administrator

### Outlook PST Won't Export

- Close Outlook completely
- Use Classic Outlook, not New Outlook
- Disable Cached Exchange Mode first for full history

---

## Documentation Index

| Guide | Description |
|-------|-------------|
| [AnyDesk Setup](docs/anydesk-windows-setup.md) | Installing AnyDesk on Windows |
| [Microsoft 365 Backup](docs/microsoft-365-backup-guide.md) | Exporting Outlook, Teams, OneDrive |
| [Mac Preparation](docs/mac-device-preparation.md) | Setting up Mac for remote access |
| [Network Transfer](docs/network-file-transfer-guide.md) | SMB file sharing and transfer |
| [GitHub Links](docs/github-raw-links.md) | Script download URLs |

---

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review the detailed documentation for each step
3. Ensure all prerequisites are met
