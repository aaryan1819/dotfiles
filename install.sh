#!/usr/bin/env bash
set -euo pipefail

# Replicate Noctalia, Umbriel, and Niri configs from this repo onto the current system.
# Existing configs are backed up to ~/.config-backup-<timestamp> before overwriting.
# Usage:
#   ./install.sh            # install configs and assets
#   ./install.sh --dry-run  # preview actions without making changes

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    -h|--help)
      sed -n '5,7p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

BACKUP_DIR="$HOME/.config-backup-$(date '+%Y%m%d-%H%M%S')"
backed_up=false

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      echo "[dry-run] Would back up $target -> $BACKUP_DIR/"
      return
    fi
    mkdir -p "$BACKUP_DIR"
    local rel="${target#$HOME/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a "$target" "$BACKUP_DIR/$rel"
    backed_up=true
  fi
}

install_dir() {
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  backup_if_exists "$dst"
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Would sync $src/ -> $dst/"
  else
    mkdir -p "$dst"
    rsync -a --delete "$src/" "$dst/"
    echo "Installed: $dst"
  fi
}

install_file() {
  local src="$1" dst="$2"
  [[ -f "$src" ]] || return 0
  backup_if_exists "$dst"
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Would copy $src -> $dst"
  else
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
    echo "Installed: $dst"
  fi
}

echo "Installing dotfiles from $REPO_DIR -> $HOME"

# Core configs
install_dir  "$REPO_DIR/config/niri"                  "$HOME/.config/niri"
install_dir  "$REPO_DIR/config/noctalia"              "$HOME/.config/noctalia"
install_dir  "$REPO_DIR/config/umbriel"               "$HOME/.config/umbriel"
install_file "$REPO_DIR/config/nirimod/settings.json" "$HOME/.config/nirimod/settings.json"
install_file "$REPO_DIR/config/umbrielmod/settings.json" "$HOME/.config/umbrielmod/settings.json"

# Noctalia state (settings, theme state, palettes, templates)
NOCTALIA_STATE="$HOME/.local/state/noctalia"
install_file "$REPO_DIR/local/state/noctalia/settings.toml"       "$NOCTALIA_STATE/settings.toml"
install_file "$REPO_DIR/local/state/noctalia/state.toml"          "$NOCTALIA_STATE/state.toml"
install_dir  "$REPO_DIR/local/state/noctalia/community-palettes"  "$NOCTALIA_STATE/community-palettes"
install_dir  "$REPO_DIR/local/state/noctalia/community-templates" "$NOCTALIA_STATE/community-templates"

# Rewrite hardcoded /home/<old-user>/ paths in settings.toml to $HOME/
if [[ "$DRY_RUN" == false && -f "$NOCTALIA_STATE/settings.toml" ]]; then
  sed -i -E "s|^(path|avatar_path) = \"/home/[^/]+/|\1 = \"$HOME/|g" "$NOCTALIA_STATE/settings.toml"
  echo "Updated path references in settings.toml for $HOME"
elif [[ "$DRY_RUN" == true ]]; then
  echo "[dry-run] Would rewrite path/avatar_path in $NOCTALIA_STATE/settings.toml to $HOME/"
fi

# Assets (wallpaper & avatar)
if [[ -d "$REPO_DIR/assets/wallpaper" ]]; then
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Would copy wallpaper assets -> $HOME/Pictures/WallHaven/"
  else
    mkdir -p "$HOME/Pictures/WallHaven"
    cp -a "$REPO_DIR/assets/wallpaper/." "$HOME/Pictures/WallHaven/"
    echo "Installed: $HOME/Pictures/WallHaven/"
  fi
fi

if [[ -d "$REPO_DIR/assets/avatar" ]]; then
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Would copy avatar assets -> $HOME/.face/"
  else
    mkdir -p "$HOME/.face"
    cp -a "$REPO_DIR/assets/avatar/." "$HOME/.face/"
    echo "Installed: $HOME/.face/"
  fi
fi

# Check key executables
echo ""
echo "Checking dependencies..."
for cmd in niri noctalia umbriel kitty alacritty playerctl wpctl; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  [ok] $cmd"
  else
    echo "  [missing] $cmd"
  fi
done

if [[ "$backed_up" == true ]]; then
  echo ""
  echo "Previous configs backed up to: $BACKUP_DIR"
fi

echo ""
echo "Done. Log out/in or reload niri/umbriel/noctalia to apply all changes."
echo "Note: Noctalia will automatically download enabled plugins on first start."
echo "Validate Umbriel config anytime with: umbriel config validate"
