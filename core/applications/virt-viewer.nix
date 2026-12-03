{ config, lib, pkgs, ... }:

{
  # Cliente de console para as máquinas virtuais do libvirt.
  config = lib.mkIf (config.personalConfig.desktop != null) {
    environment.systemPackages = [ pkgs.virt-viewer ];
  };
}
