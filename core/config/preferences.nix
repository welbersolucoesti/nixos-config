{ lib, file, desktopOnly ? false }:

let
  raw = if builtins.pathExists file then builtins.fromJSON (builtins.readFile file) else { };
  legacyKeys = [ "wallpaper" "optionals" ];
  legacyOptions = [ "cron" "virtualization" "codex" ];
  legacyValid =
    (!(raw ? wallpaper) || builtins.isString raw.wallpaper)
    && (!(raw ? optionals) || (
      builtins.isAttrs raw.optionals
      && lib.all (key: lib.elem key legacyOptions) (builtins.attrNames raw.optionals)
      && lib.all builtins.isBool (builtins.attrValues raw.optionals)
    ));
  # A leitura da autoridade gráfica ignora todas as outras preferências.
  selected = if desktopOnly then lib.intersectAttrs { desktop = null; } raw else raw;
  choices = builtins.removeAttrs selected legacyKeys;
  # O JSON contém dados. Os marcadores internos do sistema de módulos são
  # reservados, inclusive dentro de valores que deveriam ser escalares.
  plain = value:
    if builtins.isAttrs value then
      !(value ? _module || value ? _type) && lib.all plain (builtins.attrValues value)
    else if builtins.isList value then lib.all plain value
    else true;
  inherit (lib) mkOption types;
  evaluated = lib.evalModules {
    modules = [
      {
        options = {
          desktop = mkOption {
            type = types.nullOr (types.enum [ "kde" "gnome" "cosmic" ]);
            default = null;
          };
        } // lib.optionalAttrs (!desktopOnly) {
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
      { config = choices; }
    ];
  };
in
assert lib.assertMsg (builtins.isAttrs raw) "settings.json deve conter um objeto JSON.";
assert lib.assertMsg (plain selected) "settings.json contém propriedades reservadas pelo Nix.";
assert lib.assertMsg (!(lib.elem (selected.desktop or null) [ "cinnamon" "lxqt" ]))
  "O perfil gráfico ${selected.desktop} em ${toString file} foi removido do Noir. Uma implantação com essa escolha é incompatível com esta revisão e não pode ser migrada automaticamente.";
assert lib.assertMsg (desktopOnly || legacyValid) "settings.json contém preferências legadas inválidas.";
builtins.deepSeq evaluated.config {
  inherit choices;
  values = evaluated.config;
  hasLegacy = lib.any (key: builtins.hasAttr key selected) legacyKeys;
}
