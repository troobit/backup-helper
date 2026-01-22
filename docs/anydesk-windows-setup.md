# AnyDesk Installation Guide for Windows

This guide helps Windows users install AnyDesk to receive remote support from a Mac user.

## Quick Download

**Download AnyDesk directly:** [https://anydesk.com/download](https://anydesk.com/download)

Or use the direct link: [https://download.anydesk.com/AnyDesk.exe](https://download.anydesk.com/AnyDesk.exe)

## Method 1: Manual Installation (Recommended for Most Users)

### Step 1: Download AnyDesk

1. Open your web browser (Chrome, Edge, Firefox)
2. Go to **https://anydesk.com/download**
3. Click the **"Download Now"** button for Windows
4. The file `AnyDesk.exe` will download to your Downloads folder

### Step 2: Run AnyDesk

1. Open your **Downloads** folder
2. Double-click **AnyDesk.exe**
3. If Windows asks "Do you want to allow this app to make changes?", click **Yes**

### Step 3: Get Your AnyDesk Address

1. AnyDesk will open and show a window
2. Look for **"This Desk"** - you'll see a 9-digit number (like `123 456 789`)
3. **This is your AnyDesk Address** - share this with your support person

### Step 4: Accept the Connection

1. When your support person connects, you'll see a popup
2. Click **"Accept"** to allow them to view and control your computer
3. You can click **"Disconnect"** at any time to end the session

## Method 2: PowerShell Script (For Advanced Users)

If you're comfortable with PowerShell, run this command as Administrator:

```powershell
# Download and run the installation script
Invoke-WebRequest -Uri "https://download.anydesk.com/AnyDesk.exe" -OutFile "$env:TEMP\AnyDesk.exe"; Start-Process "$env:TEMP\AnyDesk.exe"
```

Or for a one-liner that downloads and opens AnyDesk:

```powershell
irm https://download.anydesk.com/AnyDesk.exe -OutFile $env:TEMP\AnyDesk.exe; & $env:TEMP\AnyDesk.exe
```

## Troubleshooting

### "Windows protected your PC" message
1. Click **"More info"**
2. Click **"Run anyway"**

### AnyDesk won't start
1. Make sure you downloaded from the official site (anydesk.com)
2. Try right-clicking the file and selecting **"Run as administrator"**

### Can't find your AnyDesk Address
- The address is shown in the top-left of the AnyDesk window
- It's labeled **"This Desk"** or **"Your Address"**
- It's a 9-digit number separated by spaces (e.g., `123 456 789`)

### Connection keeps failing
- Check your internet connection
- Make sure no firewall is blocking AnyDesk
- Try restarting AnyDesk

## Security Notes

- Only share your AnyDesk address with people you trust
- You can set a password for unattended access (not needed for one-time support)
- You maintain control and can disconnect at any time
- AnyDesk shows when someone is connected to your computer

## For Mac Support Person

To connect from your Mac:

1. Install AnyDesk: `brew install --cask anydesk`
2. Open AnyDesk
3. Enter the Windows user's 9-digit AnyDesk address
4. Click **Connect**
5. Wait for the Windows user to accept the connection
