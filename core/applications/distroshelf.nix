{ config, lib, pkgs, ... }:

{
  config = lib.mkIf (config.personalConfig.desktop != null) {
    environment.systemPackages = [ pkgs.distroshelf ];
  };
}
