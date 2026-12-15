#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/tzk_adb"
BACKUP_DIR="$DEST/backups"
STAMP="$(date +%Y%m%d-%H%M%S)"

echo "===== TZK ADB | INSTALADOR ====="

for f in headtrick.sh start.sh auth_gate.sh auth_public.pem TERMOS_DE_USO.md 02_VERSION; do
    if [[ ! -s "$ROOT/$f" ]]; then
        echo "[ERRO] Arquivo necessário ausente: $f"
        exit 1
    fi
done

command -v pkg >/dev/null 2>&1 || {
    echo "[ERRO] Gerenciador de pacotes do Termux indisponível."
    exit 1
}

pkg update -y
pkg install -y bash android-tools coreutils grep sed gawk openssl termux-api

for f in headtrick.sh start.sh auth_gate.sh install.sh; do
    bash -n "$ROOT/$f" || {
        echo "[ERRO] Sintaxe inválida: $f"
        exit 1
    }
done

mkdir -p "$DEST" "$BACKUP_DIR" \
    "$DEST/config" "$DEST/logs" "$DEST/docs" "$DEST/locales"

for f in headtrick.sh start.sh auth_gate.sh auth_public.pem TERMOS_DE_USO.md 02_VERSION; do
    if [[ -e "$DEST/$f" ]]; then
        cp -p "$DEST/$f" "$BACKUP_DIR/$f.$STAMP.bak"
    fi
done

install -m 755 "$ROOT/headtrick.sh" "$DEST/headtrick.sh"
install -m 755 "$ROOT/start.sh" "$DEST/start.sh"
install -m 755 "$ROOT/auth_gate.sh" "$DEST/auth_gate.sh"
install -m 644 "$ROOT/auth_public.pem" "$DEST/auth_public.pem"
install -m 644 "$ROOT/TERMOS_DE_USO.md" "$DEST/TERMOS_DE_USO.md"
install -m 644 "$ROOT/02_VERSION" "$DEST/02_VERSION"

for f in headtrick.sh start.sh auth_gate.sh; do
    bash -n "$DEST/$f" || {
        echo "[ERRO] Falha na validação de $f"
        exit 1
    }
done

echo
echo "[OK] Instalação concluída."
echo "[OK] Arquivo principal: headtrick.sh"
echo "[OK] Autenticação preservada."
echo "[OK] Backups preservados em: $BACKUP_DIR"
echo
echo "Inicialize com: bash ~/tzk_adb/start.sh"
