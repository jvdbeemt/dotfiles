#!/bin/bash

echo "Bootstrapping OSX installation"
read -p "Are you sure you would like to continue?" REPLY </dev/tty

# Check if CLI tools are already installed
if ! xcode-select -p &>/dev/null; then
    echo "Installing Xcode Command Line Tools..."

    # Create placeholder to force CLI tools to install via softwareupdate
    touch /tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress

    # Find the CLI Tools update name
    PROD=$(softwareupdate -l | grep -E '\* Command Line Tools' | head -n 1 | awk -F'*' '{print $2}' | sed -e 's/^ *//')

    # Install it
    softwareupdate -i "$PROD" --verbose

    # Remove the placeholder
    rm /tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress

    # Set the CLI tools path
    xcode-select --switch /Library/Developer/CommandLineTools

    echo "Xcode Command Line Tools installed."
else
    echo "Xcode Command Line Tools already installed."
fi

if ! [[ $REPLY =~ ^[Yy]$ ]]
then
  echo "Exiting";
  exit;
fi

echo "Installing NIX"
curl \
  --proto '=https' \
  --tlsv1.2 \
  -sSf \
  -L curl -L https://nixos.org/nix/install | sh

echo "Loading the NIX shell"
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

echo "Enter the nix shell to checkout our dotfiles, and install them"
nix-shell -p rcm git --run "git clone git@github.com:jvdbeemt/dotfiles.git/.dotfiles && env RCRC=~/.dotfiles/host-laptop/rcrc rcup"

echo "Installed dotfiles and NIX, installing nix-darwin"
echo
echo "Creating necessary directories:"
echo " - /etc/nix-darwin"
sudo mkdir /etc/nix-darwin
sudo chown $(id -nu):$(id -ng) /etc/nix-darwin
sudo ln -s ~/.config/nix-config/flake.nix /etc/nix-darwin/flake.nix

echo "Replace hostname with correct hostname"
sed -i '' -E "s/(darwinConfigurations\.\")[^\"]+\"/\1$(scutil --get LocalHostName)\"/" ~/.dotfiles/config/nix-config/flake.nix

echo "Installing nix-darwin...."
sudo nix run nix-darwin/master#darwin-rebuild -- switch

echo "Setting up environment"
rm ~/.nix-profile
ln -s /etc/profiles/per-user/jurgen ~/.nix-profile

rbw config set email jurgen@vdbeemt.nl


