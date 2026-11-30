{ config, lib, pkgs, ... }:

{
  imports = [ ./kde/session.nix ];

  config = lib.mkIf (config.personalConfig.desktop == "kde") {
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    environment.systemPackages = [
      pkgs.kdePackages.kcalc
      # O KGlobalAccel carrega os atalhos configurados antes dos padrões de aplicativos.
      (pkgs.writeTextDir "share/applications/noir-configurator.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=Noir
        Icon=utilities-terminal
        OnlyShowIn=KDE;
        Exec=${lib.getExe pkgs.kdePackages.konsole} --separate -e /run/current-system/sw/bin/noir-session
        X-KDE-Shortcuts=Meta+N
      '')
    ];

    # O KConfig bloqueia somente a restauração da sessão, inclusive em contas existentes.
    environment.etc."xdg/ksmserverrc".text = ''
      [General]
      loginMode[$i]=emptySession
    '';

    environment.etc."xdg/powerdevilrc".text = ''
      [AC][SuspendAndShutdown]
      AutoSuspendAction[$i]=0
    '';

    environment.etc."xdg/kcminputrc".text =
      (import ./kwin-settings.nix config.personalConfig.wallpaper).input;
  };
}
