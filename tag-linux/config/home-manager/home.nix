{ config, pkgs, lib, ... }:

{
  imports = [
    ../../../config/nix-config/home-manager.nix
  ];

  home.username = "adm-vdbeemt";
  home.homeDirectory = "/home/adm-vdbeemt";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # adjust to your Nix/Home Manager version

  programs.zsh.initExtra = "source ~/dev/ansible/dba-ansible-automation/dev-bin/shell-functions.rc;\nsource ~/.config/.jira/functions.zsh";
}

