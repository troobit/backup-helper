# Network File Transfer Guide

Transfer files from a Windows PC to a Mac over the local network using SMB (Server Message Block) file sharing.

## Prerequisites

- Both devices on the same network (wired or Wi-Fi)
- Windows PC with files to transfer
- Mac with sufficient storage space
- Windows user account credentials

---

## 1. Find Your Windows IP Address

You'll need the Windows PC's IP address to connect from the Mac.

### Method 1: Settings App

1. Click the **Start** menu
2. Open **Settings** (gear icon)
3. Go to **Network & Internet**
4. Click **Wi-Fi** or **Ethernet** (depending on connection)
5. Click your network connection name
6. Scroll down to find **IPv4 address** (e.g., `192.168.1.105`)

### Method 2: Command Prompt

1. Press **Win + R**, type `cmd`, press Enter
2. Type: `ipconfig`
3. Look for **IPv4 Address** under your active adapter:

```
Ethernet adapter Ethernet:
   IPv4 Address. . . . . . . . . . : 192.168.1.105
   Subnet Mask . . . . . . . . . . : 255.255.255.0
   Default Gateway . . . . . . . . : 192.168.1.1
```

### Method 3: PowerShell One-liner

```powershell
(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notlike "*Loopback*" -and $_.PrefixOrigin -ne "WellKnown" }).IPAddress
```

**Write down the IP address** - you'll need it to connect from the Mac.

---

## 2. Enable Windows File Sharing (SMB)

### Step 1: Enable Network Discovery and File Sharing

1. Open **Control Panel** (search for it in Start menu)
2. Go to **Network and Sharing Center**
3. Click **Change advanced sharing settings** (left sidebar)
4. Under your current profile (Private or Public):
   - Turn ON **Network discovery**
   - Turn ON **File and printer sharing**
5. Scroll to **All Networks**:
   - Turn ON **Public folder sharing** (optional)
   - Select **128-bit encryption**
   - Turn OFF **Password protected sharing** (for easier access) OR leave ON for security
6. Click **Save changes**

### Step 2: Verify SMB is Enabled

1. Press **Win + R**
2. Type `optionalfeatures` and press Enter
3. Ensure **SMB 1.0/CIFS File Sharing Support** has at least **SMB 1.0/CIFS Client** checked
4. **SMB Direct** should be enabled if available
5. Click **OK** and restart if prompted

**Note**: Modern systems use SMB2/SMB3 by default, which is preferred. SMB1 is only needed for older devices.

---

## 3. Create and Share a Folder

### Step 1: Create Your Export Folder

1. Open **File Explorer**
2. Navigate to a location with enough space (e.g., `C:\` or `D:\`)
3. Right-click → **New** → **Folder**
4. Name it something clear, like `WindowsExport` or `BackupShare`

### Step 2: Copy Your Backup Data

Move or copy all exported data into this folder:
- Outlook PST files
- OneDrive data
- Desktop and Documents folders
- Teams export data
- Any other backup files

You can organize with subfolders:
```
WindowsExport/
├── Outlook/
│   └── outlook-backup.pst
├── OneDrive/
│   └── [all OneDrive files]
├── Desktop/
├── Documents/
└── Teams/
    └── [Teams export files]
```

### Step 3: Share the Folder

1. Right-click the `WindowsExport` folder
2. Select **Properties**
3. Go to the **Sharing** tab
4. Click **Share...**
5. In the dropdown, type `Everyone` and click **Add**
6. Set permission level:
   - **Read** - if Mac should only copy files
   - **Read/Write** - if Mac needs to modify files
7. Click **Share**
8. Note the **Network path** shown (e.g., `\\DESKTOP-ABC123\WindowsExport`)
9. Click **Done**

### Alternative: Advanced Sharing (More Control)

1. Right-click folder → **Properties** → **Sharing** tab
2. Click **Advanced Sharing**
3. Check **Share this folder**
4. Set the **Share name** (e.g., `WindowsExport`)
5. Click **Permissions**:
   - Add `Everyone` with Read (or Full Control for read/write)
6. Click **OK** → **Apply** → **Close**

---

## 4. Mount Windows Share from Mac

### Method 1: Finder (GUI)

1. Open **Finder**
2. Press **Cmd + K** (or Go → Connect to Server)
3. Enter the server address:
   ```
   smb://192.168.1.105/WindowsExport
   ```
   Replace `192.168.1.105` with your Windows IP address
4. Click **Connect**
5. When prompted:
   - Select **Registered User**
   - Enter Windows **username** and **password**
   - Optionally check **Remember this password in my keychain**
6. Click **Connect**
7. The share appears in Finder sidebar and on Desktop

### Method 2: Terminal Command

```bash
# Create a mount point
mkdir -p ~/WindowsShare

# Mount the SMB share
mount_smbfs "//WindowsUsername@192.168.1.105/WindowsExport" ~/WindowsShare
```

You'll be prompted for the Windows password.

### Method 3: Mount Script

Save as `mount-windows-share.sh`:

```bash
#!/bin/bash

# Configuration - UPDATE THESE VALUES
WINDOWS_IP="192.168.1.105"
SHARE_NAME="WindowsExport"
WINDOWS_USER="YourWindowsUsername"
MOUNT_POINT="$HOME/WindowsShare"

# Create mount point if it doesn't exist
if [ ! -d "$MOUNT_POINT" ]; then
    mkdir -p "$MOUNT_POINT"
    echo "Created mount point: $MOUNT_POINT"
fi

# Check if already mounted
if mount | grep -q "$MOUNT_POINT"; then
    echo "Share already mounted at $MOUNT_POINT"
    exit 0
fi

# Mount the share
echo "Mounting //$WINDOWS_IP/$SHARE_NAME..."
echo "Enter Windows password when prompted:"

mount_smbfs "//$WINDOWS_USER@$WINDOWS_IP/$SHARE_NAME" "$MOUNT_POINT"

if [ $? -eq 0 ]; then
    echo "Successfully mounted to $MOUNT_POINT"
    echo "Access files at: $MOUNT_POINT"
    open "$MOUNT_POINT"
else
    echo "Failed to mount. Check:"
    echo "  - Windows IP address is correct"
    echo "  - Share name is correct"
    echo "  - Windows username and password are correct"
    echo "  - Both devices are on the same network"
    exit 1
fi
```

Run with:
```bash
chmod +x mount-windows-share.sh
./mount-windows-share.sh
```

---

## 5. Copy Files to Mac

### Method 1: Finder Drag and Drop

1. Open the mounted Windows share in Finder
2. Open a second Finder window to your destination (e.g., Desktop or Documents)
3. Select files/folders to copy
4. Drag from share to local folder (or Cmd+C, Cmd+V)
5. Wait for copy to complete

### Method 2: Terminal rsync (Recommended for Large Transfers)

```bash
# Copy entire share to local folder
rsync -avh --progress ~/WindowsShare/ ~/Documents/WindowsBackup/

# Or copy specific folders
rsync -avh --progress ~/WindowsShare/Outlook/ ~/Documents/Backup/Outlook/
rsync -avh --progress ~/WindowsShare/OneDrive/ ~/Documents/Backup/OneDrive/
```

**rsync benefits**:
- Shows progress for each file
- Can resume interrupted transfers
- Preserves timestamps and permissions

### Method 3: Copy Script

Save as `copy-from-windows.sh`:

```bash
#!/bin/bash

# Configuration
SOURCE_DIR="$HOME/WindowsShare"
DEST_DIR="$HOME/Documents/WindowsBackup"
LOG_FILE="$HOME/Documents/transfer-log.txt"

# Check if source is mounted
if [ ! -d "$SOURCE_DIR" ] || [ -z "$(ls -A $SOURCE_DIR 2>/dev/null)" ]; then
    echo "Error: Windows share not mounted or empty at $SOURCE_DIR"
    echo "Run the mount script first."
    exit 1
fi

# Create destination
mkdir -p "$DEST_DIR"

echo "=== Windows to Mac File Transfer ===" | tee "$LOG_FILE"
echo "Source: $SOURCE_DIR" | tee -a "$LOG_FILE"
echo "Destination: $DEST_DIR" | tee -a "$LOG_FILE"
echo "Started: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Calculate total size
echo "Calculating total size..." | tee -a "$LOG_FILE"
TOTAL_SIZE=$(du -sh "$SOURCE_DIR" 2>/dev/null | cut -f1)
echo "Total to transfer: $TOTAL_SIZE" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Copy with rsync
echo "Starting transfer..." | tee -a "$LOG_FILE"
rsync -avh --progress "$SOURCE_DIR/" "$DEST_DIR/" 2>&1 | tee -a "$LOG_FILE"

if [ $? -eq 0 ]; then
    echo "" | tee -a "$LOG_FILE"
    echo "=== Transfer Complete ===" | tee -a "$LOG_FILE"
    echo "Completed: $(date)" | tee -a "$LOG_FILE"
    echo "Files copied to: $DEST_DIR" | tee -a "$LOG_FILE"

    # Open destination folder
    open "$DEST_DIR"
else
    echo "" | tee -a "$LOG_FILE"
    echo "=== Transfer Failed ===" | tee -a "$LOG_FILE"
    echo "Check log at: $LOG_FILE" | tee -a "$LOG_FILE"
    exit 1
fi
```

Run with:
```bash
chmod +x copy-from-windows.sh
./copy-from-windows.sh
```

---

## 6. Verify File Integrity

After transfer, verify files copied correctly.

### Quick Verification

```bash
# Compare file counts
echo "Source files:"
find ~/WindowsShare -type f | wc -l

echo "Destination files:"
find ~/Documents/WindowsBackup -type f | wc -l

# Compare total sizes
echo "Source size:"
du -sh ~/WindowsShare

echo "Destination size:"
du -sh ~/Documents/WindowsBackup
```

### Detailed Verification with Checksums

For critical data, verify with checksums:

```bash
# Generate checksums for source (run on mounted share)
find ~/WindowsShare -type f -exec md5 {} \; > ~/source-checksums.txt

# Generate checksums for destination
find ~/Documents/WindowsBackup -type f -exec md5 {} \; > ~/dest-checksums.txt

# Compare (should show no differences for matching files)
diff <(sort ~/source-checksums.txt) <(sort ~/dest-checksums.txt)
```

### Verification Script

Save as `verify-transfer.sh`:

```bash
#!/bin/bash

SOURCE_DIR="$HOME/WindowsShare"
DEST_DIR="$HOME/Documents/WindowsBackup"

echo "=== File Transfer Verification ==="
echo ""

# Check file counts
SOURCE_COUNT=$(find "$SOURCE_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')
DEST_COUNT=$(find "$DEST_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')

echo "File count comparison:"
echo "  Source: $SOURCE_COUNT files"
echo "  Destination: $DEST_COUNT files"

if [ "$SOURCE_COUNT" -eq "$DEST_COUNT" ]; then
    echo "  Status: MATCH"
else
    echo "  Status: MISMATCH - $(($SOURCE_COUNT - $DEST_COUNT)) files difference"
fi
echo ""

# Check sizes
SOURCE_SIZE=$(du -s "$SOURCE_DIR" 2>/dev/null | cut -f1)
DEST_SIZE=$(du -s "$DEST_DIR" 2>/dev/null | cut -f1)

echo "Size comparison (in KB):"
echo "  Source: $SOURCE_SIZE"
echo "  Destination: $DEST_SIZE"

# Allow 1% tolerance for filesystem differences
TOLERANCE=$((SOURCE_SIZE / 100))
DIFF=$((SOURCE_SIZE - DEST_SIZE))
if [ ${DIFF#-} -le $TOLERANCE ]; then
    echo "  Status: MATCH (within tolerance)"
else
    echo "  Status: MISMATCH - difference: $DIFF KB"
fi
echo ""

# List any potentially missing files
echo "Checking for missing files..."
MISSING_COUNT=0
while IFS= read -r file; do
    relative_path="${file#$SOURCE_DIR/}"
    dest_file="$DEST_DIR/$relative_path"
    if [ ! -f "$dest_file" ]; then
        echo "  Missing: $relative_path"
        MISSING_COUNT=$((MISSING_COUNT + 1))
    fi
done < <(find "$SOURCE_DIR" -type f 2>/dev/null)

if [ $MISSING_COUNT -eq 0 ]; then
    echo "  No missing files detected"
fi
echo ""

# Summary
echo "=== Verification Summary ==="
if [ "$SOURCE_COUNT" -eq "$DEST_COUNT" ] && [ ${DIFF#-} -le $TOLERANCE ]; then
    echo "Transfer verified successfully!"
else
    echo "Transfer may be incomplete - review details above"
fi
```

Run with:
```bash
chmod +x verify-transfer.sh
./verify-transfer.sh
```

---

## 7. Unmount and Cleanup

After verification, safely unmount the share:

### Via Finder

1. Right-click the mounted share in Finder sidebar
2. Click **Eject** (or press the eject icon)

### Via Terminal

```bash
# Unmount the share
umount ~/WindowsShare

# Or force unmount if busy
diskutil unmount force ~/WindowsShare
```

---

## Troubleshooting

### "Connection Failed" from Mac

- Verify Windows IP address is correct
- Ensure both devices are on the same network
- Check Windows firewall isn't blocking SMB (port 445)
- Try disabling Windows firewall temporarily for testing

### "Permission Denied"

- Verify Windows share permissions include your user or "Everyone"
- Check you're using correct Windows username and password
- Try using the full Windows username: `COMPUTERNAME\Username`

### Slow Transfer Speeds

- Use wired Ethernet for both devices if possible
- Close other network-heavy applications
- Check for network congestion
- Large numbers of small files transfer slower than fewer large files

### Share Not Visible

On Windows:
1. Ensure network profile is set to **Private** (not Public)
2. Verify sharing is enabled in advanced sharing settings
3. Restart the "Server" service: `net stop server && net start server`

### Mac Can't Find Windows Computer

Try connecting by IP address directly instead of computer name:
```
smb://192.168.1.105/ShareName
```

---

## Quick Reference

### Windows Commands

```powershell
# Find IP address
ipconfig | findstr IPv4

# List all shares
net share

# Create share from command line
net share WindowsExport=C:\WindowsExport /grant:Everyone,READ
```

### Mac Commands

```bash
# Connect to share
open "smb://192.168.1.105/WindowsExport"

# Mount via terminal
mount_smbfs "//user@192.168.1.105/WindowsExport" ~/WindowsShare

# Copy files
rsync -avh --progress ~/WindowsShare/ ~/Backup/

# Unmount
umount ~/WindowsShare
```
