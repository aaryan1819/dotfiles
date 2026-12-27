#!/usr/bin/env bash
set -euo pipefail

# Sync live Noctalia, Umbriel, and Niri configs from $HOME into this repo.
# Usage:
#   ./sync.sh              # sync files and show git status
#   ./sync.sh --commit     # sync, stage, commit with timestamp, and prompt/push
#   ./sync.sh --push       # sync, commit, and push to origin

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DO_COMMIT=false
DO_PUSH=false

for arg in "$@"; do
  case "$arg" in
    --commit) DO_COMMIT=true ;;
    --push)   DO_COMMIT=true; DO_PUSH=true ;;
    -h|--help)
      sed -n '4,8p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

copy_dir() {
  local src="$1" dst="$2"
  if [[ -d "$src" ]]; then
    mkdir -p "$dst"
    rsync -a --delete "$src/" "$dst/"
  else
    echo "Skipping missing dir: $src"
  fi
}

copy_file() {
  local src="$1" dst="$2"
  if [[ -f "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  else
    echo "Skipping missing file: $src"
  fi
}

echo "Syncing configs from $HOME -> $REPO_DIR ..."

# Config directories
copy_dir "$HOME/.config/niri"     "$REPO_DIR/config/niri"
copy_dir "$HOME/.config/noctalia" "$REPO_DIR/config/noctalia"
copy_dir "$HOME/.config/umbriel"  "$REPO_DIR/config/umbriel"

# Companion app settings (excluding bulky backups/baselines)
copy_file "$HOME/.config/nirimod/settings.json"    "$REPO_DIR/config/nirimod/settings.json"
copy_file "$HOME/.config/umbrielmod/settings.json" "$REPO_DIR/config/umbrielmod/settings.json"

# Noctalia state (settings, theme state, palettes, templates only — NO clipboard/notifications/caches)
NOCTALIA_STATE="$HOME/.local/state/noctalia"
copy_file "$NOCTALIA_STATE/settings.toml" "$REPO_DIR/local/state/noctalia/settings.toml"
copy_file "$NOCTALIA_STATE/state.toml"    "$REPO_DIR/local/state/noctalia/state.toml"
copy_dir  "$NOCTALIA_STATE/community-palettes"  "$REPO_DIR/local/state/noctalia/community-palettes"
copy_dir  "$NOCTALIA_STATE/community-templates" "$REPO_DIR/local/state/noctalia/community-templates"

# Sync active wallpaper and avatar referenced in settings.toml
if [[ -f "$NOCTALIA_STATE/settings.toml" ]]; then
  wall_path="$(sed -n 's/^path = "\(.*\)"/\1/p' "$NOCTALIA_STATE/settings.toml" | head -n1 || true)"
  if [[ -n "$wall_path" && -f "$wall_path" ]]; then
    mkdir -p "$REPO_DIR/assets/wallpaper"
    cp -a "$wall_path" "$REPO_DIR/assets/wallpaper/"
  fi

  avatar_path="$(sed -n 's/^avatar_path = "\(.*\)"/\1/p' "$NOCTALIA_STATE/settings.toml" | head -n1 || true)"
  if [[ -n "$avatar_path" && -f "$avatar_path" ]]; then
    mkdir -p "$REPO_DIR/assets/avatar"
    cp -a "$avatar_path" "$REPO_DIR/assets/avatar/"
  fi
fi

# Show repo changes
echo ""
git -C "$REPO_DIR" status --short

if [[ "$DO_COMMIT" == true ]]; then
  git -C "$REPO_DIR" add -A
  if git -C "$REPO_DIR" diff --cached --quiet; then
    echo "No changes to commit."
  else
    msg="sync: update configs ($(date '+%Y-%m-%d %H:%M'))"
    git -C "$REPO_DIR" commit -m "$msg"
    echo "Committed: $msg"
  fi
fi

if [[ "$DO_PUSH" == true ]]; then
  if git -C "$REPO_DIR" remote get-url origin >/dev/null 2>&1; then
    git -C "$REPO_DIR" push -u origin "$(git -C "$REPO_DIR" branch --show-current)"
  else
    echo "No 'origin' remote configured. Add one with:"
    echo "  git -C \"$REPO_DIR\" remote add origin <your-github-repo-url>"
    echo "  git -C \"$REPO_DIR\" push -u origin main"
  fi
fi

echo "Done."
