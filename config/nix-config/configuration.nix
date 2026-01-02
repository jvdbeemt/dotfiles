{ config, lib, pkgs, ... }:

{
  # List packages installed in system profile. To search by name, run:
  # $ nix-env -qaP | grep wget
  environment.systemPackages = with pkgs; [
    vim
    curl
    rcm
    git
    coreutils-full
    #gitAndTools.gitFull
  ];

  system.primaryUser = "Jurgen";

  homebrew = {
    enable = true;
    global.autoUpdate = false;

		casks = [
			"alfred"
			"amethyst"
			"obsidian"
			"tidal"
			#"todoist"
			"signal"
			"google-chrome"
			"skim"
			"wezterm"
			"slack"
			"spotify"
	  ];
  };

  users.users.Jurgen.home = "/Users/Jurgen";

  # Necessary for using flakes on this system.
  nix.settings.experimental-features = "nix-command flakes";

  # Create /etc/zshrc that loads the nix-darwin environment.
  programs.zsh.enable = true; # default shell on catalina
  # programs.fish.enable = true;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  nix.enable = false;
}
