{ lib, file, wallpaperDirectory, desktopOnly ? false }:

let
  choices = if builtins.pathExists file then builtins.fromJSON (builtins.readFile file) else { };
  selected = if desktopOnly then lib.intersectAttrs { desktop = null; } choices else choices;
  # O JSON contém dados. Os marcadores internos do sistema de módulos são
  # reservados, inclusive dentro de valores que deveriam ser escalares.
  plain = value:
    if builtins.isAttrs value then
      !(value ? _module || value ? _type) && lib.all plain (builtins.attrValues value)
    else if builtins.isList value then lib.all plain value
    else true;
  wallpaperFiles = builtins.readDir wallpaperDirectory;
  inherit (lib) mkOption mkEnableOption types;
  evaluated = lib.evalModules {
    modules = [
      {
        options = {
          desktop = mkOption {
            type = types.nullOr (types.enum [ "kde" "gnome" "cosmic" ]);
            default = null;
          };
        } // lib.optionalAttrs (!desktopOnly) {
          wallpaper = mkOption {
            type = types.addCheck types.str (name: (wallpaperFiles.${name} or null) == "regular");
            default = "nixos-001.png";
          };
          optionals = mkOption {
            type = types.submodule {
              options = {
                cron = mkEnableOption "o agendamento diário de tarefas privadas";
                virtualization = mkEnableOption "as ferramentas de virtualização e contêineres";
                codex = mkEnableOption "o Codex CLI gerenciado pelo Noir";
              };
            };
            default = { };
          };
          zsh = mkOption {
            type = types.submodule {
              options.theme = mkOption {
                type = types.nullOr (types.strMatching "([a-zA-Z0-9_][a-zA-Z0-9_.-]*/)*[a-zA-Z0-9_][a-zA-Z0-9_.-]*");
                default = "bira";
              };
            };
            default = { };
          };
        };
      }
      { config = selected; }
    ];
  };
in
assert lib.assertMsg (builtins.isAttrs choices) "settings.json deve conter um objeto JSON.";
assert lib.assertMsg (plain selected) "settings.json contém propriedades reservadas pelo Nix.";
assert lib.assertMsg (!(lib.elem (selected.desktop or null) [ "cinnamon" "lxqt" ]))
  "O perfil gráfico ${selected.desktop} em ${toString file} foi removido do Noir. Uma implantação com essa escolha é incompatível com esta revisão e não pode ser migrada automaticamente.";
builtins.deepSeq evaluated.config { inherit choices; values = evaluated.config; }
