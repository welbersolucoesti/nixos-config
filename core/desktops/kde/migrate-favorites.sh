#!/usr/bin/env bash
set -euo pipefail

idea_id=$1
legacy_id=idea.desktop
[[ $idea_id != "$legacy_id" ]] || exit 0

agent=org.kde.plasma.favorites.applications
activity_manager=( "$NOIR_QDBUS" org.kde.ActivityManager )
linking=( "${activity_manager[@]}" /ActivityManager/Resources/Linking org.kde.ActivityManager.ResourcesLinking )

activities=$("${activity_manager[@]}" /ActivityManager/Activities org.kde.ActivityManager.Activities.ListActivities)
for activity in :global $activities; do
  for old in "$legacy_id" "applications:$legacy_id"; do
    linked=$("${linking[@]}".IsResourceLinkedToActivity "$agent" "$old" "$activity")
    [[ $linked == true ]] || continue
    "${linking[@]}".LinkResourceToActivity "$agent" "applications:$idea_id" "$activity"
    linked=$("${linking[@]}".IsResourceLinkedToActivity "$agent" "applications:$idea_id" "$activity")
    if [[ $linked != true ]]; then
      printf 'O KDE não confirmou o novo favorito da IntelliJ na atividade %s.\n' "$activity" >&2
      exit 1
    fi
    "${linking[@]}".UnlinkResourceFromActivity "$agent" "$old" "$activity"
  done
done

file=${XDG_CONFIG_HOME:-$HOME/.config}/kactivitymanagerd-statsrc
[[ -f $file ]] || exit 0
groups=$(sed -nE 's/^\[(Favorites-org\.kde\.plasma\.(kickoff|kicker|kickerdash)\.favorites\.instance-[^][]+)\]$/\1/p' "$file")

# O valor lido pelo KConfig ainda contém os escapes da lista, como "\,".
entry_pattern='^(([^,\\]|\\.)*)(,|$)'
while IFS= read -r group; do
  [[ -n $group ]] || continue
  old_order=$(kreadconfig6 --file "$file" --group "$group" --key ordering)
  entries=()
  remaining=$old_order
  parsed=false
  while [[ $remaining =~ $entry_pattern ]]; do
    entries+=("${BASH_REMATCH[1]}")
    if [[ ${BASH_REMATCH[3]} != , ]]; then
      parsed=true
      break
    fi
    remaining=${remaining#"${BASH_REMATCH[0]}"}
  done
  "$parsed" || continue

  has_legacy=false
  has_replacement=false
  for entry in "${entries[@]}"; do
    if [[ $entry == "$legacy_id" || $entry == "applications:$legacy_id" ]]; then
      has_legacy=true
    elif [[ $entry == "$idea_id" || $entry == "applications:$idea_id" ]]; then
      has_replacement=true
    fi
  done
  "$has_legacy" || continue

  migrated=()
  for entry in "${entries[@]}"; do
    if [[ $entry != "$legacy_id" && $entry != "applications:$legacy_id" ]]; then
      migrated+=("$entry")
    elif ! "$has_replacement"; then
      migrated+=("applications:$idea_id")
      has_replacement=true
    fi
  done
  new_order=$(IFS=,; printf '%s' "${migrated[*]}")
  if [[ $new_order != "$old_order" ]]; then
    kwriteconfig6 --file "$file" --group "$group" --key ordering -- "$new_order"
  fi
done <<< "$groups"
