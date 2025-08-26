{ pkgs, lib, ... }:
{
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vaapiVdpau
      libvdpau-va-gl
    ];
  };

  # Add VAAPI-capable groups to your user (merged with your existing groups)
  users.users.blob.extraGroups = lib.mkAfter [ "video" "render" ];
}
