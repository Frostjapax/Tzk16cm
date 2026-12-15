#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_ZIP="https://github.com/Frostjapax/Tzk16cm/archive/refs/heads/main.zip"
TMP="$HOME/.headtrick-install"

echo "================================"
echo "       HEADTRICK INSTALLER"
echo "================================"

for cmd in curl unzip bash; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        pkg install -y "$cmd" || exit 1
    fi
done

rm -rf "$TMP"
mkdir -p "$TMP"

echo "[INFO] Preparando instalação..."

if ! curl -fL --retry 3 "$REPO_ZIP" -o "$TMP/pacote.zip"; then
    echo "[ERRO] Não foi possível baixar o pacote."
    exit 1
fi

if ! unzip -q "$TMP/pacote.zip" -d "$TMP"; then
    echo "[ERRO] Pacote inválido."
    exit 1
fi

ROOT="$TMP/Tzk16cm-main/tzk_adb"

if [ ! -f "$ROOT/install.sh" ]; then
    echo "[ERRO] Instalador oficial não encontrado."
    exit 1
fi

for file in headtrick.sh start.sh auth_gate.sh auth_public.pem TERMOS_DE_USO.md 02_VERSION; do
    if [ ! -f "$ROOT/$file" ]; then
        echo "[ERRO] Arquivo obrigatório ausente: $file"
        exit 1
    fi
done

bash -n "$ROOT/install.sh"
bash -n "$ROOT/headtrick.sh"
bash -n "$ROOT/start.sh"
bash -n "$ROOT/auth_gate.sh"

echo "[INFO] Arquivos conferidos."
echo "[INFO] Iniciando instalação..."

bash "$ROOT/install.sh"

echo "[OK] Instalação concluída."
echo "[INFO] Abrindo Headtrick..."

if [ ! -f "$HOME/tzk_adb/start.sh" ]; then
    echo "[ERRO] start.sh não encontrado."
    exit 1
fi

exec bash "$HOME/tzk_adb/start.sh"
