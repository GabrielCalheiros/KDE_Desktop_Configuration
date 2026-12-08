#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

echo "1. Checking shell syntax (bash -n)..."
while IFS= read -r -d '' f; do
    bash -n "$f"
done < <(find packages scripts -maxdepth 3 -type f \( -name '*.sh' -o -path 'scripts/bin/*' -o -path 'scripts/work-templates/*' \) ! -name '*.json' ! -name '*.bat' -print0)

echo "2. Checking XML validity in config/..."
python3 - <<'PY'
import glob, xml.etree.ElementTree as ET
for path in sorted(glob.glob("config/**/*.xml", recursive=True)):
    ET.parse(path)
PY

echo "3. Checking JSON validity..."
jq empty scripts/bin/bible.json
jq empty config/VSCodium/User/settings.json

echo "4. Checking theme archives..."
for a in assets/themes/*.tar.gz; do
    tar -tzf "$a" >/dev/null
done

echo "5. Checking restore_xfce.sh and bootstrap.sh --dry-run..."
scripts/restore_xfce.sh --target-home /tmp/validate_xfce_dryrun --dry-run >/dev/null
scripts/bootstrap.sh --tier core --target-home /tmp/validate_bootstrap_dryrun --dry-run >/dev/null

echo "6. Checking markdown links..."
python3 - <<'PY'
import os, re, sys
broken = []
for root in ["README.md", "docs/system-replication.md", "docs/xfce-recovery.md", "docs/scripts-and-utilities.md", "docs/troubleshooting.md"]:
    txt = open(root, encoding="utf-8").read()
    base = os.path.dirname(root) or "."
    for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]*)?\)", txt):
        target = m.group(1)
        if target.startswith(("http://", "https://")):
            continue
        p = os.path.normpath(os.path.join(base, target))
        if not os.path.exists(p):
            broken.append((root, target, p))
if broken:
    print("Broken links:", broken, file=sys.stderr)
    sys.exit(1)
PY

echo "All repository integrity checks passed."
