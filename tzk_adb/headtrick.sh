#!/usr/bin/env bash
set -u

# O painel só pode ser iniciado após a validação do auth_gate.sh.
if [[ "${TZK_AUTH_OK:-0}" != "1" ]]; then
    _TZK_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
    exec bash "$_TZK_ROOT/auth_gate.sh" "$@"
fi

# ==============================================================================
# TZK ADB v11 — CLEAN MODERN AESTHETIC PURPLE EDITION
# - Visual roxo estético moderno e limpo nas bordas, cabeçalho e letras das opções
# - Pareamento ADB obrigatório em TODAS as opções operacionais
# - Instalação automática do android-tools + redirecionamento ao pareamento ADB
# - Nova opção no menu principal: Apagar Bugreport & Logs Profundas
# - Personalização clean exclusiva do dono (protegida por PIN local SHA-256)
# - v11.1 auditada: correções aplicadas (ver RELATORIO_AUDITORIA_TZK_ADB)
# ==============================================================================

HOME="${HOME:-/tmp}"
TZK_HOME="${HOME}/TZK-ADB"
TZK_HEADTRICK_APPLIED=0
TZK_HEADTRICK_STATUS="off"
TZK_BACKUP_DIR="${TZK_HOME}/backups"
TZK_LOG_DIR="${TZK_HOME}/logs"
TZK_LANG_DIR="${TZK_HOME}/locales"
TZK_CONF_FILE="${TZK_HOME}/tzk_ui.conf"
TZK_LOG_FILE="${TZK_LOG_DIR}/tzk_adb.log"
TZK_OWNER_PIN_FILE="${TZK_HOME}/.owner_tzk.sha256"

mkdir -p "$TZK_HOME" "$TZK_BACKUP_DIR" "$TZK_LOG_DIR" "$TZK_LANG_DIR"

TZK_MODELO="$(getprop ro.product.model 2>/dev/null || true)"
[[ -z "$TZK_MODELO" ]] && TZK_MODELO="$(uname -m 2>/dev/null || echo "Android")"

# Preferências padrão — Roxo Estético Moderno Clean
TZK_LANG="pt-BR"
TZK_TEMA_MODO="dark"          # dark | light
TZK_ACCENT_ID="violet"        # violet | lavender | orchid | plum | iris | amethyst
TZK_BORDA_ESTILO="rounded"    # rounded | double | heavy | ascii
TZK_LARGURA_PAINEL="66"       # 56 a 78
TZK_MOSTRAR_SUBTITULO="1"    # 1 | 0
TZK_LIMPAR_TELA="1"          # 1 | 0
TZK_MOSTRAR_COMPAT="1"       # 1 | 0

declare -A TZK_I18N_PT_BR=(
    ["TITLE_MAIN"]="TZK ADB — SUITE CLEAN"
    ["PROMPT_MENU"]="Selecione [01-27]: "
    ["ERR_INVALID"]="[!] Opção inválida. Digite um número de 01 a 27."
    ["ERR_RANGE"]="[!] Opção inválida. Digite um número de %s."
    ["ERR_OPCAO"]="[!] Opção inválida."
    ["PRESS_ENTER"]="Pressione ENTER para voltar ao menu..."
    ["APPLIED_FMT"]="[+] %s concluído (%d comandos processados)."
    ["BACKUP_OK"]="[+] Backup salvo em %s."
    ["BACKUP_NONE"]="[!] Nenhum backup encontrado."
    ["RESTORE_OK"]="[+] Backup restaurado (%s)."
    ["EXIT_MSG"]="[+] TZK ADB encerrado."
    ["LANG_TITLE"]="IDIOMAS (i18n)"
    ["LANG_ACTIVE"]="Idioma ativo"
    ["LANG_APPLIED"]="[+] Idioma salvo: %s"
    ["LANG_ADD_OK"]="[+] Idioma adicionado e ativado: %s"
    ["CUST_TITLE"]="PERSONALIZAÇÃO EXCLUSIVA (CLEAN)"
    ["CUST_APPLIED"]="[+] Personalização salva em %s."
    ["CUST_RESET"]="[+] Visual restaurado para Roxo Estético Clean."
    ["M01"]="Estatísticas de FPS do FF"
    ["M02"]="Sincronia de GPU + FPS"
    ["M03"]="Sincronia de Hz + FPS"
    ["M04"]="Massinha do Free Fire"
    ["M05"]="Booster de FPS"
    ["M06"]="Calibração do Toque"
    ["M07"]="Resposta do Toque"
    ["M08"]="Sensibilidade X e Y"
    ["M09"]="Dragsmith na Tela"
    ["M10"]="Toque 240Hz"
    ["M11"]="Configurar Retinal"
    ["M12"]="Resolução (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="Controle de RAM"
    ["M15"]="Status & Parear ADB"
    ["M16"]="Dados do Aparelho"
    ["M17"]="Rede e IP"
    ["M18"]="Diagnóstico do Jogo"
    ["M19"]="Apagar Bugreport & Logs"
    ["M20"]="HEADTRICK — Resposta e diagnóstico"
    ["M21"]="Ajustes & Personalizar"
    ["M22"]="Sair"
    ["M23"]="Monitor de Hz da Tela"
    ["M24"]="Diagnóstico do Touch"
    ["M25"]="Estabilidade de FPS"
    ["M26"]="Temperatura e Desempenho"
    ["M27"]="Otimização Inteligente"
)

declare -A TZK_I18N_EN_US=(
    ["TITLE_MAIN"]="TZK ADB — CLEAN SUITE"
    ["PROMPT_MENU"]="Select [01-27]: "
    ["ERR_INVALID"]="[!] Invalid option. Enter 01 to 27."
    ["ERR_RANGE"]="[!] Invalid option. Enter a number from %s."
    ["ERR_OPCAO"]="[!] Invalid option."
    ["PRESS_ENTER"]="Press ENTER to return..."
    ["APPLIED_FMT"]="[+] %s applied (%d commands processed)."
    ["BACKUP_OK"]="[+] Backup saved to %s."
    ["BACKUP_NONE"]="[!] No backup found."
    ["RESTORE_OK"]="[+] Backup restored (%s)."
    ["EXIT_MSG"]="[+] TZK ADB closed."
    ["LANG_TITLE"]="LANGUAGES (i18n)"
    ["LANG_ACTIVE"]="Active language"
    ["LANG_APPLIED"]="[+] Language saved: %s"
    ["LANG_ADD_OK"]="[+] Language added: %s"
    ["CUST_TITLE"]="EXCLUSIVE CLEAN CUSTOMIZATION"
    ["CUST_APPLIED"]="[+] Saved to %s."
    ["CUST_RESET"]="[+] Reset to Clean Aesthetic Purple."
    ["M01"]="FF FPS Statistics"
    ["M02"]="GPU + FPS Sync"
    ["M03"]="Hz + FPS Sync"
    ["M04"]="Free Fire Massinha"
    ["M05"]="FPS Booster"
    ["M06"]="Touch Calibration"
    ["M07"]="Touch Response"
    ["M08"]="X/Y Sensitivity"
    ["M09"]="Display Dragsmith"
    ["M10"]="240Hz Touch"
    ["M11"]="Retinal Setup"
    ["M12"]="Resolution (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="RAM Control"
    ["M15"]="ADB Status & Pair"
    ["M16"]="Device Info"
    ["M17"]="Network & IP"
    ["M18"]="Game Diagnostics"
    ["M19"]="Wipe Bugreport & Logs"
    ["M20"]="HEADTRICK — Response & diagnostics"
    ["M21"]="Settings & Customize"
    ["M22"]="Exit"
    ["M23"]="Display Hz Monitor"
    ["M24"]="Touch Diagnostics"
    ["M25"]="FPS Stability"
    ["M26"]="Thermal and Performance"
    ["M27"]="Smart Optimization"
)

declare -A TZK_I18N_ES_ES=(
    ["TITLE_MAIN"]="TZK ADB — SUITE CLEAN"
    ["PROMPT_MENU"]="Selecciona [01-27]: "
    ["ERR_INVALID"]="[!] Opción inválida. Escribe del 01 al 27."
    ["ERR_RANGE"]="[!] Opción inválida. Escribe un número de %s."
    ["ERR_OPCAO"]="[!] Opción inválida."
    ["PRESS_ENTER"]="Presiona ENTER para volver..."
    ["APPLIED_FMT"]="[+] %s aplicado (%d comandos procesados)."
    ["BACKUP_OK"]="[+] Respaldo guardado en %s."
    ["BACKUP_NONE"]="[!] No hay respaldo."
    ["RESTORE_OK"]="[+] Respaldo restaurado (%s)."
    ["EXIT_MSG"]="[+] TZK ADB cerrado."
    ["LANG_TITLE"]="IDIOMAS (i18n)"
    ["LANG_ACTIVE"]="Idioma activo"
    ["LANG_APPLIED"]="[+] Idioma guardado: %s"
    ["LANG_ADD_OK"]="[+] Idioma agregado: %s"
    ["CUST_TITLE"]="PERSONALIZACIÓN EXCLUSIVA CLEAN"
    ["CUST_APPLIED"]="[+] Guardado en %s."
    ["CUST_RESET"]="[+] Restaurado a Morado Estético Clean."
    ["M01"]="Estadísticas FPS FF"
    ["M02"]="Sincronía GPU + FPS"
    ["M03"]="Sincronía Hz + FPS"
    ["M04"]="Massinha Free Fire"
    ["M05"]="Booster de FPS"
    ["M06"]="Calibración Táctil"
    ["M07"]="Respuesta Táctil"
    ["M08"]="Sensibilidad X/Y"
    ["M09"]="Dragsmith Pantalla"
    ["M10"]="Toque 240Hz"
    ["M11"]="Configurar Retinal"
    ["M12"]="Resolución (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="Control de RAM"
    ["M15"]="Estado & Vincular ADB"
    ["M16"]="Datos del Equipo"
    ["M17"]="Red e IP"
    ["M18"]="Diagnóstico Juego"
    ["M19"]="Borrar Bugreport & Logs"
    ["M20"]="HEADTRICK — Respuesta y diagnóstico"
    ["M21"]="Ajustes & Personalizar"
    ["M22"]="Salir"
    ["M23"]="Monitor de Hz de Pantalla"
    ["M24"]="Diagnóstico Táctil"
    ["M25"]="Estabilidad de FPS"
    ["M26"]="Temperatura y Rendimiento"
    ["M27"]="Optimización Inteligente"
)

declare -A TZK_I18N_CUSTOM=()

tr_msg() {
    local key="$1"
    case "$TZK_LANG" in
        pt-BR) printf "%s" "${TZK_I18N_PT_BR[$key]:-${TZK_I18N_CUSTOM[$key]:-$key}}" ;;
        en-US) printf "%s" "${TZK_I18N_EN_US[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}" ;;
        es-ES) printf "%s" "${TZK_I18N_ES_ES[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}" ;;
        *)     printf "%s" "${TZK_I18N_CUSTOM[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}" ;;
    esac
}

carregar_idioma_custom() {
    local codigo="$1"
    local arq="${TZK_LANG_DIR}/${codigo}.lang"
    TZK_I18N_CUSTOM=()
    if [[ -f "$arq" ]]; then
        while IFS='=' read -r k v; do
            [[ -z "$k" || "$k" == \#* ]] && continue
            TZK_I18N_CUSTOM["$k"]="$v"
        done < "$arq"
    fi
}

salvar_preferencias() {
    cat > "$TZK_CONF_FILE" <<EOF
TZK_LANG="${TZK_LANG}"
TZK_TEMA_MODO="${TZK_TEMA_MODO}"
TZK_ACCENT_ID="${TZK_ACCENT_ID}"
TZK_BORDA_ESTILO="${TZK_BORDA_ESTILO}"
TZK_LARGURA_PAINEL="${TZK_LARGURA_PAINEL}"
TZK_MOSTRAR_SUBTITULO="${TZK_MOSTRAR_SUBTITULO}"
TZK_LIMPAR_TELA="${TZK_LIMPAR_TELA}"
TZK_MOSTRAR_COMPAT="${TZK_MOSTRAR_COMPAT}"
EOF
}

carregar_preferencias() {
    if [[ -f "$TZK_CONF_FILE" ]]; then
        # shellcheck disable=SC1090
        source "$TZK_CONF_FILE" 2>/dev/null || true
    fi
    [[ "$TZK_LANG" != "pt-BR" && "$TZK_LANG" != "en-US" && "$TZK_LANG" != "es-ES" ]] && carregar_idioma_custom "$TZK_LANG"
}

COR_RESET="\033[0m"
COR_FUNDO=""
COR_TEXTO=""
COR_DESTAQUE=""
COR_LETRA_OP=""
COR_BORDA=""
COR_SECAO=""

aplicar_paleta_visual() {
    case "$TZK_ACCENT_ID" in
        violet)   COR_DESTAQUE="\033[38;5;141m"; COR_LETRA_OP="\033[38;5;183m"; COR_SECAO="\033[38;5;135m" ;;
        lavender) COR_DESTAQUE="\033[38;5;183m"; COR_LETRA_OP="\033[38;5;225m"; COR_SECAO="\033[38;5;141m" ;;
        orchid)   COR_DESTAQUE="\033[38;5;177m"; COR_LETRA_OP="\033[38;5;219m"; COR_SECAO="\033[38;5;134m" ;;
        plum)     COR_DESTAQUE="\033[38;5;135m"; COR_LETRA_OP="\033[38;5;177m"; COR_SECAO="\033[38;5;99m"  ;;
        iris)     COR_DESTAQUE="\033[38;5;105m"; COR_LETRA_OP="\033[38;5;147m"; COR_SECAO="\033[38;5;99m"  ;;
        amethyst) COR_DESTAQUE="\033[38;5;171m"; COR_LETRA_OP="\033[38;5;183m"; COR_SECAO="\033[38;5;129m" ;;
        *)        COR_DESTAQUE="\033[38;5;141m"; COR_LETRA_OP="\033[38;5;183m"; COR_SECAO="\033[38;5;135m" ;;
    esac

    if [[ "$TZK_TEMA_MODO" == "light" ]]; then
        COR_FUNDO="\033[48;5;255m"
        COR_TEXTO="\033[38;5;54m"
        COR_BORDA="\033[38;5;98m"
        COR_LETRA_OP="\033[38;5;55m"
    else
        COR_FUNDO="\033[48;5;233m"
        COR_TEXTO="\033[38;5;254m"
        COR_BORDA="\033[38;5;98m"
    fi
}

linha_borda() {
    local tipo="${1:-$TZK_BORDA_ESTILO}"
    local largura="${2:-$TZK_LARGURA_PAINEL}"
    local ch_esq="╭" ch_meio="─" ch_dir="╮"

    case "$tipo" in
        double)  ch_esq="╔"; ch_meio="═"; ch_dir="╗" ;;
        heavy)   ch_esq="┏"; ch_meio="━"; ch_dir="┓" ;;
        ascii)   ch_esq="+"; ch_meio="-"; ch_dir="+" ;;
        *)       ch_esq="╭"; ch_meio="─"; ch_dir="╮" ;;
    esac

    local corpo=""
    local i
    for ((i = 0; i < largura - 2; i++)); do
        corpo="${corpo}${ch_meio}"
    done
    printf "%b%s%s%s%b\n" "$COR_BORDA" "$ch_esq" "$corpo" "$ch_dir" "$COR_RESET"
}

tzk_log() {
    printf "[%s] [%s] %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2" >> "$TZK_LOG_FILE"
}

tzk_sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        printf "%s" "$1" | sha256sum | awk '{print $1}'
    elif command -v python3 >/dev/null 2>&1; then
        printf "%s" "$1" | python3 -c 'import sys,hashlib; print(hashlib.sha256(sys.stdin.buffer.read()).hexdigest())'
    else
        return 1
    fi
}

tzk_verificar_dono_personalizacao() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bACESSO EXCLUSIVO — PERSONALIZAÇÃO DO DONO%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"

    if [[ ! -f "$TZK_OWNER_PIN_FILE" ]]; then
        printf "  %bPrimeiro acesso:%b crie sua senha/PIN pessoal para trancar esta aba.\n" "$COR_LETRA_OP" "$COR_RESET"
        read -r -s -p "  Novo PIN pessoal: " novo_pin
        echo ""
        if [[ -z "$novo_pin" ]]; then
            printf "  \033[38;5;196m[!] PIN vazio não permitido.\033[0m\n"
            return 1
        fi
        local hash_novo=""
        hash_novo="$(tzk_sha256 "$novo_pin")" || hash_novo=""
        if [[ -z "$hash_novo" ]]; then
            printf "  \033[38;5;196m[!] Nenhuma ferramenta SHA-256 (sha256sum/python3). PIN não gravado.\033[0m\n"
            return 1
        fi
        printf '%s\n' "$hash_novo" > "$TZK_OWNER_PIN_FILE"
        chmod 600 "$TZK_OWNER_PIN_FILE" 2>/dev/null || true
        printf "  \033[38;5;48m[✓] PIN pessoal gravado com sucesso!\033[0m\n"
        return 0
    fi

    read -r -s -p "  Digite seu PIN pessoal: " pin_in
    echo ""
    local hash_salvo hash_in
    hash_salvo="$(tr -d '[:space:]' < "$TZK_OWNER_PIN_FILE")"
    hash_in="$(tzk_sha256 "$pin_in")" || hash_in=""
    if [[ ${#hash_salvo} -ne 64 ]]; then
        printf "  \033[38;5;196m[!] Arquivo de PIN ausente ou em formato antigo.\033[0m\n"
        printf "  Apague %s para cadastrar um novo PIN.\n" "$TZK_OWNER_PIN_FILE"
        return 1
    fi
    if [[ -n "$hash_in" && "$hash_in" == "$hash_salvo" ]]; then
        return 0
    else
        printf "  \033[38;5;196m[!] PIN incorreto. Acesso negado.\033[0m\n"
        return 1
    fi
}

tzk_spinner_step() {
    local msg="$1"
    local pct="$2"
    local width=24
    local filled=$(( pct * width / 100 ))
    local empty=$(( width - filled ))
    local bar_fill="" bar_emp=""
    local i
    for ((i = 0; i < filled; i++)); do bar_fill="${bar_fill}█"; done
    for ((i = 0; i < empty; i++)); do bar_emp="${bar_emp}░"; done
    printf "\r  %b[%s%s]%b %3d%%  %b%s%b" "$COR_DESTAQUE" "$bar_fill" "$bar_emp" "$COR_RESET" "$pct" "$COR_LETRA_OP" "$msg" "$COR_RESET"
}

tzk_adb_select_device() {
    local devices preferred count

    devices="$(adb devices 2>/dev/null | awk 'NR > 1 && $2 == "device" {print $1}')"

    if [[ -n "${ANDROID_SERIAL:-}" ]] &&
       printf '%s\n' "$devices" | grep -Fxq "$ANDROID_SERIAL"; then
        return 0
    fi

    preferred="$(printf '%s\n' "$devices" |
        awk '/^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+$/ {print; exit}')"

    if [[ -z "$preferred" ]]; then
        count="$(printf '%s\n' "$devices" | sed '/^$/d' | wc -l)"
        if [[ "$count" -eq 1 ]]; then
            preferred="$devices"
        else
            unset ANDROID_SERIAL
            return 1
        fi
    fi

    export ANDROID_SERIAL="$preferred"
    return 0
}

tzk_adb_connected() {
    command -v adb >/dev/null 2>&1 || return 1
    tzk_adb_select_device || return 1
    [[ "$(adb get-state 2>/dev/null || true)" == "device" ]]
}

tzk_modificacoes_permitidas() {
    if [[ "${TZK_ALLOW_SYSTEM_MODS:-0}" == "1" ]]; then
        return 0
    fi
    printf "\n  [BLOQUEADO] Esta sessao esta em modo somente leitura.\n"
    printf "  Autorize modificacoes ao iniciar uma nova sessao para executar esta acao.\n"
    return 1
}

tzk_run_cmd_checked() {
    local cmd="$1"
    [[ -z "$cmd" ]] && return 0
    tzk_modificacoes_permitidas || return 126
    if tzk_adb_connected; then
        adb shell "$cmd" >/dev/null 2>&1
        return $?
    else
        return 1
    fi
}

tzk_run_cmd() {
    tzk_run_cmd_checked "$1" || true
}

tzk_run_cmd_out() {
    local cmd="$1"
    [[ -z "$cmd" ]] && return 0
    if tzk_adb_connected; then
        adb shell "$cmd" 2>/dev/null | tr -d '\r'
    else
        return 1
    fi
}

tzk_limpeza_silenciosa() {
    tzk_run_cmd "logcat -c"
    # Limpeza automática: só logs e cache. Não apaga arquivos do usuário nem reseta estatísticas.
    tzk_run_cmd "pm trim-caches 512M"
    rm -rf "${TZK_LOG_DIR}"/*.old 2>/dev/null || true
}

tzk_leitura_silenciosa_pos_pareio() {
    local mod sdk abi res dpi
    mod="$(tzk_run_cmd_out "getprop ro.product.model")"
    sdk="$(tzk_run_cmd_out "getprop ro.build.version.sdk")"
    abi="$(tzk_run_cmd_out "getprop ro.product.cpu.abi")"
    res="$(tzk_run_cmd_out "wm size" | awk -F': ' '{print $2}' | tail -n 1)"
    dpi="$(tzk_run_cmd_out "wm density" | awk -F': ' '{print $2}' | tail -n 1)"

    [[ -n "$mod" ]] && TZK_MODELO="$mod"
    TZK_DEV_SDK="${sdk:-N/A}"
    TZK_DEV_ABI="${abi:-N/A}"
    TZK_DEV_RES="${res:-desconhecida}"
    TZK_DEV_DPI="${dpi:-desconhecido}"

    tzk_limpeza_silenciosa
    tzk_log "SILENT_READ" "modelo=${TZK_MODELO} sdk=${TZK_DEV_SDK} res=${TZK_DEV_RES} dpi=${TZK_DEV_DPI}"
}

tzk_preparar_adb() {
    if command -v adb >/dev/null 2>&1 && adb version >/dev/null 2>&1; then
        return 0
    fi

    printf "  %b[*] Reparando ADB e bibliotecas do Termux...%b
" "$COR_LETRA_OP" "$COR_RESET"

    if ! command -v pkg >/dev/null 2>&1; then
        printf "  [38;5;196m[!] [0mGerenciador de pacotes indisponível.
"
        return 1
    fi

    pkg update -y || return 1
    apt-get install --reinstall -y android-tools libprotobuf || return 1
    hash -r

    if ! command -v adb >/dev/null 2>&1 || ! adb version; then
        printf "  [38;5;196m[!] [0mADB continua indisponível.
"
        return 1
    fi

    printf "  [38;5;48m[✓] [0mADB e bibliotecas validados.
"
    return 0
}

tzk_adb_mdns_endpoint() {
    local service="$1"
    adb mdns services 2>/dev/null | awk -v svc="$service" '
        index($0, svc) {
            for (i = 1; i <= NF; i++) {
                if ($i ~ /:[0-9]+$/) {
                    print $i
                    exit
                }
            }
        }
    '
}

tzk_parear_e_ler_adb() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bPAREAMENTO AUTOMÁTICO ADB + LEITURA SILENCIOSA%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"

    tzk_preparar_adb || return 1

    if tzk_adb_connected; then
        printf "  \033[38;5;48m[✓] \033[0mDispositivo já conectado via ADB.\n"
        tzk_leitura_silenciosa_pos_pareio
        return 0
    fi

    local pair_addr="" connect_addr="" pair_code=""
    local pair_out="" connect_out="" pair_host=""

    printf "  %b[*] Procurando dispositivos na Depuração sem fio...%b\n" "$COR_LETRA_OP" "$COR_RESET"

    connect_addr="$(tzk_adb_mdns_endpoint "_adb-tls-connect._tcp")"

    if [[ -n "$connect_addr" ]]; then
        connect_out="$(adb connect "$connect_addr" 2>&1 || true)"
        if tzk_adb_connected; then
            printf "  \033[38;5;48m[✓] \033[0mDispositivo autorizado reconectado.\n"
            tzk_leitura_silenciosa_pos_pareio
            return 0
        fi
    fi

    pair_addr="$(tzk_adb_mdns_endpoint "_adb-tls-pairing._tcp")"
    connect_addr="$(tzk_adb_mdns_endpoint "_adb-tls-connect._tcp")"

    if [[ -z "$pair_addr" ]]; then
        printf "  [i] Serviço de pareamento não localizado automaticamente.\n"
        read -r -p "  IP:PORTA de pareamento: " pair_addr || return 1
    else
        printf "  [OK] Pareamento localizado: %s\n" "$pair_addr"
    fi

    pair_host="${pair_addr%:*}"

    if [[ -z "$connect_addr" ]]; then
        read -r -p "  Porta de conexão exibida em Depuração sem fio: " connect_port || return 1
        if [[ "$connect_port" =~ ^[0-9]+$ ]] && (( connect_port >= 1 && connect_port <= 65535 )); then
            connect_addr="${pair_host}:${connect_port}"
        else
            printf "  \033[38;5;196m[!] \033[0mPorta inválida.\n"
            return 1
        fi
    else
        printf "  [OK] Conexão localizada: %s\n" "$connect_addr"
    fi

    if [[ ! "$pair_addr" =~ ^[^:]+:[0-9]+$ || ! "$connect_addr" =~ ^[^:]+:[0-9]+$ ]]; then
        printf "  \033[38;5;196m[!] \033[0mEndereço ou porta inválidos.\n"
        return 1
    fi

    read -r -p "  Código de pareamento (6 dígitos): " pair_code || return 1

    if [[ ! "$pair_code" =~ ^[0-9]{6}$ ]]; then
        printf "  \033[38;5;196m[!] \033[0mCódigo inválido.\n"
        return 1
    fi

    printf "  %b[*] Solicitando pareamento ao Android...%b\n" "$COR_LETRA_OP" "$COR_RESET"

    if ! pair_out="$(adb pair "$pair_addr" "$pair_code" 2>&1)"; then
        printf "  \033[38;5;196m[!] \033[0mFalha no pareamento: %s\n" "$pair_out"
        return 1
    fi

    printf "  \033[38;5;48m[✓] \033[0mPareamento aceito pelo Android.\n"

    if ! connect_out="$(adb connect "$connect_addr" 2>&1)"; then
        printf "  \033[38;5;196m[!] \033[0mFalha na conexão: %s\n" "$connect_out"
        return 1
    fi

    if tzk_adb_connected; then
        printf "  \033[38;5;48m[✓] \033[0mConexão estabelecida.\n"
        tzk_leitura_silenciosa_pos_pareio
        printf "  \033[38;5;48m[✓] \033[0m%s | %s (%s dpi) pronto.\n" "$TZK_MODELO" "${TZK_DEV_RES:-nativa}" "${TZK_DEV_DPI:-padrão}"
        return 0
    fi

    printf "  \033[38;5;196m[✗] \033[0mADB não confirmou a conexão. Confira a autorização no Android.\n"
    return 1
}

tzk_exigir_pareamento_adb() {
    if tzk_adb_connected; then
        return 0
    fi
    printf "\n  %b[!] Pareamento ADB obrigatório antes de executar esta opção.%b\n" "$COR_DESTAQUE" "$COR_RESET"
    tzk_parear_e_ler_adb
    return $?
}

tzk_aviso_efeito() {
    printf "  %b[i] Parte destes comandos depende de fabricante/versão do Android; o efeito real precisa ser validado no aparelho.%b\n" "$COR_LETRA_OP" "$COR_RESET"
}

tzk_confirmar() {
    local resp=""
    printf "\n  %b[?]%b %s %b(s/N)%b " "$COR_DESTAQUE" "$COR_RESET" "$1" "$COR_LETRA_OP" "$COR_RESET"
    read -r resp || return 1
    [[ "$resp" =~ ^[SsYy]$ ]]
}

tzk_err_faixa() {
    printf "  $(tr_msg "ERR_RANGE")\n" "$1"
}

tzk_err_opcao() {
    printf "  $(tr_msg "ERR_OPCAO")\n"
}

tzk_compat_badge() {
    [[ "${TZK_MOSTRAR_COMPAT:-1}" != "1" ]] && return 0
    local ok_cnt="${1:-0}"
    local total_cnt="${2:-0}"
    if (( ok_cnt == total_cnt && total_cnt > 0 )); then
        printf "  \033[38;5;48m[VERDE]\033[0m %d/%d comandos executados via ADB.\n" "$ok_cnt" "$total_cnt"
    elif (( ok_cnt > 0 )); then
        printf "  \033[38;5;214m[AMARELO]\033[0m %d/%d via ADB (alguns exigem root/OEM).\n" "$ok_cnt" "$total_cnt"
    else
        printf "  \033[38;5;196m[VERMELHO]\033[0m 0/%d (bloqueado por permissão/OEM).\n" "$total_cnt"
    fi
}

tzk_run_batch() {
    local titulo="$1"
    shift
    local cmds=("$@")
    local total=${#cmds[@]}
    local ok_cnt=0
    local idx=0
    echo ""
    if [[ "${TZK_ALLOW_SYSTEM_MODS:-0}" != "1" ]]; then
        local lote_somente_leitura=1
        local lote_cmd
        for lote_cmd in "${cmds[@]}"; do
            case "$lote_cmd" in
                getprop*|dumpsys*|wm\ size|wm\ density|settings\ get*|\
                pm\ list*|cmd\ package\ list*|df*|free*|cat\ *|ls*|\
                ps*|top*|logcat\ -d*|getevent\ -lp*) ;;
                *) lote_somente_leitura=0; break ;;
            esac
        done
        if [[ "$lote_somente_leitura" != "1" ]]; then
            tzk_modificacoes_permitidas || true
            tzk_compat_badge 0 "$total"
            tzk_log "LOTE" "${titulo} (bloqueado - somente leitura)"
            return 126
        fi
    fi
    if ! tzk_adb_connected; then
        tzk_compat_badge 0 "$total"
        tzk_log "LOTE" "${titulo} (0/${total} ok - ADB desconectado)"
        return 1
    fi
    local saida="" rc=0
    for cmd in "${cmds[@]}"; do
        idx=$((idx + 1))
        if [[ "${TZK_MOSTRAR_SAIDA:-0}" == "1" ]]; then
            printf "  %b\$ %s%b\n" "$COR_LETRA_OP" "$cmd" "$COR_RESET"
            saida="$(adb shell "$cmd" 2>&1)"; rc=$?
            if [[ -n "$saida" ]]; then
                printf '%s\n' "$saida" | tr -d '\r' | head -n 40 | sed 's/^/      /'
            else
                printf "      (sem saída)\n"
            fi
            if (( rc == 0 )); then ok_cnt=$((ok_cnt + 1)); fi
        else
            local pct=$(( idx * 100 / (total > 0 ? total : 1) ))
            tzk_spinner_step "$titulo" "$pct"
            if adb shell "$cmd" >/dev/null 2>&1; then
                ok_cnt=$((ok_cnt + 1))
            fi
        fi
    done
    echo ""
    local fmt
    fmt="$(tr_msg "APPLIED_FMT")"
    # shellcheck disable=SC2059
    printf "  ${fmt}\n" "$titulo" "$total"
    tzk_compat_badge "$ok_cnt" "$total"
    tzk_log "LOTE" "${titulo} (${ok_cnt}/${total} ok)"
}

TZK_CODIGOS_GLOBAIS=(
    "settings put global animator_duration_scale 0.0"
    "settings put global transition_animation_scale 0.0"
    "settings put global window_animation_scale 0.0"
    "setprop debug.egl.hw 1"
    "setprop debug.sf.hw 1"
    "setprop video.accelerate.hw 1"
    "setprop debug.composition.type gpu"
    "setprop debug.performance.tuning 1"
    "setprop hwui.render_dirty_regions false"
    "setprop debug.sf.latch_unsignaled 1"
    "setprop debug.sf.disable_backpressure 1"
    "setprop debug.hwui.use_buffer_age false"
    "setprop debug.hwui.renderer skiagl"
    "setprop debug.gpu.rendering 1"
    "setprop persist.sys.ui.hw 1"
    "setprop persist.sys.purgeable_assets 1"
    "setprop debug.renderengine.backend skiagl"
    "setprop debug.hwui.target_fps 120"
    "setprop debug.sf.high_speed_video_fps 120"
    "settings put system peak_refresh_rate 120.0"
    "settings put system min_refresh_rate 120.0"
    "settings put secure long_press_timeout 250"
    "settings put system pointer_speed 1"
    "cmd package compile -m speed-profile -a"
    "cmd package bg-dexopt-job"
    "settings put secure touch_exploration_enabled 0"
    "settings put system screen_off_timeout 600000"
    "logcat -c"
    "pm trim-caches 999999999M"
    "dumpsys batterystats --reset"
    "cmd game mode performance com.dts.freefireth"
    "cmd game mode performance com.dts.freefiremax"
    "setprop persist.sys.touch_boost 1"
    "setprop debug.sf.vsync_reactor_ignore_present_fences 1"
    "setprop debug.sf.auto_latch_unsignaled 1"
)

rodar_m01_fps_ff() {
    local TZK_MOSTRAR_SAIDA=1
    local cmds=("dumpsys gfxinfo com.dts.freefireth" "dumpsys gfxinfo com.dts.freefiremax" "dumpsys SurfaceFlinger --latency" "dumpsys display | grep -iE 'refreshRate|mCurrentDisplayRect'" "getprop debug.hwui.target_fps" "getprop debug.sf.high_speed_video_fps")
    tzk_run_batch "$(tr_msg "M01")" "${cmds[@]}"
}

rodar_m02_gpu_fps() {
    tzk_aviso_efeito
    local cmds=(
        "setprop debug.egl.hw 1" "setprop debug.sf.hw 1" "setprop video.accelerate.hw 1" "setprop debug.composition.type gpu"
        "setprop debug.performance.tuning 1" "setprop hwui.render_dirty_regions false" "setprop debug.sf.latch_unsignaled 1"
        "setprop debug.sf.disable_backpressure 1" "setprop debug.hwui.use_buffer_age false" "setprop debug.hwui.renderer skiagl"
        "setprop debug.gpu.rendering 1" "setprop persist.sys.ui.hw 1" "setprop persist.sys.purgeable_assets 1"
        "setprop debug.renderengine.backend skiagl" "setprop debug.hwui.target_fps 120" "setprop debug.sf.high_speed_video_fps 120"
        "setprop debug.hwui.profile false" "setprop debug.hwui.show_overdraw false" "setprop debug.hwui.skia_use_perfetto false"
        "setprop debug.hwui.print_profile_swaps false" "setprop debug.hwui.layers_max_cache_bytes 20971520" "setprop debug.hwui.texture_cache_size 72"
        "setprop debug.hwui.layer_cache_size 48" "setprop debug.hwui.path_cache_size 32" "setprop debug.hwui.shape_cache_size 4"
        "setprop debug.hwui.drop_shadow_cache_size 6" "setprop debug.hwui.gradient_cache_size 1" "setprop debug.hwui.fbo_cache_size 16"
        "setprop debug.hwui.pixel_format rgba_8888" "setprop debug.egl.profiler 0" "setprop debug.egl.swapinterval -1"
        "setprop debug.sf.vsync_reactor_ignore_present_fences 1" "setprop debug.sf.showfps 0" "setprop debug.sf.enable_hwc_vds 0"
        "setprop debug.sf.auto_latch_unsignaled 1" "setprop debug.sf.phase_offset_threshold_ns 10000000" "setprop debug.sf.early_phase_offset_ns -1200000"
        "setprop debug.sf.early_gl_phase_offset_ns -3000000" "setprop debug.sf.early_app_phase_offset_ns -1500000" "setprop debug.sf.high_speed_video_processing 1"
        "setprop debug.sf.layer_culling 1" "setprop debug.sf.predict_present_time 1" "setprop debug.sf.disable_passes 0"
        "setprop debug.renderengine.max_texture_size 16384" "setprop persist.sys.force_msaa 1" "setprop debug.egl.force_msaa 1"
        "setprop sys.hwui.smooth_transitions 1" "setprop video.use.hardware 1" "setprop debug.ui.hw 1"
    )
    tzk_run_batch "$(tr_msg "M02")" "${cmds[@]}"
}

rodar_m03_hz_fps() {
    tzk_aviso_efeito
    local cmds=(
        "settings put system peak_refresh_rate 120.0" "settings put system min_refresh_rate 120.0" "setprop debug.hwui.target_fps 120"
        "setprop debug.sf.high_speed_video_fps 120" "service call SurfaceFlinger 1035 i32 120" "setprop debug.egl.max_interval 1"
        "setprop debug.egl.min_interval 1" "setprop debug.sf.frame_rate_multiple_threshold 120" "setprop debug.sf.treat_1080p_as_high_fps 1"
        "setprop persist.sys.refresh_rate 120" "setprop debug.sf.vsync_offset_ns 0"
        "setprop debug.sf.sf_vsync_offset_ns 0" "setprop debug.sf.app_vsync_offset_ns 0" "setprop debug.sf.max_frame_buffer_acquired_buffers 3"
        "setprop debug.sf.enable_gl_backpressure 0" "setprop debug.sf.use_phase_offsets_as_defaults 1" "setprop debug.sf.padding 0"
        "setprop debug.sf.disable_blending 0" "setprop debug.sf.triple_buffer 1" "setprop debug.composition.disable.ui 0"
        "setprop debug.composition.type gpu" "setprop video.accelerate.hw 1" "setprop debug.hwui.renderer skiagl"
        "setprop debug.hwui.use_buffer_age false" "setprop debug.gpu.rendering 1" "setprop persist.sys.ui.hw 1"
        "setprop persist.sys.purgeable_assets 1" "setprop debug.renderengine.backend skiagl" "setprop debug.egl.hw 1"
        "setprop debug.sf.hw 1" "setprop hwui.render_dirty_regions false" "setprop debug.sf.latch_unsignaled 1"
        "setprop debug.sf.disable_backpressure 1" "settings put system display_color_mode 1" "settings put system screen_brightness_mode 0"
        "settings put system screen_brightness 255" "settings put system min_brightness 0" "settings put system auto_brightness_adaptive_brightness 0"
        "settings put global low_power_trigger_level 0" "settings put global forced_refresh_rate 120" "setprop persist.vendor.display.max_refresh_rate 120"
        "setprop persist.vendor.display.min_refresh_rate 120" "setprop vendor.display.max_refresh_rate 120"
        "setprop vendor.display.min_refresh_rate 120" "setprop vendor.display.enable_gpuboost 1" "setprop vendor.display.enable_fps_caching 0"
        "setprop debug.hwui.fps_divisor 1"
    )
    tzk_run_batch "$(tr_msg "M03")" "${cmds[@]}"
}

rodar_m04_massinha_ff() {
    tzk_aviso_efeito
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s — PERFIL GRÁFICO SEM DOWNSCALER%b\n" "$COR_DESTAQUE" "$(tr_msg "M04")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %bMassinha intensa (LOD 4)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %bMassinha equilibrada (LOD 2)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %bMassinha leve (LOD 1)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[4]%b %bRestaurar ajustes ANGLE deste módulo%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  Escolha [0-4]: " c

    local lod_val=""
    case "$c" in
        1) lod_val="forceTextureLodOffset4" ;;
        2) lod_val="forceTextureLodOffset2" ;;
        3) lod_val="forceTextureLodOffset1" ;;
        4)
            local restore_cmds=(
                "settings delete global angle_gl_driver_selection_pkgs"
                "settings delete global angle_gl_driver_selection_values"
                "settings put global angle_gl_driver_all_angle 0"
                "setprop debug.angle.feature_overrides_enabled none"
            )
            tzk_run_batch "$(tr_msg "M04") (restaurar ANGLE)" "${restore_cmds[@]}"
            return 0
            ;;
        0) return 0 ;;
        *) tzk_err_faixa "0-4"; return 1 ;;
    esac

    local cmds=(
        "settings put global angle_gl_driver_selection_pkgs com.dts.freefireth,com.dts.freefiremax"
        "settings put global angle_gl_driver_selection_values angle,angle"
        "settings put global angle_gl_driver_all_angle 0"
        "settings put global show_angle_in_use_dialog_box 0"
        "setprop debug.angle.feature_overrides_enabled ${lod_val}"
        "setprop debug.angle.backend vulkan"
        "setprop debug.angle.validation 0"
        "setprop debug.angle.overlay 0"
    )
    tzk_run_batch "$(tr_msg "M04") (LOD)" "${cmds[@]}"
}
rodar_m05_booster_fps() {
    tzk_aviso_efeito
    local cmds=(
        "settings put global animator_duration_scale 0.0" "settings put global transition_animation_scale 0.0" "settings put global window_animation_scale 0.0"
        "sync" "logcat -c" "dumpsys batterystats --reset" "settings put global power_suppressed_packages_ids 0"
        "settings put global low_power 0" "settings put global stay_on_while_plugged_in 3" "settings put global policy_control null"
        "settings put global heads_up_notifications_enabled 0" 
        "settings put global netstats_enabled 0" "settings put global adaptive_connectivity_enabled 0"
        "settings put global wifi_suspend_optimizations_enabled 0" "settings put global bluetooth_disabled_profiles 0" 
        "settings put global automatic_storage_manager_enabled 0" "settings put global app_auto_restriction_enabled 0" "settings put global forced_app_standby_enabled 0"
        "settings put global dynamic_power_savings_enabled 0" "settings put global show_battery_percent 1"
        "settings put global zen_mode 0" "settings put global emergency_tone 0" "settings put global debug_app \"\""
        "settings put global wait_for_debugger 0" "settings put global strict_mode_visual 0" "settings put global compatibility_mode 1"
        "settings put global backup_enabled 0" "settings put global carrier_apps_handled 1"
        "settings put global development_settings_enabled 1" "settings put global usb_mass_storage_enabled 0" "settings put global wifi_scan_throttle_enabled 0"
        "settings put global ble_scan_always_enabled 0" 
        "settings put global network_recommendations_package \"\"" "settings put global use_open_wifi_package \"\"" "settings put global multi_cb_enabled 0"
        "settings put global restricted_device_state 0" "settings put global system_server_compiler_filter speed" "settings put global system_profiler_enabled 0"
        "setprop persist.sys.stability.mode 1" "setprop persist.sys.crash_count 0" 
    )
    if tzk_confirmar "Também desativar verificação de apps (Play Protect), captive portal e atualização OTA automática? Reduz a segurança e NÃO é restaurado automaticamente."; then
        cmds+=(
            "settings put global package_verifier_enable 0"
            "settings put global verify_apps 0"
            "settings put global captive_portal_detection_enabled 0"
            "settings put global ota_disable_automatic_update 1"
        )
    else
        echo "  [i] Itens de segurança ignorados."
    fi
    tzk_run_batch "$(tr_msg "M05")" "${cmds[@]}"
}

rodar_m06_calibracao_toque() {
    tzk_aviso_efeito
    local cmds=(
        "settings put secure long_press_timeout 250" "settings put system pointer_speed 1" "settings put secure touch_exploration_enabled 0"
        "settings put system touch_sensibility_enabled 1" "settings put system stylus_buttons_enabled 1" "settings put system screen_off_timeout 600000"
        "settings put secure multi_press_timeout 200" "settings put secure accessibility_touch_exploration_enabled 0" "settings put secure accessibility_shortcut_enabled 0"
        "settings put secure show_touches 0" "settings put secure pointer_location 0" "settings put secure screen_brightness_for_vr 255"
        "setprop debug.touch.device 0" "setprop debug.touch.debounce 0" "setprop touch.filter.level 0"
        "setprop touch.device.type touchScreen" "setprop touch.orientationAware 1" "setprop touch.size.calibration geometric"
        "setprop touch.pressure.calibration physical" "setprop touch.distance.calibration none" "setprop touch.coverage.calibration none"
        "setprop touch.orientation.calibration none" "setprop touch.distance.scale 0" "setprop touch.size.scale 0"
        "setprop touch.pressure.scale 0.001" "setprop touch.gesture.smooth 1" "setprop touch.sampling_rate 240"
        "setprop touch.response_boost 1" "setprop touch.latency_reduction 1" "setprop persist.sys.touch_boost 1"
        "setprop vendor.touch.boost 1" "setprop vendor.touch.sample_rate 240" "setprop vendor.touch.lat_reduction 1"
        
        
        "settings put secure double_tap_to_wake 0" "settings put secure lift_to_wake 0" "settings put system select_item_setting 0"
        "settings put system vibrate_input_enabled 0" "settings put system haptic_feedback_enabled 0" "settings put system keyboard_vibration_enabled 0"
        "settings put system sound_effects_enabled 0" "settings put system key_click_sound 0"
    )
    tzk_run_batch "$(tr_msg "M06")" "${cmds[@]}"
}

rodar_m07_resposta_toque() {
    while true; do
        echo ""
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %bAIM RESPONSE — DIAGNÓSTICO DE TOQUE%b\n" "$COR_DESTAQUE" "$COR_RESET"
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b[1]%b %bLer características do touch (X/Y, tela e taxa exposta)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[2]%b %bFOV de referência (1-100)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "  Escolha [0-2]: " aim_op

        case "$aim_op" in
            1)
                tzk_exigir_pareamento_adb || return 1
                local resolution density axes display_info
                resolution="$(tzk_run_cmd_out 'wm size' | tr '\n' ' ')"
                density="$(tzk_run_cmd_out 'wm density' | tr '\n' ' ')"
                axes="$(tzk_run_cmd_out "getevent -lp 2>/dev/null | grep -iE 'name:|ABS_MT_POSITION_X|ABS_MT_POSITION_Y|ABS_X|ABS_Y|ABS_MT_TRACKING_ID' | head -n 24" || true)"
                display_info="$(tzk_run_cmd_out "dumpsys display | grep -iE 'refreshRate|active mode' | head -n 6" || true)"

                echo ""
                printf "  Resolução: %s\n" "${resolution:-N/D}"
                printf "  Densidade: %s\n" "${density:-N/D}"
                printf "  Tela/Hz: %s\n" "${display_info:-N/D}"

                echo "  Eixos e capacidades touch X/Y:"
                printf "%s\n" "${axes:-Dados não expostos pelo Android}"

                echo "  A leitura depende das permissões e do fabricante."
                echo "  Velocidade real do dedo e trajetória diagonal não são"
                echo "  disponibilizadas universalmente pelo ADB."
                ;;
            2)
                read -r -p "  FOV de referência [1-100]: " fov_ref
                if [[ ! "$fov_ref" =~ ^([1-9]|[1-9][0-9]|100)$ ]]; then
                    echo "  [!] Informe um número inteiro entre 1 e 100."
                    continue
                fi

                printf "  FOV de referência selecionado: %s/100\n" "$fov_ref"
                echo "  Valor informativo; não altera o FOV nem a sensibilidade do jogo."
                echo "  Não existe um valor ideal universal calculável apenas"
                echo "  pela resolução ou pelas informações de toque do Android."
                ;;
            0) return 0 ;;
            *) tzk_err_faixa "0-2" ;;
        esac

        echo ""
        read -r -p "  Pressione ENTER para continuar..." _ || return 0
    done
}
rodar_m08_sensibilidade_xy() {
    tzk_aviso_efeito
    read -r -p "Precision (s/n): " resp_precision
    read -r -p "Touch X/Y (s/n): " resp_touch
    local cmds=(
        "setprop debug.gpu.rendering 1" "setprop debug.egl.hw 1" "setprop debug.sf.hw 1" "setprop video.accelerate.hw 1"
        "setprop debug.composition.type gpu" "setprop debug.performance.tuning 1" "setprop debug.hwui.renderer skiagl"
        "setprop debug.renderengine.backend skiagl" "setprop persist.sys.ui.hw 1" "setprop persist.sys.purgeable_assets 1"
        "setprop debug.hwui.target_fps 120" "setprop debug.sf.high_speed_video_fps 120" "setprop debug.hwui.pixel_format rgba_8888"
        "setprop debug.egl.swapinterval -1" "setprop debug.sf.vsync_reactor_ignore_present_fences 1" "setprop debug.sf.auto_latch_unsignaled 1"
        "setprop debug.renderengine.max_texture_size 16384" "setprop persist.sys.force_msaa 1" "setprop debug.egl.force_msaa 1"
        "setprop sys.hwui.smooth_transitions 1" "setprop video.use.hardware 1" "setprop debug.ui.hw 1"
    )
    [[ "$resp_precision" =~ ^[Ss]$ ]] && cmds+=("setprop debug.touch.precision_boost 1" "setprop touch.filter.precision 1" "settings put system pointer_speed 2")
    [[ "$resp_touch" =~ ^[Ss]$ ]] && cmds+=("setprop debug.touch.x_scale 1.2" "setprop debug.touch.y_scale 1.2" "setprop persist.sys.touch.boost_xy 1")
    tzk_run_batch "$(tr_msg "M08")" "${cmds[@]}"
}

rodar_m09_dragsmith_tela() {
    tzk_aviso_efeito
    read -r -p "[500]: " trick_val || return 1
    [[ -z "$trick_val" ]] && trick_val="500"
    if [[ ! "$trick_val" =~ ^[0-9]{1,6}$ ]]; then
        printf "  [!] Valor inválido: use somente dígitos (ex.: 500). Nada foi aplicado.\n"
        return 1
    fi
    local cmds=(
        "setprop debug.hwui.target_fps 120" "setprop debug.sf.high_speed_video_fps 120" "settings put system peak_refresh_rate 120.0"
        "setprop debug.trickfov.scale ${trick_val}" "setprop debug.touch.sensitivity_multiplier ${trick_val}" "setprop touch.fov.adjustment ${trick_val}"
        "setprop persist.sys.touch_boost 1" "setprop debug.hwui.fov_x ${trick_val}" "setprop debug.hwui.fov_y ${trick_val}"
        "setprop persist.sys.fov.x.scale ${trick_val}" "setprop persist.sys.fov.y.scale ${trick_val}" "setprop touch.kpis.fov_x ${trick_val}"
        "setprop touch.kpis.fov_y ${trick_val}" "setprop debug.renderengine.fov_x ${trick_val}" "setprop debug.renderengine.fov_y ${trick_val}"
        "settings put system pointer_speed 1"
        "setprop debug.sf.vsync_reactor_ignore_present_fences 1"
    )
    tzk_run_batch "$(tr_msg "M09")" "${cmds[@]}"
}

rodar_m10_toque_240hz() {
    local TZK_MOSTRAR_SAIDA=1
    tzk_aviso_efeito
    local cmds=("getevent -p | head -n 30" "dumpsys input | head -n 25" "setprop touch.sampling_rate 240" "setprop vendor.touch.sample_rate 240" "setprop touch.response_boost 1" "setprop touch.latency_reduction 1" "setprop persist.sys.touch_boost 1")
    tzk_run_batch "$(tr_msg "M10")" "${cmds[@]}"
}

rodar_m11_configurar_retinal() {
    tzk_exigir_pareamento_adb || return 1

    local ativar=""
    local fov=""
    local eixo_x=""
    local eixo_y=""
    local hz=""
    local dns=""
    local resolucao=""
    local densidade=""
    local refresh=""
    local touch_axes=""
    local input_info=""
    local modelo=""
    local profile=""
    local temp=""
    local refresh120="NAO_CONFIRMADO"

    echo ""
    linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
    printf "  %bCONFIGURAR RETINAL%b
" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"

    read -r -p "  Deseja ativar Retinal? [s/N]: " ativar
    [[ "$ativar" =~ ^[Ss]$ ]] || {
        echo "  [i] Operação cancelada."
        return 0
    }

    read -r -p "  Digite o valor do AimFOV [1-100]: " fov

    if [[ ! "$fov" =~ ^[0-9]{1,3}$ ]] ||
       (( 10#$fov < 1 || 10#$fov > 100 )); then
        echo "  [ERRO] AimFOV deve estar entre 1 e 100."
        return 1
    fi

    read -r -p "  Digite o valor de X: " eixo_x
    read -r -p "  Digite o valor de Y: " eixo_y

    for valor in "$eixo_x" "$eixo_y"; do
        if [[ ! "$valor" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then
            echo "  [ERRO] X e Y devem ser valores numéricos."
            return 1
        fi
    done

    read -r -p "  Velocidade da tela a 120Hz? [s/N]: " hz
    read -r -p "  Deseja injetar precision via DNS? [s/N]: " dns

    echo ""
    echo "  [1/3] Lendo informações públicas do dispositivo..."

    modelo="$(tzk_run_cmd_out 'getprop ro.product.model' || true)"
    resolucao="$(tzk_run_cmd_out 'wm size' || true)"
    densidade="$(tzk_run_cmd_out 'wm density' || true)"
    refresh="$(tzk_run_cmd_out 'dumpsys display | grep -iE "refreshRate|refresh rate|supportedModes|activeMode" | head -n 20' || true)"
    touch_axes="$(tzk_run_cmd_out 'getevent -lp 2>/dev/null | grep -iE "ABS_MT_POSITION_X|ABS_MT_POSITION_Y|ABS_X|ABS_Y" | head -n 20' || true)"
    input_info="$(tzk_run_cmd_out 'dumpsys input | grep -iE "device name|touch|sources" | head -n 12' || true)"

    echo "  [2/3] Analisando características disponíveis..."

    if printf '%s
' "$refresh" |
       grep -Eqi '(^|[^0-9])(119([.][0-9]+)?|120([.][0-9]+)?)([^0-9]|$)'; then
        refresh120="SIM"
    fi

    local largura=""
    local altura=""
    local dpi=""

    largura="$(printf '%s
' "$resolucao" |
        grep -oE '[0-9]{3,5}x[0-9]{3,5}' |
        tail -n 1 | cut -d x -f 1 || true)"

    altura="$(printf '%s
' "$resolucao" |
        grep -oE '[0-9]{3,5}x[0-9]{3,5}' |
        tail -n 1 | cut -d x -f 2 || true)"

    dpi="$(printf '%s
' "$densidade" |
        grep -oE '[0-9]{2,4}' | tail -n 1 || true)"

    echo ""
    echo "  ===== ANÁLISE RETINAL ====="
    printf "  Modelo: %s
" "${modelo:-indisponível}"
    printf "  Resolução: %s
" "${largura:-?}x${altura:-?}"
    printf "  Densidade: %s DPI
" "${dpi:-indisponível}"

    if [[ -n "$touch_axes" || -n "$input_info" ]]; then
        echo "  Touchscreen: informações disponíveis"
    else
        echo "  Touchscreen: leitura limitada pelo Android"
    fi

    if [[ "$refresh120" == "SIM" ]]; then
        echo "  120Hz: modo encontrado nas informações do sistema"
    else
        echo "  120Hz: não confirmado pelas informações disponíveis"
    fi

    echo ""
    echo "  ===== RECOMENDAÇÕES ====="

    if [[ -n "$largura" && -n "$altura" && -n "$dpi" ]]; then
        echo "  Tela: leitura de resolução e densidade concluída."
    else
        echo "  Tela: dados incompletos; preservar configurações originais."
    fi

    if [[ -n "$touch_axes" ]]; then
        echo "  Entrada: eixos de toque encontrados."
    else
        echo "  Entrada: não foi possível confirmar os eixos."
    fi

    if [[ "$hz" =~ ^[Ss]$ ]]; then
        if [[ "$refresh120" == "SIM" ]]; then
            echo "  Perfil de tela: 120Hz identificado."
        else
            echo "  Perfil de tela: 120Hz solicitado, mas não confirmado."
        fi
    else
        echo "  Perfil de tela: frequência original preservada."
    fi

    if [[ "$dns" =~ ^[Ss]$ ]]; then
        echo "  DNS: não controla precisão física do touchscreen."
        echo "  Nenhuma injeção ou alteração de DNS será executada."
    else
        echo "  DNS: sem alterações."
    fi

    echo ""
    echo "  Análise concluída. FOV e X/Y são referências informativas."
    echo "  Nenhum valor será injetado na mira ou no jogo."

    echo ""
    echo "  [3/3] Salvando perfil local..."

    umask 077
    profile="${TZK_HOME}/retinal_profile.tsv"
    temp="${profile}.tmp.$$"

    if ! {
        printf 'campo	valor
'
        printf 'data	%s
' "$(date '+%Y-%m-%d %H:%M:%S')"
        printf 'modelo	%s
' "${modelo:-indisponível}"
        printf 'resolucao	%s
' "${largura:-?}x${altura:-?}"
        printf 'densidade_dpi	%s
' "${dpi:-indisponível}"
        printf 'aimfov_referencia	%s
' "$fov"
        printf 'x_referencia	%s
' "$eixo_x"
        printf 'y_referencia	%s
' "$eixo_y"
        printf '120hz_solicitado	%s
' "$([[ "$hz" =~ ^[Ss]$ ]] && echo sim || echo nao)"
        printf '120hz_identificado	%s
' "$refresh120"
        printf 'dns_solicitado	%s
' "$([[ "$dns" =~ ^[Ss]$ ]] && echo sim || echo nao)"
        printf 'touch_axes_detectados	%s
' "$([[ -n "$touch_axes" ]] && echo sim || echo nao)"
    } > "$temp"; then
        rm -f "$temp"
        echo "  [ERRO] Não foi possível gravar o perfil."
        return 1
    fi

    chmod 600 "$temp"
    mv -f "$temp" "$profile"

    echo "  Perfil salvo em: $profile"
    echo "  [OK] Retinal configurado."
}

rodar_m12_tela_x86() {
    local raw_size raw_dens nat_res nat_w nat_h nat_dpi
    raw_size="$(tzk_run_cmd_out "wm size")"
    raw_dens="$(tzk_run_cmd_out "wm density")"

    nat_res="$(printf "%s\n" "$raw_size" | awk -F': ' '/Physical size/{print $2}' | tail -n 1)"
    [[ -z "$nat_res" ]] && nat_res="$(printf "%s\n" "$raw_size" | awk -F': ' '{print $2}' | tail -n 1)"
    if [[ -z "$nat_res" ]]; then
        printf "  [!] Não foi possível ler a resolução nativa (wm size). Nada foi alterado.\n"
        return 1
    fi

    nat_w="${nat_res%x*}"
    nat_h="${nat_res#*x}"
    if [[ ! "$nat_w" =~ ^[0-9]+$ || ! "$nat_h" =~ ^[0-9]+$ ]]; then
        printf "  [!] Resolução nativa inválida (%s). Nada foi alterado.\n" "$nat_res"
        return 1
    fi

    nat_dpi="$(printf "%s\n" "$raw_dens" | awk -F': ' '/Physical density/{print $2}' | tail -n 1)"
    [[ -z "$nat_dpi" ]] && nat_dpi="$(printf "%s\n" "$raw_dens" | awk -F': ' '{print $2}' | tail -n 1)"
    if [[ ! "$nat_dpi" =~ ^[0-9]+$ ]]; then
        printf "  [!] DPI nativo não lido (wm density). Nada foi alterado.\n"
        return 1
    fi

    local scales=(0.90 0.80 0.72 0.65 0.56)
    local labels=("Alta Nitidez" "Equilíbrio FPS" "Competitivo" "Alto Desempenho" "Ultra Leve")
    local sug_res=()
    local sug_dpi=()
    local i

    for i in 0 1 2 3 4; do
        local sc="${scales[$i]}"
        local rw rh rd
        rw="$(awk -v w="$nat_w" -v s="$sc" 'BEGIN { v=int((w*s)/2)*2; if(v<360) v=360; print v }')"
        rh="$(awk -v h="$nat_h" -v s="$sc" 'BEGIN { v=int((h*s)/2)*2; if(v<640) v=640; print v }')"
        rd="$(awk -v d="$nat_dpi" -v s="$sc" 'BEGIN { v=int(d*s); if(v<180) v=180; print v }')"
        sug_res+=("${rw}x${rh}")
        sug_dpi+=("${rd}")
    done

    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bLEITURA DO DISPOSITIVO + TOP 5 RESOLUÇÕES%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bAparelho: %s | Nativa: %s | DPI Base: %s%b\n" "$COR_LETRA_OP" "$TZK_MODELO" "$nat_res" "$nat_dpi" "$COR_RESET"
    for i in 0 1 2 3 4; do
        printf "  %b[%d]%b %b%-11s (%-16s | DPI %s)%b\n" "$COR_DESTAQUE" "$((i + 1))" "$COR_RESET" "$COR_LETRA_OP" "${sug_res[$i]}" "${labels[$i]}" "${sug_dpi[$i]}" "$COR_RESET"
    done
    printf "  %b[6]%b %bRestaurar resolução e DPI nativos (%s / %s dpi)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$nat_res" "$nat_dpi" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  Escolha a resolução [0-6]: " r_op

    case "$r_op" in
        1|2|3|4|5)
            local idx=$((r_op - 1))
            local chosen_res="${sug_res[$idx]}"
            local chosen_dpi="${sug_dpi[$idx]}"
            local cmds=(
                "wm size ${chosen_res}"
                "wm density ${chosen_dpi}"
                "setprop debug.hwui.renderer skiagl"
                "setprop debug.sf.latch_unsignaled 1"
            )
            tzk_run_batch "Resolução ${chosen_res} (${labels[$idx]})" "${cmds[@]}"
            ;;
        6)
            local rst_cmds=("wm size reset" "wm density reset")
            tzk_run_batch "Restaurar Resolução Nativa (${nat_res})" "${rst_cmds[@]}"
            ;;
        0) return 0 ;;
        *) tzk_err_faixa "0-6" ;;
    esac
}

rodar_m13_segredinho_bbs() {
    local TZK_MOSTRAR_SAIDA=1
    local cmds=(
        "dumpsys display | head -n 20" "dumpsys SurfaceFlinger --latency" "dumpsys SurfaceFlinger --displays"
        "dumpsys gfxinfo com.dts.freefireth" "dumpsys gfxinfo com.dts.freefiremax" "dumpsys input | head -n 20"
        "getevent -p | head -n 20" "cat /proc/meminfo | head -n 10" "cat /proc/pressure/memory 2>/dev/null || true"
        "getprop ro.hardware.vulkan" "getprop ro.hardware.egl" "getprop debug.hwui.renderer" "getprop ro.soc.model"
    )
    tzk_run_batch "$(tr_msg "M13")" "${cmds[@]}"
}

rodar_m14_controle_ram() {
    tzk_aviso_efeito
    local cmds=(
        "pm trim-caches 999999M" "settings put global low_ram_prop_override 0" 
        "setprop persist.sys.max_cached_processes 64" "setprop persist.sys.dalvik.vm.lib.2 libart.so"
        "setprop dalvik.vm.heapgrowthlimit 512m" "setprop dalvik.vm.heapsize 768m" "setprop dalvik.vm.usejit 1"
        "setprop dalvik.vm.usejitprofiles 1" "setprop persist.sys.purgeable_assets 1"
    )
    tzk_run_batch "$(tr_msg "M14")" "${cmds[@]}"
}

rodar_m15_status_adb() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bPAREAMENTO AUTOMÁTICO ADB%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %bParear dispositivo automático%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %bLer dispositivo + (já pareado)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %bVer status completo do ADB e do aparelho%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  Escolha [0-3]: " a_op

    case "$a_op" in
        1)
            tzk_parear_e_ler_adb
            ;;
        2)
            tzk_exigir_pareamento_adb || return 1
            tzk_leitura_silenciosa_pos_pareio
            printf "  \033[38;5;48m[✓]\033[0m Leitura silenciosa concluída (%s | %s) e lixo limpo.\n" "$TZK_MODELO" "${TZK_DEV_RES:-nativa}"
            ;;
        3)
            tzk_exigir_pareamento_adb || return 1
            local TZK_MOSTRAR_SAIDA=1
            local cmds=("getprop ro.build.version.sdk" "getprop ro.build.version.release" "getprop ro.product.model" "settings get global adb_enabled" "id" "whoami")
            tzk_run_batch "$(tr_msg "M15")" "${cmds[@]}"
            ;;
        0) return 0 ;;
        *) tzk_err_faixa "0-3" ;;
    esac
}

rodar_m16_dados_aparelho() {
    local TZK_MOSTRAR_SAIDA=1
    local cmds=("getprop ro.product.manufacturer" "getprop ro.product.model" "getprop ro.build.version.release" "getprop ro.build.version.sdk" "getprop ro.hardware" "getprop ro.soc.model" "uname -m" "awk '/MemTotal/{print \$2}' /proc/meminfo" "wm size" "wm density" "df -h /data | tail -n 1")
    tzk_run_batch "$(tr_msg "M16")" "${cmds[@]}"
}

rodar_m17_rede_ip() {
    local TZK_MOSTRAR_SAIDA=1
    local cmds=(
        "ip -o -4 addr show 2>/dev/null || true" "ip route show 2>/dev/null || true"
        "settings put global airplane_mode_on 0" "settings put global mobile_data 1" "settings put global data_roaming 0"
        "setprop net.tcp.buffersize.default 4096,87380,704128,4096,16384,110208"
        "setprop net.tcp.buffersize.wifi 524288,1048576,2097152,262144,524288,1048576"
        "setprop net.tcp.buffersize.lte 524288,1048576,2097152,262144,524288,1048576"
        "settings put global ble_scan_always_enabled 0" "settings put global wifi_max_dhcp_retry_count 1"
    )
    tzk_run_batch "$(tr_msg "M17")" "${cmds[@]}"
}

rodar_m18_diagnostico_jogo() {
    local TZK_MOSTRAR_SAIDA=1
    local cmds=(
        "pm path com.dts.freefireth 2>/dev/null || true" "pm path com.dts.freefiremax 2>/dev/null || true"
        "pidof com.dts.freefireth 2>/dev/null || true" "pidof com.dts.freefiremax 2>/dev/null || true"
        "dumpsys meminfo com.dts.freefireth | head -n 12" "dumpsys meminfo com.dts.freefiremax | head -n 12"
        "cmd game mode performance com.dts.freefireth" "cmd game mode performance com.dts.freefiremax"
        "am set-standby-bucket com.dts.freefireth active" "am set-standby-bucket com.dts.freefiremax active"
        "cmd deviceidle whitelist +com.dts.freefireth" "cmd deviceidle whitelist +com.dts.freefiremax"
        "cmd package compile -m speed-profile -a" "cmd package bg-dexopt-job"
        "settings put global background_process_limit 2" "setprop persist.sys.max_cached_processes 2"
    )
    tzk_run_batch "$(tr_msg "M18")" "${cmds[@]}"
}

rodar_m19_limpar_bugreport_logs() {
    local cmds=(
        "logcat -b all -c"
        "dumpsys batterystats --reset"
        "dumpsys gfxinfo com.dts.freefireth reset"
        "dumpsys gfxinfo com.dts.freefiremax reset"
        "dumpsys procstats --clear"
        "dumpsys usagestats --clear 2>/dev/null || true"
        "cmd dropbox --print 2>/dev/null | head -n 5 || true"
        "rm -rf /data/user_de/0/com.android.shell/files/bugreports/* 2>/dev/null || true"
        "rm -rf /bugreports/* /sdcard/bugreports/* /sdcard/Bugreports/* 2>/dev/null || true"
        "rm -rf /data/system/dropbox/* /data/tombstones/* /data/anr/* 2>/dev/null || true"
        "rm -rf /sdcard/Android/data/com.dts.freefireth/cache/* /sdcard/Android/data/com.dts.freefiremax/cache/* 2>/dev/null || true"
        "rm -rf /sdcard/Download/*.tmp /sdcard/Download/*.log /sdcard/temp/* /sdcard/tmp/* /data/local/tmp/* 2>/dev/null || true"
        "pm trim-caches 999999999M"
        "sync"
    )
    echo ""
    printf "  %b[!] Ação DESTRUTIVA e não reversível.%b\n" "$COR_DESTAQUE" "$COR_RESET"
    printf "  %bApaga bugreports, dropbox/ANR/tombstones (quando o sistema permitir), caches dos jogos,%b\n" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b/sdcard/Download/*.log e *.tmp, /sdcard/temp, /sdcard/tmp, /data/local/tmp e logs locais do TZK.%b\n" "$COR_LETRA_OP" "$COR_RESET"
    tzk_confirmar "Confirmar a limpeza?" || { echo "  [i] Limpeza cancelada. Nada foi apagado."; return 0; }
    rm -rf "${TZK_LOG_DIR}"/*.log "${TZK_LOG_DIR}"/*.old 2>/dev/null || true
    tzk_run_batch "$(tr_msg "M19")" "${cmds[@]}"
}

menu_idiomas_interativo() {
    while true; do
        echo ""
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b%s%b — %s: %b%s%b\n" "$COR_DESTAQUE" "$(tr_msg "LANG_TITLE")" "$COR_RESET" "$(tr_msg "LANG_ACTIVE")" "$COR_DESTAQUE" "$TZK_LANG" "$COR_RESET"
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b[1]%b %bPortuguês Brasileiro (pt-BR)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[2]%b %bEnglish (en-US)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[3]%b %bEspañol (es-ES)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[4]%b %bAdicionar / Ativar novo idioma (.lang)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "> " l_op || break
        case "$l_op" in
            1) TZK_LANG="pt-BR"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG" ;;
            2) TZK_LANG="en-US"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG" ;;
            3) TZK_LANG="es-ES"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG" ;;
            4)
                read -r -p "Código do idioma (ex: fr-FR): " novo_cod
                novo_cod="$(printf "%s" "$novo_cod" | tr -cd 'A-Za-z0-9_-')"
                [[ -z "$novo_cod" ]] && continue
                read -r -p "Título do painel nesse idioma: " novo_tit
                read -r -p "Prompt do menu nesse idioma: " novo_prm
                cat > "${TZK_LANG_DIR}/${novo_cod}.lang" <<EOF
TITLE_MAIN=${novo_tit:-TZK ADB}
PROMPT_MENU=${novo_prm:-> }
EOF
                carregar_idioma_custom "$novo_cod"
                TZK_LANG="$novo_cod"
                salvar_preferencias
                printf "$(tr_msg "LANG_ADD_OK")\n" "$TZK_LANG"
                ;;
            0) break ;;
            *) tzk_err_faixa "0-4" ;;
        esac
    done
}

menu_personalizacao_interativo() {
    tzk_verificar_dono_personalizacao || return 1

    local draft_modo="$TZK_TEMA_MODO"
    local draft_accent="$TZK_ACCENT_ID"
    local draft_borda="$TZK_BORDA_ESTILO"
    local draft_largura="$TZK_LARGURA_PAINEL"
    local draft_sub="$TZK_MOSTRAR_SUBTITULO"
    local draft_clear="$TZK_LIMPAR_TELA"
    local draft_compat="$TZK_MOSTRAR_COMPAT"

    while true; do
        local prev_num="\033[38;5;141m" prev_txt="\033[38;5;183m"
        case "$draft_accent" in
            violet)   prev_num="\033[38;5;141m"; prev_txt="\033[38;5;183m" ;;
            lavender) prev_num="\033[38;5;183m"; prev_txt="\033[38;5;225m" ;;
            orchid)   prev_num="\033[38;5;177m"; prev_txt="\033[38;5;219m" ;;
            plum)     prev_num="\033[38;5;135m"; prev_txt="\033[38;5;177m" ;;
            iris)     prev_num="\033[38;5;105m"; prev_txt="\033[38;5;147m" ;;
            amethyst) prev_num="\033[38;5;171m"; prev_txt="\033[38;5;183m" ;;
        esac

        echo ""
        linha_borda "$draft_borda" "$draft_largura"
        printf "  %bPREVIEW CLEAN (%s • %s • %s)%b\n" "$prev_num" "$draft_accent" "$draft_borda" "$draft_largura" "$COR_RESET"
        printf "  %b[01]%b %b%s%b   %b[19]%b %b%s%b\n" "$prev_num" "$COR_RESET" "$prev_txt" "$(tr_msg "M01")" "$COR_RESET" "$prev_num" "$COR_RESET" "$prev_txt" "$(tr_msg "M19")" "$COR_RESET"
        linha_borda "$draft_borda" "$draft_largura"
        printf "  %b%s%b\n" "$COR_DESTAQUE" "$(tr_msg "CUST_TITLE")" "$COR_RESET"
        printf "  %b[1]%b %bTom de Roxo: violet / lavender / orchid / plum / iris / amethyst (atual: %s)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_accent" "$COR_RESET"
        printf "  %b[2]%b %bBorda Clean: rounded / double / heavy / ascii (atual: %s)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_borda" "$COR_RESET"
        printf "  %b[3]%b %bLargura do Painel [56-78] (atual: %s)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_largura" "$COR_RESET"
        printf "  %b[4]%b %bSubtítulo & Status [1/0] (atual: %s)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_sub" "$COR_RESET"
        printf "  %b[5]%b %bIdioma (atual: %s)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$TZK_LANG" "$COR_RESET"
        printf "  %b[6]%b %bRedefinir meu PIN pessoal%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[7]%b %bAPLICAR E SALVAR%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[8]%b %bRESTAURAR PADRÃO CLEAN%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "> " p_op || break
        case "$p_op" in
            1)
                read -r -p "Tom (violet/lavender/orchid/plum/iris/amethyst): " c_in
                case "$c_in" in
                    violet|lavender|orchid|plum|iris|amethyst) draft_accent="$c_in" ;;
                    *) tzk_err_opcao ;;
                esac
                ;;
            2)
                read -r -p "Borda (rounded/double/heavy/ascii): " b_in
                case "$b_in" in
                    rounded|double|heavy|ascii) draft_borda="$b_in" ;;
                    *) tzk_err_opcao ;;
                esac
                ;;
            3)
                read -r -p "Largura [56-78]: " w_in
                if [[ "$w_in" =~ ^[0-9]+$ ]] && (( 10#$w_in >= 56 && 10#$w_in <= 78 )); then
                    draft_largura="$w_in"
                else
                    tzk_err_faixa "56-78"
                fi
                ;;
            4) [[ "$draft_sub" == "1" ]] && draft_sub="0" || draft_sub="1" ;;
            5) menu_idiomas_interativo ;;
            6)
                read -r -s -p "Novo PIN pessoal: " novo_pin
                echo ""
                if [[ -n "$novo_pin" ]]; then
                    local hash_novo=""
                    hash_novo="$(tzk_sha256 "$novo_pin")" || hash_novo=""
                    if [[ -n "$hash_novo" ]]; then
                        printf '%s\n' "$hash_novo" > "$TZK_OWNER_PIN_FILE"
                        printf "  \033[38;5;48m[✓] PIN atualizado.\033[0m\n"
                    else
                        printf "  \033[38;5;196m[!] Nenhuma ferramenta SHA-256 disponível. PIN mantido.\033[0m\n"
                    fi
                else
                    printf "  \033[38;5;196m[!] PIN vazio não permitido. PIN mantido.\033[0m\n"
                fi
                ;;
            7)
                TZK_TEMA_MODO="$draft_modo"
                TZK_ACCENT_ID="$draft_accent"
                TZK_BORDA_ESTILO="$draft_borda"
                TZK_LARGURA_PAINEL="$draft_largura"
                TZK_MOSTRAR_SUBTITULO="$draft_sub"
                TZK_LIMPAR_TELA="$draft_clear"
                TZK_MOSTRAR_COMPAT="$draft_compat"
                aplicar_paleta_visual
                salvar_preferencias
                printf "$(tr_msg "CUST_APPLIED")\n" "$TZK_CONF_FILE"
                ;;
            8)
                TZK_TEMA_MODO="dark"
                TZK_ACCENT_ID="violet"
                TZK_BORDA_ESTILO="rounded"
                TZK_LARGURA_PAINEL="66"
                TZK_MOSTRAR_SUBTITULO="1"
                TZK_LIMPAR_TELA="1"
                TZK_MOSTRAR_COMPAT="1"
                draft_modo="dark"; draft_accent="violet"; draft_borda="rounded"; draft_largura="66"; draft_sub="1"; draft_clear="1"; draft_compat="1"
                aplicar_paleta_visual
                salvar_preferencias
                tr_msg "CUST_RESET"; echo ""
                ;;
            0) break ;;
            *) tzk_err_faixa "0-8" ;;
        esac
    done
}


# ==============================================================================
# HEADTRICK — diagnóstico externo e ajustes reversíveis de interface
# Observação: não altera a mira, não injeta código no jogo e não promete FPS/toque
# que o hardware ou o firmware não ofereçam. Valores anteriores são preservados.
# ==============================================================================
TZK_HEADTRICK_STATE="${TZK_BACKUP_DIR}/headtrick_settings.tsv"
TZK_HEADTRICK_LOG="${TZK_LOG_DIR}/headtrick.log"

tzk_headtrick_log() {
    printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2" >> "$TZK_HEADTRICK_LOG" 2>/dev/null || true
}

tzk_headtrick_ler() {
    local ns="$1" key="$2" value
    value="$(tzk_run_cmd_out "settings get ${ns} ${key}" 2>/dev/null | tr -d '\r')"
    [[ -z "$value" ]] && value="null"
    printf '%s' "$value"
}

tzk_headtrick_diagnostico() {
    local fps=""
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bHEADTRICK — DIAGNÓSTICO DO DISPOSITIVO%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  Modelo:       %s\n" "$(tzk_run_cmd_out 'getprop ro.product.model' || echo N/D)"
    printf "  Android:      %s (SDK %s)\n" "$(tzk_run_cmd_out 'getprop ro.build.version.release' || echo N/D)" "$(tzk_run_cmd_out 'getprop ro.build.version.sdk' || echo N/D)"
    printf "  Resolução:    %s\n" "$(tzk_run_cmd_out 'wm size' | tail -n 1)"
    printf "  Densidade:    %s\n" "$(tzk_run_cmd_out 'wm density' | tail -n 1)"
    printf "  Tela/FPS:     %s\n" "$(tzk_run_cmd_out 'dumpsys display | grep -iE "active mode|refresh rate|fps" | head -n 3' | tr '\n' ' ')"
    printf "  Toque/Input:  %s\n" "$(tzk_run_cmd_out 'dumpsys input | grep -iE "device name|touch|sources" | head -n 4' | tr '\n' ' ')"
    printf "  Long press:   %s ms\n" "$(tzk_headtrick_ler secure long_press_timeout)"
    printf "  Animação:     janela=%s transição=%s animador=%s\n" \
        "$(tzk_headtrick_ler global window_animation_scale)" \
        "$(tzk_headtrick_ler global transition_animation_scale)" \
        "$(tzk_headtrick_ler global animator_duration_scale)"
    echo ""
    echo "  Nota: o Android não oferece um comando ADB universal para aumentar a"
    echo "  taxa física de amostragem do touchscreen. O painel apenas informa o que"
    echo "  o sistema expõe; propriedades touch.* arbitrárias não são calibração real."
    tzk_headtrick_log "DIAGNOSTICO" "Leitura de display/input concluída."
}

tzk_headtrick_salvar_estado() {
    local ns key value
    : > "$TZK_HEADTRICK_STATE" || return 1
    while IFS='|' read -r ns key; do
        value="$(tzk_headtrick_ler "$ns" "$key")"
        printf '%s|%s|%s\n' "$ns" "$key" "$value" >> "$TZK_HEADTRICK_STATE"
    done <<'EOF'
secure|long_press_timeout
global|window_animation_scale
global|transition_animation_scale
global|animator_duration_scale
EOF
    chmod 600 "$TZK_HEADTRICK_STATE" 2>/dev/null || true
}

tzk_headtrick_aplicar() {
    tzk_exigir_pareamento_adb || return 1
    if [[ -s "$TZK_HEADTRICK_STATE" ]]; then
        if ! tzk_confirmar "Já existe um estado salvo. Sobrescrever o backup original?"; then
            echo "  [i] Operação cancelada; backup preservado."
            return 0
        fi
    fi
    tzk_headtrick_salvar_estado || {
        echo "  [!] Não foi possível salvar os valores atuais. Nada foi alterado."
        return 1
    }

    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bHEADTRICK — PERFIL CONSERVADOR%b\n" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    echo "  O perfil reduz animações do sistema e ajusta o tempo de pressão longa."
    echo "  Não força rotação, DPI, frequência do painel nem parâmetros de mira."
    tzk_confirmar "Aplicar os ajustes reversíveis agora?" || {
        echo "  [i] Cancelado. O backup foi mantido para referência."
        return 0
    }

    TZK_HEADTRICK_APPLIED=0
    local ok=0 total=4
    tzk_run_cmd_checked "settings put secure long_press_timeout 350" && ((ok+=1))
    tzk_run_cmd_checked "settings put global window_animation_scale 0.5" && ((ok+=1))
    tzk_run_cmd_checked "settings put global transition_animation_scale 0.5" && ((ok+=1))
    tzk_run_cmd_checked "settings put global animator_duration_scale 0.5" && ((ok+=1))
    tzk_compat_badge "$ok" "$total"
    if (( ok == total )); then TZK_HEADTRICK_APPLIED=1; fi
    tzk_headtrick_log "APLICADO" "Ajustes suportados enviados; $ok/$total comandos aceitos."
    echo "  [i] Resultado visual e resposta variam conforme Android e fabricante."
}

tzk_headtrick_restaurar() {
    tzk_exigir_pareamento_adb || return 1
    if [[ ! -s "$TZK_HEADTRICK_STATE" ]]; then
        echo "  [!] Backup HEADTRICK não encontrado. Aplique o perfil primeiro."
        return 1
    fi
    tzk_confirmar "Restaurar exatamente os valores registrados antes da aplicação?" || return 0

    local ns key value ok=0 total=0
    while IFS='|' read -r ns key value; do
        [[ -z "$ns" || -z "$key" ]] && continue
        ((total+=1))
        if [[ "$value" == "null" || -z "$value" ]]; then
            # null significa que a chave não tinha valor definido antes.
            tzk_run_cmd_checked "settings delete ${ns} ${key}" && ((ok+=1))
        else
            tzk_run_cmd_checked "settings put ${ns} ${key} ${value}" && ((ok+=1))
        fi
    done < "$TZK_HEADTRICK_STATE"
    tzk_compat_badge "$ok" "$total"
    tzk_headtrick_log "RESTAURADO" "$ok/$total valores restaurados."
    if (( total > 0 && ok == total )); then tzk_notificacao_desligar; fi
}


# Toda chamada externa de notificacao tem limite de tempo.
tzk_notif_chamar() {
    command -v timeout >/dev/null 2>&1 || return 125
    timeout -k 2 "${TZK_NOTIF_TIMEOUT:-10}" "$@" </dev/null
}

# Status off; remove a notificacao somente se alguma foi enviada antes.
tzk_notificacao_desligar() {
    TZK_HEADTRICK_STATUS="off"
    [[ -f "${TZK_HOME}/notificacao.enviada" ]] || return 0
    if tzk_notif_chamar termux-notification-remove 27427 >/dev/null 2>&1; then
        rm -f "${TZK_HOME}/notificacao.enviada"
    else
        echo "[INFO] Nao foi possivel remover a notificacao anterior."
    fi
}

tzk_notificacao_configurar() {
    local escolha="" saida="" rc=1

    echo ""
    echo "=========================================="
    echo " TZK ADB - NOTIFICACOES"
    echo "=========================================="
    echo "Permitir notificacoes do Headtrick?"
    echo ""
    echo "[1] Sim"
    echo "[2] Nao"
    read -r -p "Selecione: " escolha || return 0

    case "$escolha" in
        1)
            echo "[INFO] Abrindo configuracoes de notificacoes..."

            if command -v am >/dev/null 2>&1; then
                tzk_notif_chamar am start \
                    -a android.settings.APP_NOTIFICATION_SETTINGS \
                    --es android.provider.extra.APP_PACKAGE com.termux.api \
                    >/dev/null 2>&1 ||
                tzk_notif_chamar am start \
                    -a android.settings.APPLICATION_DETAILS_SETTINGS \
                    -d package:com.termux.api \
                    >/dev/null 2>&1 ||
                tzk_notif_chamar am start \
                    -a android.settings.APPLICATION_DETAILS_SETTINGS \
                    -d package:com.termux \
                    >/dev/null 2>&1 || true
            fi

            echo "[INFO] Habilite as notificacoes e volte ao Termux."
            echo "[INFO] Se a tela aberta nao for do Termux:API, o app pode nao estar instalado."
            read -r -p "Pressione ENTER depois de voltar..." _ || return 0

            TZK_HEADTRICK_STATUS="off"
            if ! command -v termux-notification >/dev/null 2>&1; then
                echo "[ERRO] Comando ausente. Execute: pkg install termux-api"
                return 1
            fi

            rc=0
            saida="$(tzk_notif_chamar termux-notification \
                --id 27427 \
                --title "TZK ADB" \
                --content "headtrick: on" \
                --ongoing 2>&1)" || rc=$?
            [[ "$saida" == *API_ERROR* ]] && (( rc == 0 )) && rc=1

            if (( rc != 0 )); then
                if (( rc == 124 || rc == 137 )); then
                    echo "[ERRO] Termux:API nao respondeu (app ausente, incompativel ou bloqueado)."
                else
                    echo "[ERRO] Falha ao enviar notificacao (codigo $rc)."
                    [[ -n "$saida" ]] && printf '%s\n' "$saida"
                fi
                echo "  Instale o app Termux:API pela MESMA origem do Termux (F-Droid ou GitHub)"
                echo "  e permita as notificacoes em Ajustes > Apps > Termux:API."
                return 1
            fi

            : > "${TZK_HOME}/notificacao.enviada"
            # O Android pode descartar em silencio: so vale "on" se ela apareceu.
            read -r -p "A notificacao apareceu na barra? [s/N]: " escolha || escolha=""
            case "$escolha" in
                s|S|sim|SIM)
                    TZK_HEADTRICK_STATUS="on"
                    echo "[OK] Notificacao enviada."
                    ;;
                *)
                    tzk_notificacao_desligar
                    echo "[INFO] Status off. Verifique a permissao de notificacoes do Termux:API."
                    return 1
                    ;;
            esac
            ;;
        2)
            tzk_notificacao_desligar
            echo "[INFO] Notificacoes desativadas."
            ;;
        *)
            echo "[INFO] Opcao invalida."
            ;;
    esac
}

tzk_touch_a_hz() {
    local info rate
    info="$(tzk_run_cmd_out 'dumpsys input' 2>/dev/null || true)"

    rate="$(printf '%s\n' "$info" |
        grep -iE 'sampling.?rate|sample.?rate|touch.*hz' |
        grep -ioE '[0-9]+([.][0-9]+)?[[:space:]]*Hz' |
        head -n 1 || true)"

    if [[ -n "$rate" ]]; then
        printf '%s' "$rate"
    else
        printf 'N/D'
    fi
}

rodar_m20_headtrick() {
    while true; do
        echo ""
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %bHEADTRICK — RESPOSTA, LEITURA E CALIBRAÇÃO%b\n" "$COR_DESTAQUE" "$COR_RESET"
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        echo "  [1] Diagnóstico de tela, FPS exposto e entrada de toque"
        echo "  [2] Aplicar perfil conservador e reversível"
        echo "  [3] Restaurar valores anteriores"
        echo "  [0] Voltar ao menu principal"
        read -r -p "  Escolha [0-3]: " h_op
        case "$h_op" in
            1) tzk_exigir_pareamento_adb && tzk_headtrick_diagnostico ;;
             2) TZK_HEADTRICK_APPLIED=0; tzk_headtrick_aplicar; rc=$?; if (( rc == 0 && TZK_HEADTRICK_APPLIED == 1 )); then tzk_notificacao_configurar; fi ;;
            3) tzk_headtrick_restaurar ;;
            0) return 0 ;;
            *) echo "  [!] Opção inválida." ;;
        esac
        echo ""
        read -r -p "  Pressione ENTER para continuar..." _
    done
}


rodar_m21_ajustes_tzk() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b\n" "$COR_DESTAQUE" "$(tr_msg "M21")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %bFazer backup (exige ADB pareado)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %bRestaurar último backup (exige ADB pareado)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %bAplicar pacote global (exige ADB pareado)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[4]%b %bIdiomas (i18n)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[5]%b %bPersonalização Exclusiva (PIN do Dono)%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "> " s_op || return 0
    case "$s_op" in
        1)
            tzk_exigir_pareamento_adb || return 1
            local snap="${TZK_BACKUP_DIR}/snap_$(date '+%Y%m%d_%H%M%S')"
            mkdir -p "$snap"
            tzk_run_cmd_out "wm size" > "${snap}/wm_size.txt"
            tzk_run_cmd_out "wm density" > "${snap}/wm_density.txt"
            tzk_run_cmd_out "settings get global window_animation_scale" > "${snap}/win_anim.txt"
            tzk_run_cmd_out "settings get global transition_animation_scale" > "${snap}/trans_anim.txt"
            tzk_run_cmd_out "settings get global animator_duration_scale" > "${snap}/anim_dur.txt"
            printf "%s\n" "$snap" > "${TZK_BACKUP_DIR}/ultimo.txt"
            printf "$(tr_msg "BACKUP_OK")\n" "$snap"
            tzk_log "BACKUP" "$snap"
            ;;
        2)
            tzk_exigir_pareamento_adb || return 1
            local snap=""
            [[ -f "${TZK_BACKUP_DIR}/ultimo.txt" ]] && snap="$(cat "${TZK_BACKUP_DIR}/ultimo.txt")"
            if [[ -z "$snap" || ! -d "$snap" ]]; then
                tr_msg "BACKUP_NONE"; echo ""
                return 1
            fi
            for par in win_anim:window_animation_scale trans_anim:transition_animation_scale anim_dur:animator_duration_scale; do
                local arq="${par%%:*}"
                local chave="${par#*:}"
                if [[ -f "${snap}/${arq}.txt" ]]; then
                    local val
                    val="$(tr -d '[:space:]' < "${snap}/${arq}.txt")"
                    [[ -n "$val" && "$val" != "null" ]] && tzk_run_cmd "settings put global $chave $val"
                fi
            done
            local ov_size="" ov_dens=""
            if [[ -s "${snap}/wm_size.txt" ]]; then
                ov_size="$(awk -F': ' '/Override size/{print $2}' "${snap}/wm_size.txt" | tail -n 1)"
                if [[ -n "$ov_size" ]]; then tzk_run_cmd "wm size ${ov_size}"; else tzk_run_cmd "wm size reset"; fi
            fi
            if [[ -s "${snap}/wm_density.txt" ]]; then
                ov_dens="$(awk -F': ' '/Override density/{print $2}' "${snap}/wm_density.txt" | tail -n 1)"
                if [[ -n "$ov_dens" ]]; then tzk_run_cmd "wm density ${ov_dens}"; else tzk_run_cmd "wm density reset"; fi
            fi
            printf "$(tr_msg "RESTORE_OK")\n" "$snap"
            tzk_log "RESTORE" "$snap"
            ;;
        3)
            tzk_exigir_pareamento_adb || return 1
            tzk_confirmar "Aplicar o pacote global? Altera animações, timeout de tela, caches e reseta estatísticas de bateria. Sem restauração automática." || { echo "  [i] Cancelado. Nada foi aplicado."; return 0; }
            tzk_run_batch "Pacote global" "${TZK_CODIGOS_GLOBAIS[@]}"
            ;;
        4) menu_idiomas_interativo ;;
        5) menu_personalizacao_interativo ;;
        0) return 0 ;;
        *) tzk_err_faixa "0-5" ;;
    esac
}

# ------------------------------------------------------------------------------
# M23-M26: leituras de diagnostico. Nenhuma destas rotinas altera o Android.
# ------------------------------------------------------------------------------
tzk_exibir_leitura() {
    local titulo="$1"
    local comando="$2"
    local saida=""
    saida="$(tzk_run_cmd_out "$comando" 2>/dev/null || true)"
    printf "\\n  %b%s%b\\n" "$COR_LETRA_OP" "$titulo" "$COR_RESET"
    if [[ -n "${saida//[[:space:]]/}" ]]; then
        printf '%s\n' "$saida" | tr -d '\\r' | head -n 24 | sed 's/^/    /'
    else
        printf "    Informação não disponibilizada pelo Android/OEM.\\n"
    fi
}

rodar_m23_monitor_hz() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b\\n" "$COR_DESTAQUE" "$(tr_msg "M23")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    tzk_exibir_leitura "Taxa de atualização preferida" "settings get system peak_refresh_rate"
    tzk_exibir_leitura "Taxa mínima configurada" "settings get system min_refresh_rate"
    tzk_exibir_leitura "Modos e taxa ativa da tela" "dumpsys display | grep -iE 'refreshRate|supportedModes|activeMode|modeId|DisplayMode' | head -n 24"
    tzk_exibir_leitura "Informações do SurfaceFlinger" "dumpsys SurfaceFlinger | grep -iE 'refresh|vsync|frameRate|active config' | head -n 24"
    tzk_exibir_leitura "Propriedades de tela expostas pelo fabricante" "getprop | grep -iE 'refresh|display.*mode|fps' | head -n 24"
    echo "  A taxa anunciada pelo painel não garante que um aplicativo mantenha essa frequência."
}

rodar_m24_diagnostico_touch() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b\\n" "$COR_DESTAQUE" "$(tr_msg "M24")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    tzk_exibir_leitura "Dispositivos de entrada reconhecidos" "dumpsys input | grep -iE 'Device|Name:|Sources:|Classes:|Touch' | head -n 24"
    tzk_exibir_leitura "Capacidades e eixos do painel" "getevent -lp | grep -iE 'add device|name:|ABS_MT_POSITION_X|ABS_MT_POSITION_Y|ABS_X|ABS_Y|ABS_MT_TRACKING_ID|0035|0036' | head -n 24"
    tzk_exibir_leitura "Estado atual do serviço de entrada" "dumpsys input | grep -iE 'TouchStates|Input Reader|Input Dispatcher|DispatchEnabled|Channel' | head -n 24"
    tzk_exibir_leitura "Resolução lógica da tela" "wm size"
    tzk_exibir_leitura "Densidade lógica da tela" "wm density"
    echo "  O ADB não mede universalmente a latência física nem a taxa real de amostragem do dedo."
}

rodar_m25_estabilidade_fps() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b\\n" "$COR_DESTAQUE" "$(tr_msg "M25")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    tzk_exibir_leitura "Resumo de renderização" "dumpsys gfxinfo | head -n 24"
    tzk_exibir_leitura "Estatísticas de composição" "dumpsys SurfaceFlinger | grep -iE 'HWC|composition|frame|jank|present|missed|late' | head -n 24"
    tzk_exibir_leitura "Aplicativo em primeiro plano" "dumpsys activity activities | grep -iE 'mResumedActivity|topResumedActivity' | head -n 4"
    tzk_exibir_leitura "Carga de CPU" "dumpsys cpuinfo | head -n 18"
    tzk_exibir_leitura "Processos e memória em execução" "dumpsys meminfo | head -n 18"
    echo "  FPS estável só pode ser confirmado com amostras durante o uso; estes dados não inventam uma média."
}

rodar_m26_temperatura_desempenho() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b\\n" "$COR_DESTAQUE" "$(tr_msg "M26")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    tzk_exibir_leitura "Serviço térmico" "dumpsys thermalservice | head -n 24"
    tzk_exibir_leitura "Bateria e temperatura reportada" "dumpsys battery | grep -iE 'level|temperature|voltage|status|health|plugged'"
    tzk_exibir_leitura "Sensores térmicos expostos" "dumpsys hardware_properties | head -n 24"
    tzk_exibir_leitura "Memória disponível" "cat /proc/meminfo | head -n 12"
    tzk_exibir_leitura "Identificação do processador" "getprop | grep -iE 'soc.model|hardware|cpu.abi|product.cpu' | head -n 18"
    echo "  Alguns fabricantes ocultam temperaturas e sensores; ausência de dados não significa temperatura normal."
}

rodar_m27_otimizacao_inteligente() {
    local backup_file="${TZK_BACKUP_DIR}/headtrick_ui_backup.tsv"
    local keys=(window_animation_scale transition_animation_scale animator_duration_scale)
    local opcao key value rc=0
    while true; do
        echo ""
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b%s%b\\n" "$COR_DESTAQUE" "$(tr_msg "M27")" "$COR_RESET"
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b[1]%b %bVerificar ajustes atuais%b\\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[2]%b %bAplicar animações mais leves (0,5x)%b\\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[3]%b %bRestaurar valores anteriores%b\\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b\\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "  Escolha [0-3]: " opcao || return 0
        case "$opcao" in
            1)
                tzk_exigir_pareamento_adb || return 1
                for key in "${keys[@]}"; do
                    value="$(tzk_run_cmd_out "settings get global $key" 2>/dev/null || true)"
                    printf "  %-30s %s\\n" "$key" "${value:-indisponível}"
                done
                ;;
            2)
                tzk_exigir_pareamento_adb || return 1
                tzk_modificacoes_permitidas || return 126
                mkdir -p "$TZK_BACKUP_DIR"
                local tmp_backup="${backup_file}.tmp.$$"
                : > "$tmp_backup"
                for key in "${keys[@]}"; do
                    value="$(tzk_run_cmd_out "settings get global $key" 2>/dev/null || true)"
                    value="$(printf '%s' "$value" | tr -d '\\r\\n[:space:]')"
                    if [[ "$value" == "null" || "$value" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
                        [[ -n "$value" ]] || value="null"
                        printf '%s\t%s\n' "$key" "$value" >> "$tmp_backup"
                    else
                        echo "  [!] Não foi possível ler $key; nenhuma alteração aplicada."
                        rm -f "$tmp_backup"
                        return 1
                    fi
                done
                mv -f "$tmp_backup" "$backup_file"
                for key in "${keys[@]}"; do
                    if ! tzk_run_cmd_checked "settings put global $key 0.5"; then
                        rc=1
                    fi
                done
                if (( rc != 0 )); then
                    echo "  [!] Um ajuste não foi aceito. Use a opção de restauração para voltar ao estado salvo."
                else
                    echo "  [OK] Ajustes de animação aplicados. Nenhuma taxa de Hz ou configuração de jogo foi forçada."
                fi
                ;;
            3)
                tzk_exigir_pareamento_adb || return 1
                tzk_modificacoes_permitidas || return 126
                if [[ ! -s "$backup_file" ]]; then
                    echo "  [!] Não há backup dos ajustes deste módulo."
                else
                    while IFS=$'\t' read -r key value; do
                        [[ -n "$key" ]] || continue
                        if [[ "$value" == "null" ]]; then
                            tzk_run_cmd_checked "settings delete global $key" || rc=1
                        elif [[ "$value" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
                            tzk_run_cmd_checked "settings put global $key $value" || rc=1
                        else
                            rc=1
                        fi
                    done < "$backup_file"
                    if (( rc == 0 )); then
                        echo "  [OK] Valores anteriores restaurados."
                        rm -f "$backup_file"
                    else
                        echo "  [!] A restauração ficou parcial; o backup foi mantido."
                    fi
                fi
                ;;
            0) return 0 ;;
            *) tzk_err_faixa "0-3" ;;
        esac
        echo ""
        read -r -p "  Pressione ENTER para continuar..." _ || return 0
    done
}

rodar_m22_sair() {
    tr_msg "EXIT_MSG"; echo ""
    tzk_log "SAIR" "Encerrado"
    exit 0
}

tzk_status_adb_curto() {
    if tzk_adb_connected; then
        printf "\033[38;5;48m● ADB PAREADO\033[0m"
    else
        printf "\033[38;5;177m○ PAREAMENTO OBRIGATÓRIO\033[0m"
    fi
}


menu_principal_tzk() {
    carregar_preferencias

    aplicar_paleta_visual

    while true; do
        [[ "${TZK_LIMPAR_TELA:-1}" == "1" ]] && { clear 2>/dev/null || true; }
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "  %b%s%b %b[%s]%b\n" "$COR_DESTAQUE" "$(tr_msg "TITLE_MAIN")" "$COR_RESET" "$COR_LETRA_OP" "$TZK_LANG" "$COR_RESET"
        if [[ "$TZK_MOSTRAR_SUBTITULO" == "1" ]]; then
            printf "  %b%s%b  •  %b  •  %b%s%b\n" \
                "$COR_LETRA_OP" "$TZK_MODELO" "$COR_RESET" "$(tzk_status_adb_curto)" "$COR_DESTAQUE" "$TZK_ACCENT_ID" "$COR_RESET"
        fi
        printf "  headtrick: %s\n" "$TZK_HEADTRICK_STATUS"
        printf "  touch a: %s\n" "$(tzk_touch_a_hz)"
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"

        printf "  %b▸ FPS & GRÁFICOS%b\n" "$COR_SECAO" "$COR_RESET"
        printf "  %b[01]%b %b%-26s%b %b[02]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M01")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M02")" "$COR_RESET"
        printf "  %b[03]%b %b%-26s%b %b[04]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M03")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M04")" "$COR_RESET"
        printf "  %b[05]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M05")" "$COR_RESET"

        printf "  %b▸ TOQUE & SENSIBILIDADE%b\n" "$COR_SECAO" "$COR_RESET"
        printf "  %b[06]%b %b%-26s%b %b[07]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M06")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M07")" "$COR_RESET"
        printf "  %b[08]%b %b%-26s%b %b[09]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M08")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M09")" "$COR_RESET"
        printf "  %b[10]%b %b%-26s%b %b[11]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M10")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M11")" "$COR_RESET"

        printf "  %b▸ SISTEMA, TELA & LOGS%b\n" "$COR_SECAO" "$COR_RESET"
        printf "  %b[12]%b %b%-26s%b %b[13]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M12")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M13")" "$COR_RESET"
        printf "  %b[14]%b %b%-26s%b %b[15]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M14")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M15")" "$COR_RESET"
        printf "  %b[16]%b %b%-26s%b %b[17]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M16")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M17")" "$COR_RESET"
        printf "  %b[18]%b %b%-26s%b %b[19]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M18")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M19")" "$COR_RESET"

        printf "  %b▸ CONFIGURAÇÃO%b\n" "$COR_SECAO" "$COR_RESET"
        printf "  %b[20]%b %b%-26s%b %b[21]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M20")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M21")" "$COR_RESET"
        printf "  %b[22]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M22")" "$COR_RESET"

        printf "  %b▸ DIAGNÓSTICO AVANÇADO%b\n" "$COR_SECAO" "$COR_RESET"
        printf "  %b[23]%b %b%-26s%b %b[24]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M23")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M24")" "$COR_RESET"
        printf "  %b[25]%b %b%-26s%b %b[26]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M25")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M26")" "$COR_RESET"
        printf "  %b[27]%b %b%s%b\n" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M27")" "$COR_RESET"

        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "%b" "$COR_LETRA_OP"
        read -r -p "$(tr_msg "PROMPT_MENU")" op || { echo ""; exit 0; }
        printf "%b" "$COR_RESET"

        case "$op" in
            1|01)  tzk_exigir_pareamento_adb && rodar_m01_fps_ff ;;
            2|02)  tzk_exigir_pareamento_adb && rodar_m02_gpu_fps ;;
            3|03)  tzk_exigir_pareamento_adb && rodar_m03_hz_fps ;;
            4|04)  tzk_exigir_pareamento_adb && rodar_m04_massinha_ff ;;
            5|05)  tzk_exigir_pareamento_adb && rodar_m05_booster_fps ;;
            6|06)  tzk_exigir_pareamento_adb && rodar_m06_calibracao_toque ;;
            7|07)  tzk_exigir_pareamento_adb && rodar_m07_resposta_toque ;;
            8|08)  tzk_exigir_pareamento_adb && rodar_m08_sensibilidade_xy ;;
            9|09)  tzk_exigir_pareamento_adb && rodar_m09_dragsmith_tela ;;
            10)    tzk_exigir_pareamento_adb && rodar_m10_toque_240hz ;;
            11)    tzk_exigir_pareamento_adb && rodar_m11_configurar_retinal ;;
            12)    tzk_exigir_pareamento_adb && rodar_m12_tela_x86 ;;
            13)    tzk_exigir_pareamento_adb && rodar_m13_segredinho_bbs ;;
            14)    tzk_exigir_pareamento_adb && rodar_m14_controle_ram ;;
            15)    rodar_m15_status_adb ;;
            16)    tzk_exigir_pareamento_adb && rodar_m16_dados_aparelho ;;
            17)    tzk_exigir_pareamento_adb && rodar_m17_rede_ip ;;
            18)    tzk_exigir_pareamento_adb && rodar_m18_diagnostico_jogo ;;
            19)    tzk_exigir_pareamento_adb && rodar_m19_limpar_bugreport_logs ;;
            20)    rodar_m20_headtrick ;;
            21)    rodar_m21_ajustes_tzk ;;
            22)    rodar_m22_sair ;;
            23)    tzk_exigir_pareamento_adb && rodar_m23_monitor_hz ;;
            24)    tzk_exigir_pareamento_adb && rodar_m24_diagnostico_touch ;;
            25)    tzk_exigir_pareamento_adb && rodar_m25_estabilidade_fps ;;
            26)    tzk_exigir_pareamento_adb && rodar_m26_temperatura_desempenho ;;
            27)    rodar_m27_otimizacao_inteligente ;;
            *)     echo "$(tr_msg "ERR_INVALID")" ;;
        esac

        echo ""
        read -r -p "$(tr_msg "PRESS_ENTER")" _ || { echo ""; exit 0; }
    done
}

TZK_VERSION="v1.0.0"

tzk_show_help() {
    cat <<EOF
TZK ADB ${TZK_VERSION} — Clean Aesthetic Purple Edition

Uso:
  bash $(basename "$0") [opção]

Opções:
  -h, --help       Mostra esta ajuda e sai
  -v, --version    Exibe a versão atual do script
  --check-env      Verifica ambiente (SHELL, HOME, modelo, adb)
  --reset-ui       Restaura configurações visuais clean padrão (mantém o idioma)
EOF
}

case "${1:-}" in
    -h|--help) tzk_show_help; exit 0 ;;
    -v|--version) echo "TZK ADB ${TZK_VERSION}"; exit 0 ;;
    --check-env)
        HOME="${HOME:-/tmp}"
        echo "SHELL=${SHELL:-unknown}"
        echo "HOME=${HOME}"
        echo "MODELO=$(getprop ro.product.model 2>/dev/null || uname -m 2>/dev/null || echo unknown)"
        command -v adb >/dev/null 2>&1 && echo "ADB=disponivel" || echo "ADB=nao_encontrado"
        exit 0
        ;;
    --reset-ui)
        HOME="${HOME:-/tmp}"
        mkdir -p "${HOME}/TZK-ADB"
        reset_lang="pt-BR"
        if [[ -f "${HOME}/TZK-ADB/tzk_ui.conf" ]]; then
            reset_lang="$(grep -E '^TZK_LANG=' "${HOME}/TZK-ADB/tzk_ui.conf" | tail -n 1 | cut -d= -f2- | tr -d '"')"
            [[ -z "$reset_lang" ]] && reset_lang="pt-BR"
        fi
        cat > "${HOME}/TZK-ADB/tzk_ui.conf" <<EOF
TZK_LANG="${reset_lang}"
TZK_TEMA_MODO="dark"
TZK_ACCENT_ID="violet"
TZK_BORDA_ESTILO="rounded"
TZK_LARGURA_PAINEL="66"
TZK_MOSTRAR_SUBTITULO="1"
TZK_LIMPAR_TELA="1"
TZK_MOSTRAR_COMPAT="1"
EOF
        echo "[+] Visual Roxo Estético Clean restaurado."
        exit 0
        ;;
esac

if [[ "${TZK_SOURCE_ONLY:-0}" != "1" ]]; then
    menu_principal_tzk
fi