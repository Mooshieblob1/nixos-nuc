{ config, pkgs, ... }:

{
  # Home Manager needs a state version.
  home.stateVersion = "25.05";

  # Let Home Manager manage itself
  programs.home-manager.enable = true;

  # Add some basic packages to your user profile
  home.packages = with pkgs; [
    htop
    neofetch
  ];
}
