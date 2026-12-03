file:
{ lib, ... }:

let
  inherit (import ./preferences.nix { inherit lib file; }) choices values;
  inherit (lib) mkOption types;
  readOnly = type: mkOption { inherit type; readOnly = true; internal = true; };
in
{
  options.personalConfig = {
    desktop = readOnly (types.nullOr (types.enum [ "kde" "gnome" "cosmic" ]));
    zsh.theme = readOnly (types.nullOr types.nonEmptyStr);
  };

  config.personalConfig = {
    desktop =
      assert lib.assertMsg (choices ? desktop)
        "A escolha gráfica ainda não foi registrada. Defina desktop em settings.json como kde, gnome, cosmic ou null para Sem interface gráfica (TTY).";
      values.desktop;
    inherit (values) zsh;
  };
}
