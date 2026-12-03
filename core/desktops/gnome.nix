{ config, lib, ... }:

{
  config = lib.mkIf (config.personalConfig.desktop == "gnome") {
    services.desktopManager.gnome.enable = true;
    services.displayManager.gdm.enable = true;
    programs.gnome-terminal.enable = true;
  };
}
