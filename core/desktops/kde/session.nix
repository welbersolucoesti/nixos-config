{ config, lib, pkgs, ... }:

let
  inherit (config.personalConfig) wallpaper;
  kwinSettings = import ../kwin-settings.nix wallpaper;
  wallpaperName = "Noir";
  wallpaperMetadata = pkgs.writeText "noir-wallpaper-metadata.json" (builtins.toJSON {
    KPackageStructure = "Wallpaper/Images";
    KPlugin = {
      Id = wallpaperName;
      Name = "Noir";
    };
  });
  theme = "org.noir.breezedark.desktop";
  themePath = "share/plasma/look-and-feel/${theme}";
  breezeDark = "${pkgs.kdePackages.plasma-workspace}/share/plasma/look-and-feel/org.kde.breezedark.desktop";
  themeMetadata = pkgs.writeText "noir-breeze-dark-metadata.json" (builtins.toJSON {
    KPackageStructure = "Plasma/LookAndFeel";
    KPlugin = {
      Id = theme;
      Name = "Breeze Dark (Noir)";
      Description = "Aparência Breeze Dark com o layout inicial do Noir";
      Authors = [ { Name = "KDE Visual Design Group"; } ];
    };
  });
  gtkSettings = ''
    [Settings]
    gtk-application-prefer-dark-theme=true
  '';
  launcherPackages = {
    browser = pkgs.google-chrome;
    code = pkgs.vscode;
    dbeaver = pkgs.dbeaver-bin;
    files = pkgs.kdePackages.dolphin;
    idea = pkgs.jetbrains.idea;
    postman = pkgs.postman;
    settings = pkgs.kdePackages.systemsettings;
  };
  qdbus = lib.getExe' pkgs.kdePackages.qttools "qdbus";
  updateWallpaper = pkgs.writeShellScript "noir-plasma-wallpaper" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils config.systemd.package ]}
    export NOIR_QDBUS=${qdbus}
    exec ${lib.getExe pkgs.bash} ${./apply-wallpaper.sh} \
      ${themeWithLayout}/share/noir/kde/setup-session.js ${lib.escapeShellArg "file://${wallpaper}"}
  '';
  migrateFavorites = pkgs.writeShellScript "noir-plasma-favorites" ''
    export PATH=${lib.makeBinPath [ pkgs.gnused pkgs.kdePackages.kconfig ]}
    export NOIR_QDBUS=${qdbus}
    read -r ideaId < ${themeWithLayout}/share/noir/kde/idea-id
    exec ${lib.getExe pkgs.bash} ${./migrate-favorites.sh} "$ideaId"
  '';
  # O identificador próprio evita que o wrapper do Plasma priorize o pacote original.
  themeWithLayout = pkgs.runCommand "noir-breeze-dark-layout" {
    nativeBuildInputs = [ pkgs.imagemagick ];
  } ''
    resolveLauncher() {
      local package=$1
      local desktop
      local -a candidates=()
      for desktop in "$package"/share/applications/*.desktop; do
        [[ -f "$desktop" ]] || continue
        if awk '
          /^\[Desktop Entry\]\r?$/ { entry = 1; next }
          /^\[/ { if (entry) exit }
          entry {
            sub(/\r$/, "")
            if ($0 == "Type=Application") application = 1
            if ($0 ~ /^Exec=.+/ || $0 == "DBusActivatable=true") executable = 1
            if ($0 == "NoDisplay=true" || $0 == "Hidden=true" ||
                $0 ~ /^NotShowIn=([^;]*;)*KDE(;|$)/ ||
                ($0 ~ /^OnlyShowIn=/ && $0 !~ /^OnlyShowIn=([^;]*;)*KDE(;|$)/)) hidden = 1
          }
          END { exit !(application && executable && !hidden) }
        ' "$desktop"; then
          candidates+=("''${desktop##*/}")
        fi
      done
      if [[ ''${#candidates[@]} != 1 || ! "''${candidates[0]}" =~ ^[A-Za-z0-9_.-]+\.desktop$ ]]; then
        printf 'Esperava um lançador visível no KDE em %s. Encontrados: %s\n' \
          "$package" "''${candidates[*]}" >&2
        return 1
      fi
      printf '%s\n' "''${candidates[0]}"
    }

    declare -A launchers
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (
      name: package: "launchers[${name}]=$(resolveLauncher ${package})"
    ) launcherPackages)}

    themeDir="$out/${themePath}"
    contents="$themeDir/contents"
    test -f "${breezeDark}/contents/defaults"
    sessionDir="$out/share/noir/kde"
    mkdir -p "$contents/layouts" "$sessionDir"
    # O KPackage exige que os arquivos estejam dentro do diretório do tema.
    cp ${themeMetadata} "$themeDir/metadata.json"
    sed '/^\[Wallpaper\]$/,/^\[/ s/^Image=.*/Image=${wallpaperName}/' \
      "${breezeDark}/contents/defaults" > "$contents/defaults"
    grep -qx 'Image=${wallpaperName}' "$contents/defaults"
    cp -r "${breezeDark}/contents/previews" "$contents/previews"
    {
      printf 'const noirDockLaunchers = ["preferred://browser"'
      for app in idea code dbeaver files; do
        printf ', "applications:%s"' "''${launchers[$app]}"
      done
      printf '];\n'
      cat ${./layout.js}
    } > "$contents/layouts/org.kde.plasma.desktop-layout.js"
    {
      printf '[General]\nIgnoreDefaults=true\nPrepend=preferred://browser;'
      for app in settings files idea dbeaver code postman; do
        printf '%s;' "''${launchers[$app]}"
      done
      printf '\n'
    } > "$sessionDir/kicker-extra-favoritesrc"
    {
      printf '[Default Applications]\n'
      for mime in x-scheme-handler/http x-scheme-handler/https text/html; do
        printf '%s=%s;\n' "$mime" "''${launchers[browser]}"
      done
    } > "$sessionDir/kde-mimeapps.list"
    printf '%s\n' "''${launchers[idea]}" > "$sessionDir/idea-id"
    {
      printf 'const noirIdeaLauncher = "applications:%s";\n' "''${launchers[idea]}"
      printf 'const noirWallpaper = %s;\n' ${lib.escapeShellArg (builtins.toJSON "file://${wallpaper}")}
      cat ${./setup-session.js}
    } > "$sessionDir/setup-session.js"

    # O plugin de imagem usa um pacote de wallpaper como padrão do tema.
    wallpaperDir="$out/share/wallpapers/${wallpaperName}"
    mkdir -p "$wallpaperDir/contents/images"
    cp ${wallpaperMetadata} "$wallpaperDir/metadata.json"
    image=$(magick '${wallpaper}[0]' -format '%wx%h.%m' info:)
    [[ "$image" =~ ^[1-9][0-9]*x[1-9][0-9]*\.[A-Za-z0-9]+$ ]]
    cp ${wallpaper} "$wallpaperDir/contents/images/''${image,,}"
  '';
in
{
  config = lib.mkIf (config.personalConfig.desktop == "kde") {
    assertions = lib.mapAttrsToList (_: package: {
      assertion = lib.any (installed: toString installed == toString package) config.environment.systemPackages;
      message = "O lançador de ${lib.getName package} no perfil KDE exige que o pacote esteja instalado no sistema.";
    }) launcherPackages;

    environment.systemPackages = [ themeWithLayout ];

    systemd.user.services.noir-plasma-favorites = {
      description = "Migrar os favoritos legados do Noir no KDE";
      wantedBy = [ "plasma-plasmashell.service" ];
      before = [ "plasma-plasmashell.service" ];
      # O KWin exporta WAYLAND_DISPLAY antes do KSMServer. Só então a consulta
      # da migração pode ativar o KActivityManager pelo D-Bus.
      requisite = [ "plasma-ksmserver.service" ];
      after = [ "plasma-ksmserver.service" ];
      partOf = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = migrateFavorites;
      };
    };

    systemd.user.services.noir-plasma-wallpaper = {
      description = "Aplicar e verificar o wallpaper e os lançadores do Noir no Plasma";
      wantedBy = [ "plasma-plasmashell.service" ];
      after = [ "plasma-plasmashell.service" ];
      partOf = [ "plasma-plasmashell.service" "graphical-session.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        TimeoutStartSec = "45s";
        ExecStart = updateWallpaper;
      };
    };

    environment.etc = {
      "xdg/kdeglobals".text = ''
        [General]
        ColorScheme[$i]=BreezeDark

        [Icons]
        Theme[$i]=breeze-dark

        [KDE]
        LookAndFeelPackage[$i]=${theme}
        widgetStyle[$i]=Breeze
      '';

      "xdg/plasmarc".text = ''
        [Theme]
        name[$i]=default
      '';

      "xdg/kwinrc".text = kwinSettings.desktops + "\n" + kwinSettings.plugins + "\n" + kwinSettings.windows;

      "xdg/kicker-extra-favoritesrc".source = "${themeWithLayout}/share/noir/kde/kicker-extra-favoritesrc";
      "xdg/kde-mimeapps.list".source = "${themeWithLayout}/share/noir/kde/kde-mimeapps.list";

      "xdg/gtk-3.0/settings.ini".text = gtkSettings;
      "xdg/gtk-4.0/settings.ini".text = gtkSettings;

      # Mesmo nome usado pelo Bitwarden para que a entrada pessoal tenha precedência.
      "xdg/autostart/bitwarden.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Bitwarden
        Exec=bitwarden --autostart
        TryExec=bitwarden
        OnlyShowIn=KDE;
      '';

      "xdg/kscreenlockerrc".text = kwinSettings.locker;

      "xdg/kglobalshortcutsrc".text = ''
        [noir-configurator.desktop]
        _launch[$i]=Meta+N,Meta+N,Noir
      '';
    };

    programs.dconf.profiles.user.databases = [
      { lockAll = true; settings."org/gnome/desktop/interface".color-scheme = "prefer-dark"; }
    ];
  };
}
