{ config, lib, options, pkgs, ... }:

let
  desktop = config.personalConfig.desktop;
  dm = config.services.displayManager;
  xserver = config.services.xserver;
  greetd = config.services.greetd;
  greeter = dm.cosmic-greeter;
  cosmic = desktop == "cosmic";
  greeterCommand = ''${lib.getExe' pkgs.coreutils "env"} XCURSOR_THEME="''${XCURSOR_THEME:-Pop}" ${lib.getExe' greeter.package "cosmic-greeter-start"}'';
  initialCommand = ''${lib.getExe' pkgs.coreutils "env"} XCURSOR_THEME="''${XCURSOR_THEME:-Pop}" XDG_SESSION_TYPE=wayland systemd-cat -t cosmic-session ${lib.getExe' pkgs.cosmic-session "start-cosmic"}'';
  profile = if desktop == null then null else {
    kde = {
      label = "KDE Plasma";
      module = "plasma6";
      manager = "sddm";
      sessions = pkgs.kdePackages.plasma-workspace.sessions.providedSessions;
    };
    gnome = {
      label = "GNOME";
      module = "gnome";
      manager = "gdm";
      sessions = pkgs.gnome-session.sessions.providedSessions;
    };
    cosmic = {
      label = "COSMIC";
      module = "cosmic";
      manager = "cosmic-greeter";
      sessions = pkgs.cosmic-session.providedSessions;
    };
  }.${desktop};
  label = if profile == null then "Sem interface gráfica (TTY)" else profile.label;
  sessions = lib.concatMap (package: package.providedSessions) dm.sessionPackages;
  allowedSessions = if profile == null then [ ] else profile.sessions;
  extraSessions = lib.subtractLists allowedSessions sessions;
  enabledComponents = path: ignored:
    let
      declared = lib.attrByPath path { } options;
      components = lib.attrByPath path { } config;
      enabled = lib.filterAttrs
        (name: option: !(lib.elem name ignored) && lib.isOption (option.enable or { })
          && components.${name}.enable)
        declared;
    in map (name: lib.concatStringsSep "." (path ++ [ name "enable" ])) (lib.attrNames enabled);
  # O NixOS agrega as sessões de desktops e compositores no gerenciador de login.
  # Verifique também gerenciadores que podem iniciar uma sessão sem registrá-la.
  conflicts = enabledComponents [ "services" "desktopManager" ]
    (lib.optional (profile != null) profile.module)
    ++ enabledComponents [ "services" "displayManager" ]
      ([ "autoLogin" "generic" ] ++ lib.optional (profile != null) profile.manager)
    ++ map (name: "services.xserver.displayManager.${name}.enable")
      (lib.filter (name: xserver.displayManager.${name}.enable) [ "lightdm" "startx" "xpra" ])
    ++ lib.optional (extraSessions != [ ]) "sessões gráficas extras (${lib.concatStringsSep ", " extraSessions})"
    ++ lib.optional (dm.defaultSession != null && !(lib.elem dm.defaultSession allowedSessions))
      "services.displayManager.defaultSession"
    ++ lib.optional (!cosmic && greetd.enable) "services.greetd.enable"
    ++ lib.optionals cosmic (
      lib.optional (!greetd.enable) "services.greetd.enable precisa estar ativo para o COSMIC Greeter"
      ++ lib.optional (greetd.enable && (
        (greetd.settings.default_session.user or null) != "cosmic-greeter"
        || (greetd.settings.default_session.command or null) != greeterCommand
      )) "services.greetd.settings.default_session precisa iniciar o COSMIC Greeter"
      ++ lib.optional (greetd.enable && greetd.settings ? initial_session && (
        !dm.autoLogin.enable || dm.autoLogin.user == null
        || (greetd.settings.initial_session.user or null) != dm.autoLogin.user
        || (greetd.settings.initial_session.command or null) != initialCommand
      )) "services.greetd.settings.initial_session precisa corresponder ao login automático da COSMIC"
      ++ lib.optional (config.hardware.system76.power-daemon.enable && (
        config.services.power-profiles-daemon.enable || config.services.tuned.enable
        || config.services.tlp.enable || config.services.auto-cpufreq.enable
      )) "system76-power concorre com outro gerenciador de energia (power-profiles-daemon, tuned, TLP ou auto-cpufreq)"
    )
    ++ (if profile == null then
      lib.optional xserver.enable "services.xserver.enable"
      ++ lib.optional config.services.xrdp.enable "services.xrdp.enable"
      ++ lib.optional (dm.enable || ((config.systemd.services.display-manager or { }).enable or false))
        "gerenciador de login gráfico ativo"
      ++ lib.optional (config.systemd.defaultUnit == "graphical.target") "systemd.defaultUnit = graphical.target"
    else
      lib.optional (!dm.${profile.manager}.enable) "services.displayManager.${profile.manager}.enable precisa estar ativo"
      ++ lib.optional (!lib.any (session: lib.elem session sessions) allowedSessions) "sessão do perfil ausente");
in
{
  options.personalConfig.desktopConflict = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    internal = true;
    readOnly = true;
  };

  config.personalConfig.desktopConflict = if conflicts == [ ] then null else
    "Perfil ${label} incompatível com a configuração NixOS: ${lib.concatStringsSep "; " conflicts}. Revise as definições gráficas da máquina.";

  config.assertions = lib.optional (config.personalConfig.desktopConflict != null) {
    assertion = false;
    message = config.personalConfig.desktopConflict;
  };
}
