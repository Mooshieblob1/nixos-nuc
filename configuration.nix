# /etc/nixos/configuration.nix
# A minimal, headless server configuration for a NUC.

{ config, pkgs, ... }:

# Bring in nixpkgs-unstable for newer packages if needed.
let
  unstable = import (builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz") {
    config = { allowUnfree = true; };
  };
in
{
  imports = [
    ./hardware-configuration.nix
    <home-manager/nixos>

    # New: modularize small system tweaks
    ./modules/zram.nix
    ./modules/samba-windows.nix
    ./modules/hw-graphics.nix
    ./modules/housekeeping.nix
  ];

  # --------------------------------------------------------------------
  # --- 1. System, Bootloader & Nix Settings ---
  # --------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  nixpkgs.config.allowUnfree = true;

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  # --------------------------------------------------------------------
  # --- 2. Networking & Time ---
  # --------------------------------------------------------------------
  networking.hostName = "nixos-nuc";
  networking.networkmanager.enable = true;

  # Base firewall now tightened; SMB is handled by services.samba.openFirewall
  networking.firewall.enable = true;

  time.timeZone = "Australia/Perth";
  i18n.defaultLocale = "en_AU.UTF-8";

  # --------------------------------------------------------------------
  # --- 3. Users & Environment ---
  # --------------------------------------------------------------------
  users.users.blob = {
    isNormalUser = true;
    description = "blob";
    extraGroups = [ "networkmanager" "wheel" "podman" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;

  environment.systemPackages = with pkgs; [
    git
    lf
    podman-compose
    kitty
    curl
    wget
    btop
  ];

  # Home Manager: import your existing home.nix and our HM cloudflared module
  home-manager.extraSpecialArgs = { unstable = unstable; };
  home-manager.users.blob = {
    imports = [
      ./home.nix
      ./home-modules/cloudflared.nix
    ];
  };

  # --------------------------------------------------------------------
  # --- 4. Services & Virtualization ---
  # --------------------------------------------------------------------
  services.openssh.enable = true;

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # Filesystems
  fileSystems."/srv/nas" = {
    device = "/dev/disk/by-uuid/5ad0baaf-fe13-4125-a4cc-48a610546c7a";
    fsType = "ext4";
    options = [ "noatime" "nodiratime" ];
  };

  # Keep your existing swap device
  swapDevices = [
    { device = "/dev/disk/by-uuid/1d4870cc-6bb0-4d0b-b8ae-624ec086c92f"; }
  ];

  # --------------------------------------------------------------------
  # --- 5. System State ---
  # --------------------------------------------------------------------
  system.stateVersion = "25.05";
}
