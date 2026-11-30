{ config, lib, options, pkgs, ... }:

let
  desktop = config.personalConfig.desktop;
  dm = config.services.displayManager;
  xserver = config.services.xserver;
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
