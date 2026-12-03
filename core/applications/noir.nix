{ pkgs, ... }:

let
  noir = pkgs.writeShellScriptBin "noir" ''
    if (( EUID == 0 )); then
      printf 'Execute o Noir na sua conta normal, sem sudo.\n' >&2
      exit 1
    fi
    if [[ -z "''${HOME:-}" ]]; then
      printf 'HOME indisponível. Abra o Noir na sua sessão de usuário.\n' >&2
      exit 1
    fi
    configurator=$HOME/nixos-config/noir
    if [[ ! -f $configurator ]]; then
      printf 'Repositório Noir indisponível. Esperado em %s.\n' "$configurator" >&2
      exit 1
    fi
    if [[ ! -x $configurator ]]; then
      printf 'O configurador não é executável: %s\n' "$configurator" >&2
      exit 1
    fi
    exec "$configurator" "$@"
  '';
in
{
  environment.systemPackages = [ noir ];
}
