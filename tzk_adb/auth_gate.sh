#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PUB="$ROOT/auth_public.pem"
LICENSE="${TZK_LICENSE_FILE:-$HOME/.config/tzk-adb/license.tzk}"
MAIN="$ROOT/headtrick.sh"
NOTIFY_ID="27427"
NOTIFY_ACTIVE=0
TMP_PAYLOAD=""
TMP_SIG=""

tzk_notify_status() {
  local state="$1"
  command -v termux-notification >/dev/null 2>&1 || return 127

  # A notificacao nao pode bloquear a abertura do painel.
  if command -v timeout >/dev/null 2>&1; then
    timeout 3s termux-notification --id "$NOTIFY_ID" --title "TZK ADB" \
      --content "headtrick: ${state}" --ongoing </dev/null >/dev/null 2>&1
    return $?
  fi

  # Fallback para ambientes sem timeout.
  termux-notification --id "$NOTIFY_ID" --title "TZK ADB" \
    --content "headtrick: ${state}" --ongoing </dev/null >/dev/null 2>&1 &
  return 0
}

tzk_cleanup() {
  [[ -n "$TMP_PAYLOAD" ]] && rm -f "$TMP_PAYLOAD" || true
  [[ -n "$TMP_SIG" ]] && rm -f "$TMP_SIG" || true
  if [[ "$NOTIFY_ACTIVE" == 1 ]]; then
    tzk_notify_status off || true
  fi
}
trap tzk_cleanup EXIT

if [[ ! -f "$ROOT/TERMOS_DE_USO.md" ]]; then
  echo "[ERRO] Arquivo de termos ausente."
  exit 1
fi

echo
echo "=========================================="
echo " TZK ADB - TERMOS DE USO"
echo "=========================================="
cat "$ROOT/TERMOS_DE_USO.md"
echo

read -r -p "Voce aceita os termos? [s/N]: " ACCEPT
case "$ACCEPT" in
  s|S|sim|SIM) ;;
  *) echo "[INFO] Termos nao aceitos. Encerrando."; exit 0 ;;
esac

echo
read -r -p "Autoriza modificacoes no Android nesta sessao? [s/N]: " MODIFY
case "$MODIFY" in
  s|S|sim|SIM) export TZK_ALLOW_SYSTEM_MODS=1 ;;
  *) export TZK_ALLOW_SYSTEM_MODS=0 ;;
esac

# Verificacao da credencial assinada.
[ -s "$PUB" ] || {
  echo "[ERRO] Chave publica ausente."
  exit 1
}
[ -s "$LICENSE" ] || {
  echo "[ERRO] Credencial nao encontrada: $LICENSE"
  echo "Solicite seu arquivo .tzklic ao administrador."
  exit 1
}
command -v openssl >/dev/null 2>&1 || {
  echo "[ERRO] OpenSSL nao instalado."
  exit 1
}

TMP_PAYLOAD="$(mktemp)"
TMP_SIG="$(mktemp)"

head -n 4 "$LICENSE" > "$TMP_PAYLOAD"
SIGNATURE="$(sed -n 's/^SIGNATURE=//p' "$LICENSE")"

[ -n "$SIGNATURE" ] || {
  echo "[ERRO] Assinatura ausente."
  exit 1
}

printf '%s' "$SIGNATURE" | base64 -d > "$TMP_SIG" || {
  echo "[ERRO] Assinatura invalida."
  exit 1
}

openssl dgst -sha256 -verify "$PUB" \
  -signature "$TMP_SIG" "$TMP_PAYLOAD" >/dev/null 2>&1 || {
  echo "[ERRO] Credencial nao assinada pelo administrador."
  exit 1
}

LIC_ID="$(sed -n 's/^ID=//p' "$TMP_PAYLOAD")"
LIC_NICK="$(sed -n 's/^NICK=//p' "$TMP_PAYLOAD")"
LIC_SALT="$(sed -n 's/^SALT=//p' "$TMP_PAYLOAD")"
LIC_HASH="$(sed -n 's/^HASH=//p' "$TMP_PAYLOAD")"

[[ "$LIC_ID" =~ ^[A-Za-z0-9._-]{3,48}$ ]] || exit 1
[[ "$LIC_SALT" =~ ^[a-f0-9]{32}$ ]] || exit 1
[[ "$LIC_HASH" == '$6$'* ]] || exit 1

echo
echo "=========================================="
echo " TZK ADB - LOGIN"
echo "=========================================="
read -r -p "ID: " USER_ID
read -r -p "Nick: " USER_NICK
read -r -s -p "Senha: " USER_PASS
echo

if [[ "$USER_ID" != "$LIC_ID" || "$USER_NICK" != "$LIC_NICK" ]]; then
  echo "[ERRO] ID ou Nick incorreto."
  exit 1
fi

CHECK_HASH="$(openssl passwd -6 -salt "$LIC_SALT" "$USER_PASS")"
unset USER_PASS

if [[ "$CHECK_HASH" != "$LIC_HASH" ]]; then
  echo "[ERRO] Senha incorreta."
  exit 1
fi

echo "[OK] Autenticacao validada."
if [[ "$TZK_ALLOW_SYSTEM_MODS" == 1 ]]; then
  echo "[OK] Modificacoes autorizadas nesta sessao."
else
  echo "[INFO] Modo somente leitura ativado."
fi

# Intercepta os comandos ADB usados pelo script principal.
# No modo somente leitura, somente comandos conhecidos de consulta passam.
adb() {
  if [[ "${TZK_ALLOW_SYSTEM_MODS:-0}" == 1 ]]; then
    command adb "$@"
    return $?
  fi

  if [[ "${1:-}" == "shell" ]]; then
    shift
    local cmd="$*"
    case "$cmd" in
      getprop*|dumpsys*|wm\ size|wm\ density|settings\ get*|\
      pm\ list*|cmd\ package\ list*|df*|free*|cat\ *|ls*|\
      ps*|top*|logcat\ -d*|getevent\ -lp*)
        command adb shell "$@"
        return $?
        ;;
      *)
        echo "[BLOQUEADO] Comando ADB nao permitido no modo somente leitura."
        return 126
        ;;
    esac
  fi

  case "${1:-}" in
    devices|get-state|version|pair|connect|disconnect)
      command adb "$@"
      return $?
      ;;
    *)
      echo "[BLOQUEADO] Operacao ADB nao permitida no modo somente leitura."
      return 126
      ;;
  esac
}
export -f adb
export TZK_ALLOW_SYSTEM_MODS

[ -f "$MAIN" ] || {
  echo "[ERRO] Script principal ausente: $MAIN"
  exit 1
}

if tzk_notify_status on; then
  NOTIFY_ACTIVE=1
else
  echo "[INFO] Notificacoes indisponiveis; instale e configure o Termux:API para exibi-las."
fi

set +e
export TZK_AUTH_OK=1
bash "$MAIN" "$@"
PANEL_STATUS=$?
set -e

if [[ "$NOTIFY_ACTIVE" == 1 ]]; then
  tzk_notify_status off || echo "[INFO] Nao foi possivel atualizar a notificacao de encerramento."
  NOTIFY_ACTIVE=0
fi
exit "$PANEL_STATUS"
