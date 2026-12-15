#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/tzk_adb"

pkg update -y
pkg install -y bash android-tools coreutils grep sed gawk openssl

bash -n "$ROOT/TZK_HEADTRICK.sh"
bash -n "$ROOT/auth_gate.sh"
bash -n "$ROOT/start.sh"

mkdir -p "$DEST"/{config,logs,backups,docs,locales}

if [ -f "$DEST/TZK_HEADTRICK.sh" ]; then
  cp -p "$DEST/TZK_HEADTRICK.sh" \
    "$DEST/backups/TZK_HEADTRICK.sh.$(date +%Y%m%d-%H%M%S).bak"
fi

install -m 755 "$ROOT/TZK_HEADTRICK.sh" "$DEST/TZK_HEADTRICK.sh"
install -m 755 "$ROOT/start.sh" "$DEST/start.sh"
install -m 755 "$ROOT/auth_gate.sh" "$DEST/auth_gate.sh"
install -m 644 "$ROOT/auth_public.pem" "$DEST/auth_public.pem"
install -m 644 "$ROOT/TERMOS_DE_USO.md" "$DEST/TERMOS_DE_USO.md"
cp "$ROOT/02_VERSION" "$DEST/02_VERSION"

echo "[OK] TZK ADB instalado em $DEST"
echo "Inicie com: bash $DEST/start.sh"
