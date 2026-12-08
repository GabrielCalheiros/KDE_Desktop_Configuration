#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

APPLY=0
usage() {
    cat <<EOF
Usage: $(basename "$0") [--apply]

Inspects or applies safe system-level reference configs (currently:
/etc/modprobe.d/blacklist-nouveau.conf) and prints GRUB guidance.
Defaults to dry-run mode unless --apply is passed.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --apply) APPLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: unknown option '$1'." >&2; usage >&2; exit 1 ;;
    esac
done

SRC_NOUVEAU="$REPO_ROOT/config/system/blacklist-nouveau.conf"
DEST_NOUVEAU="/etc/modprobe.d/blacklist-nouveau.conf"

if [ ! -f "$SRC_NOUVEAU" ]; then
    echo "Error: missing '$SRC_NOUVEAU'." >&2
    exit 1
fi

if [ "$APPLY" -eq 1 ]; then
    echo "Applying $DEST_NOUVEAU (requires sudo)..."
    sudo install -m 0644 "$SRC_NOUVEAU" "$DEST_NOUVEAU"
else
    echo "[dry-run] Would run: sudo install -m 0644 $SRC_NOUVEAU $DEST_NOUVEAU"
fi

echo ""
echo "Manual GRUB checks (hardware/UUID specific — never overwritten automatically):"
echo "  1. Inspect menu entries: grep -E 'submenu |menuentry ' /boot/grub/grub.cfg"
echo "  2. Reference /etc/default/grub: $REPO_ROOT/config/system/grub.reference"
echo "     Ensure 'nvidia_drm.modeset=1' (for NVIDIA) and nested GRUB_DEFAULT are set,"
echo "     then run: sudo grub-mkconfig -o /boot/grub/grub.cfg"
