#!/bin/bash

# Install xcode dev tools
xcode-select --install

# Install brew
eval $(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)

########### BREW PACKAGE LIST ################
default=("defaultbrowser" "git" "google-chrome")
brew install anydesk
brew install claude-code

#for package in $work+$default; do
for package in $default; do
  brew install --cask $package || brew install $package || echo "$package install failed with brew"
done

curl https://raw.githubusercontent.com/rtobrien/workscripts/main/macos/zshrc >> ~/.zshrc

