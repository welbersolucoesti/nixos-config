#!/usr/bin/env bash
set -euo pipefail

script=$(cat -- "$1")
wallpaper=$2
shell=( "$NOIR_QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell )

# O nome D-Bus pode estar disponível antes da criação das áreas de trabalho.
for ((attempt = 0; attempt < 30; attempt++)); do
  if response=$("${shell[@]}".evaluateScript "$script") &&
     [[ $response =~ ^noir-screens(\ [0-9]+)+$ ]]; then
    read -r -a screens <<< "${response#noir-screens }"
    ready=true
    for screen in "${screens[@]}"; do
      if ! state=$(busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell \
         wallpaper u "$screen" 2>/dev/null) ||
         [[ $state != *" \"Image\" s \"$wallpaper\" "* ||
            $state != *' "wallpaperPlugin" s "org.kde.image"'* ]]; then
        ready=false
        break
      fi
    done
    if "$ready"; then
      exit 0
    fi
  fi
  sleep 1
done

printf 'O Plasma não confirmou o wallpaper declarado nas telas da sessão.\n' >&2
exit 1
