#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/tzk_adb"

pkg update -y
pkg install -y bash android-tools coreutils grep sed gawk

bash -n "$ROOT/TZK_HEADTRICK.sh"

mkdir -p "$DEST"/{config,logs,backups,docs,locales}

if [ -f "$DEST/TZK_HEADTRICK.sh" ]; then
  cp -p "$DEST/TZK_HEADTRICK.sh" \
    "$DEST/backups/TZK_HEADTRICK.sh.$(date +%Y%m%d-%H%M%S).bak"
fi

install -m 755 "$ROOT/TZK_HEADTRICK.sh" "$DEST/TZK_HEADTRICK.sh"
install -m 755 "$ROOT/start.sh" "$DEST/start.sh"
cp "$ROOT/02_VERSION" "$DEST/02_VERSION"

echo "[OK] TZK ADB instalado em $DEST"
echo "Inicie com: bash $DEST/start.sh"
