#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=0
KEEP_VERSIONS="${KEEP_VERSIONS:-2}"
JOURNAL_VACUUM="${JOURNAL_VACUUM:-1s}"

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Cleans orphaned packages, pacman/AUR caches (yay/paru), pip/cargo/npm caches,
coredumps, journal logs, and desktop trash.

Options:
  --keep-versions N   Number of pacman package versions to keep (default: 2)
  --dry-run           Print cleanup commands without executing them
  -h, --help          Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --keep-versions)
            [ $# -ge 2 ] || { echo "Error: --keep-versions requires a number." >&2; exit 1; }
            KEEP_VERSIONS="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Error: unknown option '$1'." >&2
            usage >&2
            exit 1
            ;;
    esac
done

run() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run]'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

# 1. Remove orphaned packages (only if any exist)
orphans="$(pacman -Qtdq 2>/dev/null || true)"
if [ -n "$orphans" ]; then
    echo "Removing orphaned packages..."
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] sudo pacman -Rns --noconfirm <orphans>"
    else
        # shellcheck disable=SC2086
        sudo pacman -Rns --noconfirm $orphans
    fi
else
    echo "No orphaned packages found."
fi

# 2. Clean pacman cache (uninstalled + older installed versions)
if command -v paccache >/dev/null 2>&1; then
    echo "Cleaning pacman cache (keeping $KEEP_VERSIONS versions)..."
    run sudo paccache -ruk0
    run sudo paccache -rk"$KEEP_VERSIONS"
fi

# 3. Clean AUR caches (yay / paru)
if command -v yay >/dev/null 2>&1; then
    echo "Cleaning yay cache..."
    run yay -Sc --noconfirm
fi

if command -v paru >/dev/null 2>&1; then
    echo "Cleaning paru cache..."
    run paru -Sccd --noconfirm
fi

# 4. Clean pip cache
if command -v pip >/dev/null 2>&1; then
    echo "Cleaning pip cache..."
    run pip cache purge
fi

# 5. Clean Rust cargo cache
if [ -d "$HOME/.cargo/registry" ]; then
    echo "Cleaning Rust cargo cache..."
    run rm -rf "$HOME/.cargo/registry/cache" "$HOME/.cargo/registry/src"
fi

# 6. Clean npm cache
if command -v npm >/dev/null 2>&1; then
    echo "Cleaning npm cache..."
    run npm cache clean --force
fi

# 7. Clear coredumps
if [ -d /var/lib/systemd/coredump ] && [ -n "$(ls -A /var/lib/systemd/coredump 2>/dev/null || true)" ]; then
    echo "Cleaning coredumps..."
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] sudo rm -f /var/lib/systemd/coredump/*"
    else
        sudo rm -f /var/lib/systemd/coredump/*
    fi
fi

# 8. Clear journalctl
if command -v journalctl >/dev/null 2>&1; then
    echo "Cleaning journalctl entries (vacuum=$JOURNAL_VACUUM)..."
    run sudo journalctl --rotate
    run sudo journalctl --vacuum-time="$JOURNAL_VACUUM"
fi

# 9. Empty trash
if command -v gio >/dev/null 2>&1; then
    echo "Cleaning trash..."
    run gio trash --empty
fi

echo "System cleanup complete (dry_run=$DRY_RUN)."
