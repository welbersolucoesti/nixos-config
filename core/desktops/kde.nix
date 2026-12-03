{ config, lib, pkgs, ... }:

{
  config = lib.mkIf (config.personalConfig.desktop == "kde") {
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    environment.systemPackages = [ pkgs.kdePackages.kcalc ];
  };
}
