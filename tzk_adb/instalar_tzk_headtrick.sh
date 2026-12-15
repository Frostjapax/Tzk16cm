#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

BUNDLE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC_HEAD="$BUNDLE_DIR/headtrick.sh"
SRC_AUTH="$BUNDLE_DIR/auth_gate.sh"

fail() { echo "[ERRO] $*" >&2; exit 1; }
[[ -s "$SRC_HEAD" && -s "$SRC_AUTH" ]] || fail "Coloque este instalador junto de headtrick.sh e auth_gate.sh."
command -v bash >/dev/null 2>&1 || fail "Bash não encontrado."

bash -n "$SRC_HEAD" || fail "Sintaxe inválida em headtrick.sh."
bash -n "$SRC_AUTH" || fail "Sintaxe inválida em auth_gate.sh."
grep -Fq 'exec bash "$_TZK_ROOT/auth_gate.sh" "$@"' "$SRC_HEAD" || fail "Proteção de autenticação ausente no painel."
grep -Fq 'export TZK_AUTH_OK=1' "$SRC_AUTH" || fail "Liberação de sessão ausente no auth_gate.sh."
grep -Fq 'MAIN="$ROOT/headtrick.sh"' "$SRC_AUTH" || fail "O auth_gate não aponta para headtrick.sh."

target="${TZK_TARGET_DIR:-}"
if [[ -z "$target" ]]; then
  for candidate in "$HOME/Tzk16cm/tzk_adb" "$HOME/TZK16cm/tzk_adb" "$HOME/tzk_adb"; do
    if [[ -d "$candidate" && -f "$candidate/auth_gate.sh" ]]; then
      target="$candidate"
      break
    fi
  done
fi
[[ -n "$target" && -d "$target" ]] || fail "Pasta tzk_adb não localizada. Defina TZK_TARGET_DIR."
[[ -s "$target/TERMOS_DE_USO.md" ]] || fail "TERMOS_DE_USO.md não encontrado no destino."
[[ -s "$target/auth_public.pem" ]] || fail "auth_public.pem não encontrado no destino."

stamp="$(date +%Y%m%d_%H%M%S)"
backup="$target/backups/headtrick-update-$stamp"
stage="$(mktemp -d "$target/.tzk-update.XXXXXX")"
cleanup() { rm -rf "$stage"; }
trap cleanup EXIT

install -m 755 "$SRC_HEAD" "$stage/headtrick.sh"
install -m 755 "$SRC_AUTH" "$stage/auth_gate.sh"
bash -n "$stage/headtrick.sh" || fail "Falha na validação do painel preparado."
bash -n "$stage/auth_gate.sh" || fail "Falha na validação da autenticação preparada."

mkdir -p "$backup"
for file in headtrick.sh auth_gate.sh; do
  if [[ -e "$target/$file" ]]; then cp -p "$target/$file" "$backup/$file"; fi
done

restore() {
  for file in headtrick.sh auth_gate.sh; do
    if [[ -e "$backup/$file" ]]; then cp -p "$backup/$file" "$target/$file"
    else rm -f "$target/$file"; fi
  done
}

if ! install -m 755 "$stage/headtrick.sh" "$target/headtrick.sh" || \
   ! install -m 755 "$stage/auth_gate.sh" "$target/auth_gate.sh" || \
   ! bash -n "$target/headtrick.sh" || \
   ! bash -n "$target/auth_gate.sh"; then
  restore
  fail "Atualização não concluída; arquivos anteriores restaurados."
fi

echo "[OK] Painel e autenticação atualizados."
echo "[OK] Backup: $backup"
echo "[OK] Os demais arquivos do projeto foram preservados."
echo "Inicie com: bash \"$target/start.sh\""
