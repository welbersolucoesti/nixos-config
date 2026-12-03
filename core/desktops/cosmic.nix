{ config, lib, pkgs, ... }:

{
  config = lib.mkIf (config.personalConfig.desktop == "cosmic") {
    services.desktopManager.cosmic.enable = true;
    services.displayManager.cosmic-greeter.enable = true;

    services.pipewire.enable = lib.mkDefault true;
    services.pipewire.pulse.enable = lib.mkDefault true;
    services.printing.enable = lib.mkDefault true;

    # Greetd inclui a pilha PAM de login. O bloqueio usa cosmic-greeter.
    services.fprintd.enablePam = lib.mkDefault false;
    security.pam.services = {
      login = {
        fprintAuth = lib.mkDefault config.services.fprintd.enable;
        enableGnomeKeyring = lib.mkDefault config.services.gnome.gnome-keyring.enable;
      };
      cosmic-greeter.fprintAuth = lib.mkDefault config.services.fprintd.enable;
      polkit-1.fprintAuth = lib.mkDefault config.services.fprintd.enable;
    };

    environment.systemPackages = [
      pkgs.cosmic-ext-calculator
      pkgs.cosmic-ext-tweaks
      pkgs.enroll
    ];
  };
}
