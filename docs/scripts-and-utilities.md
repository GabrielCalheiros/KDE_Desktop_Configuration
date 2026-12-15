# Scripts & Personal Utilities

This document catalogs all scripts preserved in [scripts/](../scripts/), including personal utilities copied from `~/.local/bin/`, system maintenance scripts, and sanitized work/LAN templates.

---

## 1. Personal Utilities (`scripts/bin/` → `~/.local/bin/`)

Copy desired utilities to `~/.local/bin/` and ensure `~/.local/bin` is in your `$PATH`:

```bash
mkdir -p ~/.local/bin
cp -p scripts/bin/* ~/.local/bin/
```

| File | Description | Dependencies | Portability / Notes |
|---|---|---|---|
| `comandos` | Lists all custom commands in `~/.local/bin/` with sizes and timestamps | `eza` (or `exa` fallback) | Portable (`BIN_DIR="${1:-${BIN_DIR:-$HOME/.local/bin}}"`) |
| `daily_verse` + `bible.json` | Displays a random Bible verse in KJV, Vulgate, and Septuagint inside a random ASCII box | `jq`, `shuf`, `kjv` (`bible-kjv`), `vul`, `grb`, `boxes` | Portable (`SCRIPT_DIR` via `realpath`); checks dependencies before running |
| `tmux-project-x` | Launches a `tmux` `dashboard` session (`btop`, weather, `tty-clock`, `vis`) | `tmux`, `btop`, `wttr` (`wttr.in`), `tty-clock`, `vis` | Configurable via `TMUX_SESSION`, `WEATHER_LOCATION` (default `"Maringa,PR"`), `DASHBOARD_MONITOR`, `DASHBOARD_EDITOR` |
| `run-hoi4` | Launches Hearts of Iron IV via `umu-run` (`$HOME/Games/hoi4`) | `umu-launcher` (`umu-run`) | Configurable via `HOI4_PREFIX`; validates `umu-run` and `dowser.exe` |
| `sketchup-2018` | Launches SketchUp 2018 via `umu-run` with OpenGL/DPI overrides | `umu-launcher` (`umu-run`) | Configurable via `SKETCHUP_PREFIX`; validates `umu-run` and `SketchUp.exe` |
| `network_applet` | Starts `nm-applet` in the background if not already running | `network-manager-applet` | Checks `command -v nm-applet` and avoids duplicate instances |
| `mount_batocera` | Mounts Batocera SMB share (`//192.168.0.4/share`) at `/mnt/batocera` | `cifs-utils`, `sudo` | Configurable via `BATOCERA_HOST`, `BATOCERA_SHARE`, `BATOCERA_MOUNT`; creates mountpoint |
| `mount_flashdrive` | Mounts an NTFS flashdrive (default `/dev/sdd1` → `/mnt/test`) | `ntfs-3g`, `sudo` | Accepts device & mountpoint args or `FLASHDRIVE_DEV`/`FLASHDRIVE_MOUNT`; checks block device exists |

---

## 2. Repository-Level Scripts (`scripts/`)

| File | Description | Dependencies / Notes |
|---|---|---|
| `bootstrap.sh` | Idempotent entrypoint chaining package tiers (`--tier core\|xfce\|dev\|all`), `restore_xfce.sh`, dotfiles, and `scripts/bin/` | `bash`, `yay` (unless `--skip-packages`/`--dry-run`) |
| `apply_system_configs.sh` | Applies `blacklist-nouveau.conf` (`--apply` + `sudo`) and prints GRUB guidance (dry-run by default) | `sudo` (only with `--apply`) |
| `restore_xfce.sh` | Restores portable XFCE/Thunar configs, `assets/images/`, and `assets/themes/*.tar.gz` to `$HOME` (supports `--target-home`, `--monitor`, and `--dry-run`) | `tar`, `python3` |
| `validate_repo.sh` | Runs syntax (`bash -n`), XML, JSON, tarball, `restore_xfce.sh`/`bootstrap.sh` dry-run, and markdown link checks | `bash`, `python3`, `jq`, `tar` |
| `clear_system.sh` | Cleans orphaned packages, `paccache` (`-ruk0` + `-rk2`), `yay`/`paru`, `pip`, Cargo/npm, coredumps, `journalctl`, and trash (supports `--keep-versions N` and `--dry-run`) | `pacman-contrib` (`paccache`), `yay`/`paru`, `pip`, `gio` (each guarded) |
| `saved_open_for_work.sh` | Opens Brazilian job-search boards in Brave (`--incognito`) on Linux | Requires `brave` |
| `saved_open_for_work.bat` | Windows equivalent of `saved_open_for_work.sh` | Windows + Brave |

---

## 3. Work & LAN Templates (`scripts/work-templates/`)

These scripts were moved from the old `Comandos da Pasta Bin/` directory and sanitized for safe version control:

| File | Description | Sanitization / Usage |
|---|---|---|
| `mount_c`, `mount_d`, `mount_e` | Mount Windows `C$`, `D$`, `E$` administrative SMB shares | Hardcoded internal IP and username replaced with `${SMB_HOST:-<WINDOWS_HOST_IP>}` and `${SMB_USER:-<SMB_USERNAME>}`. Prompts interactively for password. |
| `documentation` | Serves local MkDocs documentation on `localhost:8001` | Uses `${PROJECTS_DIR:-$HOME/Área de trabalho/Projetos}/Documentacao/` and `mkdocs`. |
| `run-bi` | Activates Python `venv` and runs `python run.py` | Uses `${PROJECTS_DIR:-$HOME/Área de trabalho/Projetos}/Business-Intelligence/`. |
