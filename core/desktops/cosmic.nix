{ config, lib, pkgs, ... }:

let
  background = "com.system76.CosmicBackground/v1";
  theme = "com.system76.CosmicTheme.Mode/v1";
  keyboardConfig = "(numlock_state: BootOn,)";
  greeterUser = config.users.users.cosmic-greeter;
  greeterConfig = "${greeterUser.home}/.config";
  greeterComp = "${greeterConfig}/cosmic/com.system76.CosmicComp";
  terminal = "${lib.getExe pkgs.cosmic-term} -e /run/current-system/sw/bin/noir-session";
  managed = {
    "${background}/all" = ''
      (
          output: "all",
          source: Path(${builtins.toJSON (toString config.personalConfig.wallpaper)}),
          filter_by_theme: false,
          rotation_frequency: 900,
      )
    '';
    "${background}/same-on-all" = "true";
    "${theme}/auto_switch" = "false";
    "${theme}/is_dark" = "true";
    "com.system76.CosmicComp/v1/keyboard_config" = keyboardConfig;
    "com.system76.CosmicIdle/v1/suspend_on_ac_time" = "None";
    "com.system76.CosmicPanel.Dock/v1/autohide" = "OnOverlap";
  };
  shortcutDefaults = "share/cosmic/com.system76.CosmicSettings.Shortcuts/v1/defaults";
  # O compositor combina os padrões com a lista pessoal de atalhos.
  defaults = pkgs.runCommand "noir-cosmic-shortcuts" { } ''
    upstream=${pkgs.cosmic-comp}/${shortcutDefaults}
    test "$(tail -n 1 "$upstream")" = '}'
    mkdir -p "$out/$(dirname ${shortcutDefaults})"
    {
      sed '$d' "$upstream"
      cat <<'RON'
        (modifiers: [Super], key: "n", description: Some("Noir")): Spawn(${builtins.toJSON terminal}),
        (modifiers: [], key: "XF86Calculator", description: Some("COSMIC Ext Calculator")): Spawn(${builtins.toJSON (lib.getExe pkgs.cosmic-ext-calculator)}),
    }
    RON
    } > "$out/${shortcutDefaults}"
  '';
  favorites = pkgs.writeTextDir "share/cosmic/com.system76.CosmicAppList/v1/favorites" (builtins.toJSON [
    "google-chrome"
    "com.system76.CosmicFiles"
    "com.system76.CosmicEdit"
    "com.system76.CosmicTerm"
    "com.system76.CosmicSettings"
    "intellij-idea"
    "code"
    "dbeaver"
    "postman"
    "noir-configurator"
  ]);

  # O cosmic-config lê primeiro a configuração pessoal. Reaplique apenas as
  # chaves administradas, antes que a sessão nativa inicie seus componentes.
  sessionOverlay = final: prev:
    let
      upstream = prev.cosmic-session;
      sources = lib.mapAttrs
        (key: value: final.writeText "noir-cosmic-${baseNameOf key}.ron" value)
        managed;
      start = final.writeShellApplication {
        name = "start-cosmic";
        runtimeInputs = [ final.coreutils final.diffutils ];
        text = ''
          config_home="''${XDG_CONFIG_HOME:-}"
          [[ "$config_home" == /* ]] || config_home="$HOME/.config"
          apply_key() (
            target="$config_home/cosmic/$1"
            source=$2
            if [[ ! -L "$target" ]] && cmp -s -- "$source" "$target"; then
              exit 0
            fi
            directory="''${target%/*}"
            mkdir -p -- "$directory" || exit
            temporary=$(mktemp -- "$directory/.noir.XXXXXXXX") || exit
            trap 'rm -f -- "$temporary"' EXIT
            cat -- "$source" > "$temporary" && mv -fT -- "$temporary" "$target"
          )
          ${lib.concatStringsSep "\n" (lib.mapAttrsToList
            (key: source: ''
              apply_key ${lib.escapeShellArg key} ${source} ||
                printf 'Noir: falha ao aplicar %s.\n' ${lib.escapeShellArg key} >&2
            '') sources)}
          exec ${lib.getExe' upstream "start-cosmic"} "$@"
        '';
      };
    in {
      cosmic-session = final.symlinkJoin {
        name = "noir-${upstream.name}";
        paths = [ upstream ];
        inherit (upstream) meta;
        passthru = {
          inherit (upstream) providedSessions version;
        };
        postBuild = ''
          rm "$out/bin/start-cosmic" "$out/share/wayland-sessions/cosmic.desktop"
          ln -s ${lib.getExe start} "$out/bin/start-cosmic"
          substitute ${upstream}/share/wayland-sessions/cosmic.desktop \
            "$out/share/wayland-sessions/cosmic.desktop" \
            --replace-fail "${lib.getExe' upstream "start-cosmic"}" "$out/bin/start-cosmic"
        '';
      };
    };
in
{
  config = lib.mkIf (config.personalConfig.desktop == "cosmic") {
    nixpkgs.overlays = [ sessionOverlay ];
    services.desktopManager.cosmic.enable = true;
    services.displayManager.cosmic-greeter.enable = true;
    services.displayManager.defaultSession = "cosmic";
    environment.cosmic.excludePackages = [ pkgs.cosmic-store ];

    # O compositor do greeter lê a configuração da própria conta de serviço.
    systemd.tmpfiles.settings.noir-cosmic-greeter =
      lib.genAttrs [ greeterConfig "${greeterConfig}/cosmic" greeterComp "${greeterComp}/v1" ] (_: {
        d = {
          inherit (greeterUser) group;
          user = greeterUser.name;
          mode = "0750";
        };
      })
      // {
        "${greeterComp}/v1/keyboard_config"."L+".argument =
          toString (pkgs.writeText "noir-cosmic-greeter-keyboard.ron" keyboardConfig);
      };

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
      (lib.hiPrio defaults)
      (lib.hiPrio favorites)
      (pkgs.writeTextDir "share/applications/noir-configurator.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=Noir
        Icon=utilities-terminal
        OnlyShowIn=COSMIC;
        Exec=${terminal}
      '')
    ];

    environment.etc = {
      "xdg/cosmic-mimeapps.list".text = ''
        [Default Applications]
        x-scheme-handler/http=google-chrome.desktop;
        x-scheme-handler/https=google-chrome.desktop;
        text/html=google-chrome.desktop;
        inode/directory=com.system76.CosmicFiles.desktop;
      '';
      "xdg/autostart/bitwarden.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Bitwarden
        Exec=bitwarden --autostart
        TryExec=bitwarden
        OnlyShowIn=COSMIC;
      '';
    };
  };
}
