{ file, attr ? "values", field ? "", value ? "" }:

let
  inherit (import <nixpkgs> { }) lib;
  inherit (import ./preferences.nix {
    inherit lib file;
    desktopOnly = field == "" && attr == "desktopChoice";
  }) choices values hasLegacy;
in
if field == "" then {
  inherit choices values hasLegacy;
  desktopChoice = if !(choices ? desktop) then "absent"
    else if values.desktop == null then "null" else values.desktop;
}.${attr} else if field == "theme" then
  choices // { zsh = { theme = if value == "" then null else value; }; }
else if field == "desktop" then
  choices // { desktop = if value == "null" then null else value; }
else throw "Preferência desconhecida: ${field}."
