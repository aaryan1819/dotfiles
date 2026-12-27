# Desktop Dotfiles (Noctalia, Umbriel & Niri)

Portable backup of my **Noctalia**, **Umbriel**, and **Niri** configurations, ready to sync to GitHub and replicate on any Linux system.

## What's Included

| Path in repo | System destination | Notes |
| --- | --- | --- |
| `config/niri/` | `~/.config/niri/` | `config.kdl`, `noctalia.kdl`, and `cfg/` |
| `config/noctalia/` | `~/.config/noctalia/` | `config.toml` |
| `config/umbriel/` | `~/.config/umbriel/` | `config.toml`, `noctalia.toml`, `shaders/` |
| `config/nirimod/settings.json` | `~/.config/nirimod/settings.json` | Excludes old backup snapshots |
| `config/umbrielmod/settings.json` | `~/.config/umbrielmod/settings.json` | App settings |
| `local/state/noctalia/settings.toml` | `~/.local/state/noctalia/settings.toml` | Shell, bar, widgets, theme, plugins |
| `local/state/noctalia/state.toml` | `~/.local/state/noctalia/state.toml` | Applied template state |
| `local/state/noctalia/community-palettes/` | `~/.local/state/noctalia/community-palettes/` | Downloaded palettes |
| `local/state/noctalia/community-templates/` | `~/.local/state/noctalia/community-templates/` | Applied community templates |
| `assets/wallpaper/` | `~/Pictures/WallHaven/` | Active wallpaper |
| `assets/avatar/` | `~/.face/` | Profile avatar |

### Intentionally Excluded
Private data, caches, and large re-downloadable directories are excluded via `.gitignore` and `sync.sh`:
- `~/.local/state/noctalia/clipboard/` (clipboard history)
- `~/.local/state/noctalia/notification_history*` (notification history)
- `~/.local/state/noctalia/plugin-cache/`, `plugins/` (re-fetched by Noctalia from `settings.toml`)
- `~/.local/state/noctalia/wallhaven/` (cached previews)
- `~/.local/state/noctalia/recently_used.json`, `usage_counts.json`
- `~/.config/nirimod/backups/` and `baseline/`

## First-Time GitHub Setup

```bash
cd ~/Documents/dotfiles
git config user.name "Your Name"
git config user.email "you@example.com"
git commit -m "initial: backup noctalia, umbriel, and niri configs"
git remote add origin https://github.com/<your-username>/<your-repo>.git
git push -u origin main
```

## Syncing Updates

Whenever you tweak your setup, pull the latest live configs into this repo:

```bash
cd ~/Documents/dotfiles
./sync.sh           # update files and show git status
./sync.sh --commit  # update files and commit with timestamp
./sync.sh --push    # update, commit, and push to origin
```

## Replicating on Another System

```bash
git clone https://github.com/<your-username>/<your-repo>.git ~/Documents/dotfiles
cd ~/Documents/dotfiles
./install.sh --dry-run  # preview changes first
./install.sh            # install (backs up existing configs automatically)
```

`install.sh`:
- Backs up any existing configs to `~/.config-backup-<timestamp>/`.
- Copies all configs, palettes, templates, wallpaper, and avatar into place.
- Rewrites hardcoded `/home/<old-user>/` paths in `settings.toml` (`path` and `avatar_path`) to match the new user's `$HOME`.
- Checks for required commands (`niri`, `noctalia`, `umbriel`, `kitty`, `alacritty`, `playerctl`, `wpctl`).
