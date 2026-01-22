#!/bin/bash

echo "=== New Mac Setup Script ==="

# Install xcode dev tools
echo "Installing Xcode command line tools..."
xcode-select --install 2>/dev/null || echo "Xcode tools already installed"

# Install brew
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == "arm64" ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
else
    echo "Homebrew already installed"
fi

########### REMOTE ACCESS SETUP ################
echo "Enabling Remote Login (SSH)..."
sudo systemsetup -setremotelogin on 2>/dev/null || echo "Could not enable SSH (may need System Settings)"

echo "Enabling Screen Sharing..."
sudo launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist 2>/dev/null || echo "Could not enable Screen Sharing (may need System Settings)"

echo "Configuring firewall to allow signed apps..."
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsigned on 2>/dev/null
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsignedapp on 2>/dev/null

########### BREW PACKAGE LIST ################
echo "Installing packages via Homebrew..."
default=("defaultbrowser" "git" "google-chrome")

# Install AnyDesk for remote support
brew install --cask anydesk || echo "AnyDesk install failed"

# Install Claude Code
brew install claude-code || echo "Claude Code install failed"

for package in "${default[@]}"; do
    brew install --cask "$package" || brew install "$package" || echo "$package install failed with brew"
done

# Append zshrc customizations
curl -fsSL https://raw.githubusercontent.com/rtobrien/workscripts/main/macos/zshrc >> ~/.zshrc

echo ""
echo "=== Setup Complete ==="
echo "Note: You may need to manually grant AnyDesk accessibility/screen recording permissions"
echo ""
echo "Your Mac's IP address:"
ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "Could not determine IP"

