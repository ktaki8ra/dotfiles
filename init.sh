#!/bin/sh

set -e

if [ "$(uname)" != "Darwin" ]; then
    echo "Not MacOS."
    exit 1
fi

ARCH="$(uname -m)"

if [ "$ARCH" = "arm64" ]; then
    if ! pkgutil --pkg-info com.apple.pkg.RosettaUpdateAuto >/dev/null 2>&1; then
        /usr/sbin/softwareupdate --install-rosetta --agree-to-license
    fi
fi

if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode Command Line Tools are not installed. Install those of Xcode."
    xcode-select --install || true
    exit 1
fi

if [ ! -x /opt/homebrew/bin/brew ] && [ "$ARCH" = "arm64" ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ ! -x /opt/homebrew/bin/brew ]; then
    echo "Homebrew not found."
    exit 1
fi

if [ "$ARCH" = "arm64" ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)" >> /dev/null
fi

brew update
brew bundle install --file="./Brewfile" --no-upgrade --verbose

echo "Setup completed."
