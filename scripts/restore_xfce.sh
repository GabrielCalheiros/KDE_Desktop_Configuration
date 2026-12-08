#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET_HOME="${TARGET_HOME:-$HOME}"
DRY_RUN=0
EXTRA_MONITORS=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [--target-home DIR] [--monitor NAME]... [--dry-run]

Restores portable XFCE/Thunar configs, wallpapers, start menu icon,
and archived themes/icons/cursors into TARGET_HOME (default: \$HOME).

Options:
  --target-home DIR   Destination home directory (default: \$HOME)
  --monitor NAME      Add wallpaper mapping for another monitor connector (e.g. eDP-1, DP-1)
  --dry-run           Print actions without modifying files
  -h, --help          Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --target-home)
            [ $# -ge 2 ] || { echo "Error: --target-home requires an argument." >&2; exit 1; }
            TARGET_HOME="$2"
            shift 2
            ;;
        --monitor)
            [ $# -ge 2 ] || { echo "Error: --monitor requires a connector name." >&2; exit 1; }
            EXTRA_MONITORS+=("$2")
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

for req in "$REPO_ROOT/config/xfce4" "$REPO_ROOT/config/Thunar" "$REPO_ROOT/assets/images" "$REPO_ROOT/assets/themes"; do
    if [ ! -d "$req" ]; then
        echo "Error: required repository directory missing: '$req'." >&2
        exit 1
    fi
done

DEST_XFCE="$TARGET_HOME/.config/xfce4"
DEST_THUNAR="$TARGET_HOME/.config/Thunar"
DEST_IMAGES="$TARGET_HOME/Imagens"
DEST_ICONS="$TARGET_HOME/.local/share/icons"
DEST_USER_ICONS="$TARGET_HOME/.icons"
DEST_THEMES="$TARGET_HOME/.themes"

run mkdir -p "$DEST_XFCE" "$DEST_THUNAR" "$DEST_IMAGES" "$DEST_ICONS" "$DEST_USER_ICONS" "$DEST_THEMES"

# Copy portable XFCE and Thunar configs (excludes displays.xml and old panel CSS)
run cp -a "$REPO_ROOT/config/xfce4/." "$DEST_XFCE/"
run cp -a "$REPO_ROOT/config/Thunar/." "$DEST_THUNAR/"

# Copy referenced wallpapers and start menu icon
run cp -a "$REPO_ROOT/assets/images/." "$DEST_IMAGES/"

# Rewrite only the hardcoded /home/gabrielcalheiros/Imagens/ prefix in the copied XMLs
for xml_rel in \
    "xfconf/xfce-perchannel-xml/xfce4-desktop.xml" \
    "xfconf/xfce-perchannel-xml/xfce4-panel.xml"; do
    xml_file="$DEST_XFCE/$xml_rel"
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] update /home/gabrielcalheiros/Imagens/ -> $DEST_IMAGES/ in $xml_file"
    elif [ -f "$xml_file" ]; then
        python3 - "$xml_file" "$DEST_IMAGES" "${EXTRA_MONITORS[@]}" <<'PY'
import sys, xml.etree.ElementTree as ET
path, dest_images, extra_monitors = sys.argv[1], sys.argv[2].rstrip("/"), sys.argv[3:]
with open(path, "r", encoding="utf-8") as f:
    data = f.read()
data = data.replace("/home/gabrielcalheiros/Imagens/", dest_images + "/")
if path.endswith("xfce4-desktop.xml") and extra_monitors:
    root = ET.fromstring(data)
    screen0 = root.find("./property[@name='backdrop']/property[@name='screen0']")
    if screen0 is not None:
        for mon in extra_monitors:
            prop_name = f"monitor{mon}"
            if screen0.find(f"./property[@name='{prop_name}']") is None:
                m_el = ET.SubElement(screen0, "property", {"name": prop_name, "type": "empty"})
                ws_el = ET.SubElement(m_el, "property", {"name": "workspace0", "type": "empty"})
                ET.SubElement(ws_el, "property", {"name": "last-image", "type": "string", "value": f"{dest_images}/2434338.jpg"})
                ET.SubElement(ws_el, "property", {"name": "image-style", "type": "int", "value": "5"})
        ET.indent(root, space="  ")
        data = '<?xml version="1.1" encoding="UTF-8"?>\n\n' + ET.tostring(root, encoding="unicode") + "\n"
with open(path, "w", encoding="utf-8") as f:
    f.write(data)
PY
    fi
done

# Extract preserved themes, icons, and cursors
run tar -xzf "$REPO_ROOT/assets/themes/We10X-black-icon-theme.tar.gz" -C "$DEST_ICONS"
run tar -xzf "$REPO_ROOT/assets/themes/Win10OS-cursors.tar.gz" -C "$DEST_USER_ICONS"
run tar -xzf "$REPO_ROOT/assets/themes/Windows-10-Dark.tar.gz" -C "$DEST_THEMES"

echo "XFCE restoration complete for '$TARGET_HOME' (dry_run=$DRY_RUN)."
echo "If running inside an active XFCE session, reload the panel with: xfce4-panel -r"
