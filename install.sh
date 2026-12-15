#!/usr/bin/env bash
set -euo pipefail

repo_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
config_directory="${XDG_CONFIG_HOME:-$HOME/.config}"
backup_directory="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/$(date +%Y%m%d-%H%M%S)"

config_tools=()
for tool_path in "$repo_directory"/*/; do
  tool_name="$(basename "$tool_path")"
  case "$tool_name" in
    claude | custom-tools | vms) ;;
    *) config_tools+=("$tool_name") ;;
  esac
done

link_tool() {
  local tool_name="$1"
  local source_path="$repo_directory/$tool_name"
  local target_path="$config_directory/$tool_name"

  if [ -L "$target_path" ] && [ "$(readlink -f "$target_path")" = "$source_path" ]; then
    echo "$tool_name is already linked"
    return
  fi

  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    mkdir -p "$backup_directory"
    mv "$target_path" "$backup_directory/"
    echo "Moved the previous $tool_name config to $backup_directory"
  fi

  mkdir -p "$config_directory"
  ln -s "$source_path" "$target_path"
  echo "Linked $target_path to $source_path"
}

echo "Choose the tools to link into $config_directory, one number at a time."
echo "Press Enter to show the list again."
PS3="Tool to link: "
select chosen_option in "${config_tools[@]}" all quit; do
  case "$chosen_option" in
    quit) break ;;
    all) for tool_name in "${config_tools[@]}"; do link_tool "$tool_name"; done ;;
    "") echo "There is no option $REPLY" ;;
    *) link_tool "$chosen_option" ;;
  esac
done
