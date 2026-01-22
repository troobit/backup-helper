# Mac Device Preparation Guide

This guide covers setting up a new Mac for remote support access and file transfer capabilities.

## Prerequisites

- macOS Sonoma or later (instructions may vary for older versions)
- Administrator access to the Mac
- Network connection (preferably on the same network as the Windows device for file transfer)

---

## 1. Enable Remote Login (SSH)

SSH allows secure command-line access to the Mac from another device.

### Via System Settings (GUI)

1. Open **System Settings** (Apple menu → System Settings)
2. Navigate to **General** → **Sharing**
3. Click the **info button (i)** next to **Remote Login**
4. Toggle **Remote Login** to **ON**
5. Under "Allow access for:", select either:
   - **All users** (easier but less secure)
   - **Only these users** (recommended - add specific users)
6. Note the SSH command shown (e.g., `ssh username@192.168.1.x`)

### Via Terminal (Script-friendly)

```bash
# Enable Remote Login for all users
sudo systemsetup -setremotelogin on

# Verify it's enabled
sudo systemsetup -getremotelogin
```

### To connect from another Mac or Linux machine:

```bash
ssh username@mac-ip-address
```

---

## 2. Enable Screen Sharing

Screen Sharing allows full desktop access using VNC protocol.

### Via System Settings (GUI)

1. Open **System Settings** (Apple menu → System Settings)
2. Navigate to **General** → **Sharing**
3. Click the **info button (i)** next to **Screen Sharing**
4. Toggle **Screen Sharing** to **ON**
5. Under "Allow access for:", select:
   - **All users** or
   - **Only these users** (add specific users)
6. Click **Computer Settings** to optionally:
   - Allow VNC viewers to control with password
   - Set a VNC password for non-Mac clients

### Via Terminal (Script-friendly)

```bash
# Enable Screen Sharing
sudo launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist

# Verify it's enabled
sudo launchctl list | grep screensharing
```

### To connect from another Mac:

1. Open **Finder**
2. Press **Cmd+K** or Go → Connect to Server
3. Enter: `vnc://mac-ip-address`
4. Authenticate with the Mac user's credentials

---

## 3. Configure Firewall for Remote Access

The macOS firewall needs to allow incoming connections for SSH and Screen Sharing.

### Via System Settings (GUI)

1. Open **System Settings** (Apple menu → System Settings)
2. Navigate to **Network** → **Firewall**
3. If Firewall is **OFF**, remote services will work without configuration
4. If Firewall is **ON**:
   - Click **Options**
   - Ensure **Block all incoming connections** is **OFF**
   - The system automatically allows enabled sharing services
   - Optionally add specific applications to the allowed list

### Via Terminal (Script-friendly)

```bash
# Check firewall status
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Disable firewall (if needed for testing)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off

# Enable firewall with automatic allow for signed apps
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsigned on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsignedapp on
```

### Verify ports are accessible:

```bash
# Check if SSH port (22) is listening
nc -zv localhost 22

# Check if VNC port (5900) is listening
nc -zv localhost 5900
```

---

## 4. Create Local Admin Account for Tech Support

Creating a dedicated admin account provides secure access for tech support.

### Via System Settings (GUI)

1. Open **System Settings** (Apple menu → System Settings)
2. Navigate to **Users & Groups**
3. Click the **Add User** button (may need to unlock with admin password)
4. Fill in the details:
   - **New Account**: Administrator
   - **Full Name**: Tech Support (or preferred name)
   - **Account Name**: techsupport (or preferred username)
   - **Password**: Set a secure password
5. Click **Create User**

### Via Terminal (Script-friendly)

```bash
# Create a new admin user
# Replace TECHSUPPORT_PASSWORD with a secure password
sudo sysadminctl -addUser techsupport \
    -fullName "Tech Support" \
    -password "TECHSUPPORT_PASSWORD" \
    -admin

# Verify the user was created
dscl . -read /Users/techsupport

# List all admin users
dscl . -read /Groups/admin GroupMembership
```

### Important Notes:

- Choose a strong password
- Document the credentials securely
- Consider enabling auto-login for the primary user if this is a shared device
- The tech support account can be disabled or removed after migration is complete

---

## 5. Install Homebrew

Homebrew is the package manager for macOS, required for installing additional tools.

### One-liner Installation (for users to run):

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Using the newmac.sh Script

The project includes `new-mac.sh` which installs Homebrew and essential tools:

```bash
# Download and run the setup script
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/backup-helper/main/new-mac.sh | bash
```

Or download first, review, then run:

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/backup-helper/main/new-mac.sh -o new-mac.sh
chmod +x new-mac.sh
./new-mac.sh
```

### Post-Installation (Apple Silicon Macs)

On M1/M2/M3 Macs, add Homebrew to your PATH:

```bash
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### Verify Installation

```bash
brew --version
```

---

## 6. Install AnyDesk on Mac

AnyDesk enables remote desktop access for support scenarios where Screen Sharing isn't available.

### Via Homebrew (Recommended)

```bash
brew install --cask anydesk
```

### Manual Installation

1. Visit https://anydesk.com/download
2. Download the macOS version
3. Open the DMG file
4. Drag AnyDesk to Applications folder
5. Open AnyDesk from Applications
6. Grant accessibility permissions when prompted

### First-Time Setup

1. Launch AnyDesk
2. When prompted, go to **System Settings** → **Privacy & Security** → **Accessibility**
3. Enable AnyDesk in the list
4. May also need Screen Recording permission:
   - **System Settings** → **Privacy & Security** → **Screen Recording**
   - Enable AnyDesk
5. Note your AnyDesk address (9-digit number)

### Connecting to Windows Device

1. Open AnyDesk on both Mac and Windows
2. On Mac, enter the Windows device's AnyDesk address
3. Click **Connect**
4. On Windows, accept the connection request

---

## Quick Setup Script

For convenience, here's a script that automates most of the above (requires running with admin privileges):

```bash
#!/bin/bash

echo "=== Mac Device Preparation Script ==="

# Enable Remote Login (SSH)
echo "Enabling Remote Login..."
sudo systemsetup -setremotelogin on

# Enable Screen Sharing
echo "Enabling Screen Sharing..."
sudo launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist

# Configure firewall to allow signed apps
echo "Configuring firewall..."
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsigned on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsignedapp on

# Install Homebrew if not present
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install AnyDesk
echo "Installing AnyDesk..."
brew install --cask anydesk

echo ""
echo "=== Setup Complete ==="
echo "Note: You'll need to manually:"
echo "  1. Create a tech support user account via System Settings"
echo "  2. Grant AnyDesk accessibility and screen recording permissions"
echo ""
echo "Your Mac's IP address:"
ipconfig getifaddr en0 || ipconfig getifaddr en1
```

---

## Troubleshooting

### SSH Connection Refused

- Verify Remote Login is enabled in System Settings
- Check firewall settings
- Ensure you're using the correct username and IP

### Screen Sharing Not Working

- Verify Screen Sharing is enabled
- Check firewall settings
- Try connecting via IP address instead of hostname
- Ensure the Mac isn't in sleep mode

### AnyDesk "Display not accessible"

- Grant Screen Recording permission in Privacy & Security settings
- Restart AnyDesk after granting permissions

### Homebrew Command Not Found (Apple Silicon)

Add to PATH:
```bash
eval "$(/opt/homebrew/bin/brew shellenv)"
```
