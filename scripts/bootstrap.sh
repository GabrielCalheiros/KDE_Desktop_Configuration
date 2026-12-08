#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TIER="core"
TARGET_HOME="${TARGET_HOME:-$HOME}"
DRY_RUN=0
WITH_PACKAGES=1
WITH_XFCE=1
WITH_DOTFILES=1
WITH_BIN=1

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Idempotent replication entrypoint combining package tiers, XFCE restoration,
user dotfiles, and ~/.local/bin utilities.

Options:
  --tier TIER         Package tier: core | xfce | dev | all (default: core)
  --target-home DIR   Destination home directory (default: \$HOME)
  --skip-packages     Skip running packages/desktop_setup.sh
  --skip-xfce         Skip running scripts/restore_xfce.sh
  --skip-dotfiles     Skip copying config/{shell,git,VSCodium,btop}
  --skip-bin          Skip copying scripts/bin/* to ~/.local/bin/
  --dry-run           Print actions without making changes
  -h, --help          Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --tier)
            [ $# -ge 2 ] || { echo "Error: --tier requires a value." >&2; exit 1; }
            TIER="$2"
            shift 2
            ;;
        --target-home)
            [ $# -ge 2 ] || { echo "Error: --target-home requires a value." >&2; exit 1; }
            TARGET_HOME="$2"
            shift 2
            ;;
        --skip-packages) WITH_PACKAGES=0; shift ;;
        --skip-xfce)     WITH_XFCE=0; shift ;;
        --skip-dotfiles) WITH_DOTFILES=0; shift ;;
        --skip-bin)      WITH_BIN=0; shift ;;
        --dry-run)       DRY_RUN=1; shift ;;
        -h|--help)       usage; exit 0 ;;
        *) echo "Error: unknown option '$1'." >&2; usage >&2; exit 1 ;;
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

if [ "$WITH_PACKAGES" -eq 1 ]; then
    PKG_ARGS=()
    [ "$DRY_RUN" -eq 1 ] && PKG_ARGS+=("--dry-run")
    case "$TIER" in
        core) PKG_ARGS+=("--category" "xfce_and_replication" "--category" "system_tools") ;;
        xfce) PKG_ARGS+=("--category" "xfce_and_replication") ;;
        dev)  PKG_ARGS+=("--category" "xfce_and_replication" "--category" "system_tools" "--category" "dev" "--category" "terminal_tools" "--category" "text_highlight_replacements") ;;
        all)  PKG_ARGS+=("--all") ;;
        *)    echo "Error: unknown tier '$TIER' (use core|xfce|dev|all)." >&2; exit 1 ;;
    esac
    "$REPO_ROOT/packages/desktop_setup.sh" "${PKG_ARGS[@]}"
fi

if [ "$WITH_XFCE" -eq 1 ]; then
    XFCE_ARGS=("--target-home" "$TARGET_HOME")
    [ "$DRY_RUN" -eq 1 ] && XFCE_ARGS+=("--dry-run")
    "$REPO_ROOT/scripts/restore_xfce.sh" "${XFCE_ARGS[@]}"
fi

if [ "$WITH_DOTFILES" -eq 1 ]; then
    run mkdir -p "$TARGET_HOME/.config/VSCodium/User" "$TARGET_HOME/.config/btop"
    run cp -a "$REPO_ROOT/config/shell/bashrc" "$TARGET_HOME/.bashrc"
    run cp -a "$REPO_ROOT/config/git/gitconfig" "$TARGET_HOME/.gitconfig"
    run cp -a "$REPO_ROOT/config/VSCodium/User/settings.json" "$TARGET_HOME/.config/VSCodium/User/settings.json"
    run cp -a "$REPO_ROOT/config/btop/btop.conf" "$TARGET_HOME/.config/btop/btop.conf"
fi

if [ "$WITH_BIN" -eq 1 ]; then
    run mkdir -p "$TARGET_HOME/.local/bin"
    run cp -p "$REPO_ROOT"/scripts/bin/* "$TARGET_HOME/.local/bin/"
fi

echo "Bootstrap complete (tier=$TIER, target_home=$TARGET_HOME, dry_run=$DRY_RUN)."
