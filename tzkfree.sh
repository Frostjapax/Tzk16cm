#!/usr/bin/env bash
set -u

# ==============================================================================
# TZK ADB v10 — CLEAN MODERN AESTHETIC PURPLE EDITION
# - Visual roxo estético moderno e limpo nas bordas, cabeçalho e letras das opções
# - Pareamento ADB obrigatório em TODAS as opções operacionais
# - Nova opção no menu principal: Apagar Bugreport & Logs Profundas
# - Personalização clean exclusiva do dono (protegida por PIN local SHA-256)
# ==============================================================================

HOME="${HOME:-/tmp}"
TZK_HOME="${HOME}/TZK-ADB"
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
    ["PROMPT_MENU"]="Selecione [01-21]: "
    ["ERR_INVALID"]="[!] Opção inválida. Digite um número de 01 a 21."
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
    ["M11"]="Motor PPI Guru"
    ["M12"]="Resolução (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="Controle de RAM"
    ["M15"]="Status & Parear ADB"
    ["M16"]="Dados do Aparelho"
    ["M17"]="Rede e IP"
    ["M18"]="Diagnóstico do Jogo"
    ["M19"]="Apagar Bugreport & Logs"
    ["M20"]="Ajustes & Personalizar"
    ["M21"]="Sair"
)

declare -A TZK_I18N_EN_US=(
    ["TITLE_MAIN"]="TZK ADB — CLEAN SUITE"
    ["PROMPT_MENU"]="Select [01-21]: "
    ["ERR_INVALID"]="[!] Invalid option. Enter 01 to 21."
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
    ["M11"]="PPI Guru Engine"
    ["M12"]="Resolution (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="RAM Control"
    ["M15"]="ADB Status & Pair"
    ["M16"]="Device Info"
    ["M17"]="Network & IP"
    ["M18"]="Game Diagnostics"
    ["M19"]="Wipe Bugreport & Logs"
    ["M20"]="Settings & Customize"
    ["M21"]="Exit"
)

declare -A TZK_I18N_ES_ES=(
    ["TITLE_MAIN"]="TZK ADB — SUITE CLEAN"
    ["PROMPT_MENU"]="Selecciona [01-21]: "
    ["ERR_INVALID"]="[!] Opción inválida. Escribe del 01 al 21."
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
    ["M11"]="Motor PPI Guru"
    ["M12"]="Resolución (Top 5)"
    ["M13"]="Segredinho BBS"
    ["M14"]="Control de RAM"
    ["M15"]="Estado & Vincular ADB"
    ["M16"]="Datos del Equipo"
    ["M17"]="Red e IP"
    ["M18"]="Diagnóstico Juego"
    ["M19"]="Borrar Bugreport & Logs"
    ["M20"]="Ajustes & Personalizar"
    ["M21"]="Salir"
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

COR_RESET="[0m"
COR_FUNDO=""
COR_TEXTO=""
COR_DESTAQUE=""
COR_LETRA_OP=""
COR_BORDA=""
COR_SECAO=""

aplicar_paleta_visual() {
    # Paleta roxo estético moderno (números + letras das opções em tons de roxo/lavanda)
    case "$TZK_ACCENT_ID" in
        violet)   COR_DESTAQUE="[38;5;141m"; COR_LETRA_OP="[38;5;183m"; COR_SECAO="[38;5;135m" ;;
        lavender) COR_DESTAQUE="[38;5;183m"; COR_LETRA_OP="[38;5;225m"; COR_SECAO="[38;5;141m" ;;
        orchid)   COR_DESTAQUE="[38;5;177m"; COR_LETRA_OP="[38;5;219m"; COR_SECAO="[38;5;134m" ;;
        plum)     COR_DESTAQUE="[38;5;135m"; COR_LETRA_OP="[38;5;177m"; COR_SECAO="[38;5;99m"  ;;
        iris)     COR_DESTAQUE="[38;5;105m"; COR_LETRA_OP="[38;5;147m"; COR_SECAO="[38;5;99m"  ;;
        amethyst) COR_DESTAQUE="[38;5;171m"; COR_LETRA_OP="[38;5;183m"; COR_SECAO="[38;5;129m" ;;
        *)        COR_DESTAQUE="[38;5;141m"; COR_LETRA_OP="[38;5;183m"; COR_SECAO="[38;5;135m" ;;
    esac

    if [[ "$TZK_TEMA_MODO" == "light" ]]; then
        COR_FUNDO="[48;5;255m"
        COR_TEXTO="[38;5;54m"
        COR_BORDA="[38;5;98m"
        COR_LETRA_OP="[38;5;55m"
    else
        COR_FUNDO="[48;5;233m"
        COR_TEXTO="[38;5;254m"
        COR_BORDA="[38;5;98m"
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
    printf "%b%s%s%s%b
" "$COR_BORDA" "$ch_esq" "$corpo" "$ch_dir" "$COR_RESET"
}

tzk_log() {
    printf "[%s] [%s] %s
" "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2" >> "$TZK_LOG_FILE"
}

tzk_sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        printf "%s" "$1" | sha256sum | awk '{print $1}'
    elif command -v python3 >/dev/null 2>&1; then
        printf "%s" "$1" | python3 -c 'import sys,hashlib; print(hashlib.sha256(sys.stdin.buffer.read()).hexdigest())'
    else
        printf "%s" "$1" | cksum | awk '{print $1}'
    fi
}

tzk_verificar_dono_personalizacao() {
    # Protege a personalização para que somente você (dono) possa alterar
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b🔒 ACESSO EXCLUSIVO — PERSONALIZAÇÃO DO DONO%b
" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"

    if [[ ! -f "$TZK_OWNER_PIN_FILE" ]]; then
        printf "  %bPrimeiro acesso:%b crie sua senha/PIN pessoal para trancar esta aba.
" "$COR_LETRA_OP" "$COR_RESET"
        read -r -s -p "  Novo PIN pessoal: " novo_pin
        echo ""
        if [[ -z "$novo_pin" ]]; then
            printf "  [38;5;196m[!] PIN vazio não permitido.[0m
"
            return 1
        fi
        tzk_sha256 "$novo_pin" > "$TZK_OWNER_PIN_FILE"
        chmod 600 "$TZK_OWNER_PIN_FILE" 2>/dev/null || true
        printf "  [38;5;48m[✓] PIN pessoal gravado com sucesso![0m
"
        return 0
    fi

    read -r -s -p "  Digite seu PIN pessoal: " pin_in
    echo ""
    local hash_salvo hash_in
    hash_salvo="$(tr -d '[:space:]' < "$TZK_OWNER_PIN_FILE")"
    hash_in="$(tzk_sha256 "$pin_in")"
    if [[ "$hash_in" == "$hash_salvo" ]]; then
        return 0
    else
        printf "  [38;5;196m[!] PIN incorreto. Acesso negado.[0m
"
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
    printf "  %b[%s%s]%b %3d%%  %b%s%b" "$COR_DESTAQUE" "$bar_fill" "$bar_emp" "$COR_RESET" "$pct" "$COR_LETRA_OP" "$msg" "$COR_RESET"
}

tzk_adb_connected() {
    command -v adb >/dev/null 2>&1 && [[ "$(adb get-state 2>/dev/null || true)" == "device" ]]
}

tzk_run_cmd_checked() {
    local cmd="$1"
    [[ -z "$cmd" ]] && return 0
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
        adb shell "$cmd" 2>/dev/null | tr -d ''
    else
        return 1
    fi
}

tzk_limpeza_silenciosa() {
    # Limpa logs, bugreports e arquivos inúteis em silêncio total
    tzk_run_cmd "logcat -c"
    tzk_run_cmd "dumpsys batterystats --reset"
    tzk_run_cmd "pm trim-caches 512M"
    tzk_run_cmd "rm -rf /data/user_de/0/com.android.shell/files/bugreports/* /bugreports/* /sdcard/bugreports/* /sdcard/Download/*.tmp /sdcard/Download/*.apk.tmp /sdcard/temp/* /sdcard/tmp/* /data/local/tmp/*.tmp 2>/dev/null || true"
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
    TZK_DEV_RES="${res:-1080x2400}"
    TZK_DEV_DPI="${dpi:-420}"

    tzk_limpeza_silenciosa
    tzk_log "SILENT_READ" "modelo=${TZK_MODELO} sdk=${TZK_DEV_SDK} res=${TZK_DEV_RES} dpi=${TZK_DEV_DPI}"
}

tzk_parear_e_ler_adb() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b⚡ PAREAMENTO AUTOMÁTICO ADB + LEITURA SILENCIOSA%b
" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"

    if tzk_adb_connected; then
        printf "  [38;5;48m[✓][0m Dispositivo já pareado e conectado via ADB.
"
        tzk_leitura_silenciosa_pos_pareio
        return 0
    fi

    if ! command -v adb >/dev/null 2>&1; then
        printf "  [38;5;196m[✗][0m Binário 'adb' não encontrado (instale: pkg install android-tools).
"
        return 1
    fi

    printf "  %bPareamento obrigatório para liberar todas as funções do painel.%b
" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  IP:PORTA de pareamento (ex: 127.0.0.1:37123): " pair_addr
    read -r -p "  Código de pareamento (6 dígitos): " pair_code
    read -r -p "  PORTA de conexão sem fio [Enter = 5555]: " conn_port
    conn_port="${conn_port:-5555}"

    local host_ip="${pair_addr%%:*}"
    [[ -z "$host_ip" ]] && host_ip="127.0.0.1"

    printf "  %b[*] Pareando e conectando via ADB...%b
" "$COR_LETRA_OP" "$COR_RESET"
    if [[ -n "$pair_addr" && -n "$pair_code" ]]; then
        adb pair "$pair_addr" "$pair_code" >/dev/null 2>&1 || true
    fi

    adb connect "${host_ip}:${conn_port}" >/dev/null 2>&1 || true
    if ! tzk_adb_connected; then
        local p
        for p in 5555 4444 37099 42105; do
            adb connect "${host_ip}:${p}" >/dev/null 2>&1 || true
            tzk_adb_connected && break
        done
    fi

    if tzk_adb_connected; then
        printf "  [38;5;48m[✓][0m Pareado com sucesso! Lendo dispositivo e limpando logs em silêncio...
"
        tzk_leitura_silenciosa_pos_pareio
        printf "  [38;5;48m[✓][0m %s | %s (%s dpi) pronto.
" "$TZK_MODELO" "${TZK_DEV_RES:-nativa}" "${TZK_DEV_DPI:-padrão}"
        return 0
    else
        printf "  [38;5;196m[✗][0m Pareamento não concluído. Todas as opções exigem ADB pareado.
"
        return 1
    fi
}

tzk_exigir_pareamento_adb() {
    # Barreira obrigatória para TODAS as opções operacionais
    if tzk_adb_connected; then
        return 0
    fi
    printf "
  %b[!] Pareamento ADB obrigatório antes de executar esta opção.%b
" "$COR_DESTAQUE" "$COR_RESET"
    tzk_parear_e_ler_adb
    return $?
}

tzk_compat_badge() {
    [[ "${TZK_MOSTRAR_COMPAT:-1}" != "1" ]] && return 0
    local ok_cnt="${1:-0}"
    local total_cnt="${2:-0}"
    if (( ok_cnt == total_cnt && total_cnt > 0 )); then
        printf "  [38;5;48m[VERDE][0m %d/%d comandos executados via ADB.
" "$ok_cnt" "$total_cnt"
    elif (( ok_cnt > 0 )); then
        printf "  [38;5;214m[AMARELO][0m %d/%d via ADB (alguns exigem root/OEM).
" "$ok_cnt" "$total_cnt"
    else
        printf "  [38;5;196m[VERMELHO][0m 0/%d (bloqueado por permissão/OEM).
" "$total_cnt"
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
    for cmd in "${cmds[@]}"; do
        idx=$((idx + 1))
        local pct=$(( idx * 100 / (total > 0 ? total : 1) ))
        tzk_spinner_step "$titulo" "$pct"
        if tzk_run_cmd_checked "$cmd"; then
            ok_cnt=$((ok_cnt + 1))
        fi
    done
    echo ""
    local fmt
    fmt="$(tr_msg "APPLIED_FMT")"
    # shellcheck disable=SC2059
    printf "  ${fmt}
" "$titulo" "$total"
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
    local cmds=("dumpsys gfxinfo com.dts.freefireth" "dumpsys gfxinfo com.dts.freefiremax" "dumpsys SurfaceFlinger --latency" "dumpsys display | grep -iE 'refreshRate|mCurrentDisplayRect'" "getprop debug.hwui.target_fps" "getprop debug.sf.high_speed_video_fps")
    tzk_run_batch "$(tr_msg "M01")" "${cmds[@]}"
}

rodar_m02_gpu_fps() {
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
    local cmds=(
        "settings put system peak_refresh_rate 120.0" "settings put system min_refresh_rate 120.0" "setprop debug.hwui.target_fps 120"
        "setprop debug.sf.high_speed_video_fps 120" "service call SurfaceFlinger 1035 i32 120" "setprop debug.egl.max_interval 1"
        "setprop debug.egl.min_interval 1" "setprop debug.sf.frame_rate_multiple_threshold 120" "setprop debug.sf.treat_1080p_as_high_fps 1"
        "setprop persist.sys.refresh_rate 120" "setprop ro.sf.fps 120" "setprop debug.sf.vsync_offset_ns 0"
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
        "setprop persist.vendor.display.min_refresh_rate 120" "setprop ro.vendor.display.refresh_rate 120" "setprop vendor.display.max_refresh_rate 120"
        "setprop vendor.display.min_refresh_rate 120" "setprop vendor.display.enable_gpuboost 1" "setprop vendor.display.enable_fps_caching 0"
        "setprop debug.hwui.fps_divisor 1"
    )
    tzk_run_batch "$(tr_msg "M03")" "${cmds[@]}"
}

rodar_m04_massinha_ff() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s — MODO GRÁFICO + DOWNSCALE + ANGLE%b
" "$COR_DESTAQUE" "$(tr_msg "M04")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %b100%% Massinha Extrema (LOD 4 + Escala 0.45x + ANGLE)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %b50%%  Massinha Equilibrada (LOD 2 + Escala 0.65x + ANGLE)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %b20%%  Massinha Leve / Nítida (LOD 1 + Escala 0.80x + ANGLE)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[4]%b %bRestaurar Gráfico Original (Escala 1.0)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  Escolha o nível [0-4]: " c

    local lod_val="forceTextureLodOffset4"
    local scale_ratio="0.45"
    local mode_label="100% Massinha Extrema"
    local restore_mode="0"

    case "$c" in
        1) lod_val="forceTextureLodOffset4"; scale_ratio="0.45"; mode_label="100% Massinha Extrema" ;;
        2) lod_val="forceTextureLodOffset2"; scale_ratio="0.65"; mode_label="50% Massinha Equilibrada" ;;
        3) lod_val="forceTextureLodOffset1"; scale_ratio="0.80"; mode_label="20% Massinha Leve" ;;
        4) restore_mode="1"; mode_label="Restaurar Gráfico Original" ;;
        0) return 0 ;;
        *) echo "$(tr_msg "ERR_INVALID")"; return 1 ;;
    esac

    if [[ "$restore_mode" == "1" ]]; then
        local restore_cmds=(
            "settings delete global angle_gl_driver_selection_pkgs"
            "settings delete global angle_gl_driver_selection_values"
            "settings put global angle_gl_driver_all_angle 0"
            "setprop debug.angle.feature_overrides_enabled none"
            "device_config delete game_overlay com.dts.freefireth"
            "device_config delete game_overlay com.dts.freefiremax"
            "cmd game mode standard com.dts.freefireth"
            "cmd game mode standard com.dts.freefiremax"
            "cmd game reset com.dts.freefireth"
            "cmd game reset com.dts.freefiremax"
            "settings put global window_animation_scale 1.0"
            "settings put global transition_animation_scale 1.0"
            "settings put global animator_duration_scale 1.0"
        )
        tzk_run_batch "$(tr_msg "M04") (${mode_label})" "${restore_cmds[@]}"
        return 0
    fi

    local cmds=(
        "settings put global angle_gl_driver_selection_pkgs com.dts.freefireth,com.dts.freefiremax"
        "settings put global angle_gl_driver_selection_values angle,angle"
        "settings put global angle_gl_driver_all_angle 0"
        "settings put global show_angle_in_use_dialog_box 0"
        "setprop debug.angle.feature_overrides_enabled ${lod_val}"
        "setprop debug.angle.backend vulkan"
        "setprop debug.angle.validation 0"
        "setprop debug.angle.overlay 0"
        "settings put global updatable_driver_production_opt_in_apps com.dts.freefireth,com.dts.freefiremax"
        "settings put global game_driver_opt_in_apps com.dts.freefireth,com.dts.freefiremax"
        "device_config put game_overlay com.dts.freefireth mode=2,downscaleFactor=${scale_ratio},fps=120:mode=3,downscaleFactor=${scale_ratio},fps=120"
        "device_config put game_overlay com.dts.freefiremax mode=2,downscaleFactor=${scale_ratio},fps=120:mode=3,downscaleFactor=${scale_ratio},fps=120"
        "cmd game mode performance com.dts.freefireth"
        "cmd game mode performance com.dts.freefiremax"
        "cmd game set --mode 2 --downscale ${scale_ratio} --fps 120 com.dts.freefireth"
        "cmd game set --mode 2 --downscale ${scale_ratio} --fps 120 com.dts.freefiremax"
        "setprop debug.hwui.renderer skiagl"
        "setprop debug.hwui.overdraw false"
        "setprop debug.hwui.use_buffer_age true"
        "setprop debug.hwui.skip_empty_damage true"
        "setprop debug.sf.latch_unsignaled 1"
        "setprop debug.sf.enable_gl_backpressure 0"
        "setprop debug.egl.force_msaa 0"
        "setprop debug.egl.force_fxaa 0"
        "setprop persist.sys.ui.hw 1"
        "settings put global window_animation_scale 0.5"
        "settings put global transition_animation_scale 0.5"
        "settings put global animator_duration_scale 0.5"
    )
    tzk_run_batch "$(tr_msg "M04") (${mode_label})" "${cmds[@]}"
}

rodar_m05_booster_fps() {
    local cmds=(
        "settings put global animator_duration_scale 0.0" "settings put global transition_animation_scale 0.0" "settings put global window_animation_scale 0.0"
        "sync" "logcat -c" "dumpsys batterystats --reset" "settings put global power_suppressed_packages_ids 0"
        "settings put global low_power 0" "settings put global stay_on_while_plugged_in 3" "settings put global policy_control null"
        "settings put global heads_up_notifications_enabled 0" "settings put global package_verifier_enable 0" "settings put global verify_apps 0"
        "settings put global captive_portal_detection_enabled 0" "settings put global netstats_enabled 0" "settings put global adaptive_connectivity_enabled 0"
        "settings put global wifi_suspend_optimizations_enabled 0" "settings put global bluetooth_disabled_profiles 0" "settings put global location_mode 0"
        "settings put global automatic_storage_manager_enabled 0" "settings put global app_auto_restriction_enabled 0" "settings put global forced_app_standby_enabled 0"
        "settings put global dynamic_power_savings_enabled 0" "settings put global ota_disable_automatic_update 1" "settings put global show_battery_percent 1"
        "settings put global zen_mode 0" "settings put global emergency_tone 0" "settings put global debug_app """
        "settings put global wait_for_debugger 0" "settings put global strict_mode_visual 0" "settings put global compatibility_mode 1"
        "settings put global app_idle_constants _" "settings put global backup_enabled 0" "settings put global carrier_apps_handled 1"
        "settings put global development_settings_enabled 1" "settings put global usb_mass_storage_enabled 0" "settings put global wifi_scan_throttle_enabled 0"
        "settings put global ble_scan_always_enabled 0" "settings put global activity_manager_constants _" "settings put global background_check_results _"
        "settings put global network_recommendations_package """ "settings put global use_open_wifi_package """ "settings put global multi_cb_enabled 0"
        "settings put global restricted_device_state 0" "settings put global system_server_compiler_filter speed" "settings put global system_profiler_enabled 0"
        "setprop persist.sys.stability.mode 1" "setprop persist.sys.crash_count 0" "setprop sys.boot_completed 1"
    )
    tzk_run_batch "$(tr_msg "M05")" "${cmds[@]}"
}

rodar_m06_calibracao_toque() {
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
        "setprop ro.input.multitouch_timeout 50" "setprop ro.input.capture_delay 0" "setprop ro.input.debounce_delay 0"
        "setprop ro.input.filter_noise 0" "setprop ro.input.touch_boost 1" "setprop ro.input.response_speed 100"
        "settings put secure double_tap_to_wake 0" "settings put secure lift_to_wake 0" "settings put system select_item_setting 0"
        "settings put system vibrate_input_enabled 0" "settings put system haptic_feedback_enabled 0" "settings put system keyboard_vibration_enabled 0"
        "settings put system sound_effects_enabled 0" "settings put system key_click_sound 0"
    )
    tzk_run_batch "$(tr_msg "M06")" "${cmds[@]}"
}

rodar_m07_resposta_toque() {
    local cmds=(
        "setprop debug.cpucore.max 1" "setprop debug.cpucore.min 0"
        "setprop persist.sys.cpu.boost 1" "setprop sys.use_fifo_priority 1" "setprop persist.sys.perf.profile 1"
        "setprop vendor.perf.profile 1" "setprop vendor.power.profile performance" "setprop ro.config.hw_power_mode 1"
        "setprop ro.vendor.use_perf_lock 1" "setprop ro.config.perf_boost 1" "setprop sys.io.scheduler bfq"
    )
    tzk_run_batch "$(tr_msg "M07")" "${cmds[@]}"
}

rodar_m08_sensibilidade_xy() {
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
    read -r -p "[500]: " trick_val
    [[ -z "$trick_val" ]] && trick_val="500"
    local cmds=(
        "setprop debug.hwui.target_fps 120" "setprop debug.sf.high_speed_video_fps 120" "settings put system peak_refresh_rate 120.0"
        "setprop debug.trickfov.scale ${trick_val}" "setprop debug.touch.sensitivity_multiplier ${trick_val}" "setprop touch.fov.adjustment ${trick_val}"
        "setprop persist.sys.touch_boost 1" "setprop debug.hwui.fov_x ${trick_val}" "setprop debug.hwui.fov_y ${trick_val}"
        "setprop persist.sys.fov.x.scale ${trick_val}" "setprop persist.sys.fov.y.scale ${trick_val}" "setprop touch.kpis.fov_x ${trick_val}"
        "setprop touch.kpis.fov_y ${trick_val}" "setprop debug.renderengine.fov_x ${trick_val}" "setprop debug.renderengine.fov_y ${trick_val}"
        "setprop ro.input.fov_x_scale ${trick_val}" "setprop ro.input.fov_y_scale ${trick_val}" "settings put system pointer_speed 1"
        "setprop debug.sf.vsync_reactor_ignore_present_fences 1"
    )
    tzk_run_batch "$(tr_msg "M09")" "${cmds[@]}"
}

rodar_m10_toque_240hz() {
    local cmds=("getevent -p | head -n 30" "dumpsys input | head -n 25" "setprop touch.sampling_rate 240" "setprop vendor.touch.sample_rate 240" "setprop touch.response_boost 1" "setprop touch.latency_reduction 1" "setprop persist.sys.touch_boost 1")
    tzk_run_batch "$(tr_msg "M10")" "${cmds[@]}"
}

rodar_m11_motor_ppi_guru() {
    local cmds=(
        "wm size" "wm density" "dumpsys display | grep -i density" "dumpsys display | grep -i size"
        "settings get secure display_density_forced" "settings get system font_scale" "settings put system font_scale 1.0"
        "setprop persist.tzk.ppi.keep_native 1" "setprop persist.tzk.ppi.keep_dpi 1" "setprop persist.sys.ui.hw 1"
        "setprop debug.hwui.renderer skiagl" "setprop debug.hwui.use_buffer_age true" "setprop debug.hwui.skip_empty_damage true"
        "setprop debug.hwui.overdraw false" "setprop debug.sf.hw 1" "setprop debug.sf.latch_unsignaled 1"
        "cmd game mode performance com.dts.freefireth" "cmd game mode performance com.dts.freefiremax"
    )
    tzk_run_batch "$(tr_msg "M11")" "${cmds[@]}"
}

rodar_m12_tela_x86() {
    local raw_size raw_dens nat_res nat_w nat_h nat_dpi
    raw_size="$(tzk_run_cmd_out "wm size")"
    raw_dens="$(tzk_run_cmd_out "wm density")"

    nat_res="$(printf "%s
" "$raw_size" | awk -F': ' '/Physical size/{print $2}' | tail -n 1)"
    [[ -z "$nat_res" ]] && nat_res="$(printf "%s
" "$raw_size" | awk -F': ' '{print $2}' | tail -n 1)"
    [[ -z "$nat_res" ]] && nat_res="1080x2400"

    nat_w="${nat_res%x*}"
    nat_h="${nat_res#*x}"
    [[ ! "$nat_w" =~ ^[0-9]+$ ]] && nat_w=1080
    [[ ! "$nat_h" =~ ^[0-9]+$ ]] && nat_h=2400

    nat_dpi="$(printf "%s
" "$raw_dens" | awk -F': ' '/Physical density/{print $2}' | tail -n 1)"
    [[ -z "$nat_dpi" ]] && nat_dpi="$(printf "%s
" "$raw_dens" | awk -F': ' '{print $2}' | tail -n 1)"
    [[ ! "$nat_dpi" =~ ^[0-9]+$ ]] && nat_dpi=420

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
    printf "  %b📱 LEITURA DO DISPOSITIVO + TOP 5 RESOLUÇÕES%b
" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %bAparelho: %s | Nativa: %s | DPI Base: %s%b
" "$COR_LETRA_OP" "$TZK_MODELO" "$nat_res" "$nat_dpi" "$COR_RESET"
    for i in 0 1 2 3 4; do
        printf "  %b[%d]%b %b%-11s (%-16s | DPI %s)%b
" "$COR_DESTAQUE" "$((i + 1))" "$COR_RESET" "$COR_LETRA_OP" "${sug_res[$i]}" "${labels[$i]}" "${sug_dpi[$i]}" "$COR_RESET"
    done
    printf "  %b[6]%b %bRestaurar resolução e DPI nativos (%s / %s dpi)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$nat_res" "$nat_dpi" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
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
        *) echo "$(tr_msg "ERR_INVALID")" ;;
    esac
}

rodar_m13_segredinho_bbs() {
    local cmds=(
        "dumpsys display | head -n 20" "dumpsys SurfaceFlinger --latency" "dumpsys SurfaceFlinger --displays"
        "dumpsys gfxinfo com.dts.freefireth" "dumpsys gfxinfo com.dts.freefiremax" "dumpsys input | head -n 20"
        "getevent -p | head -n 20" "cat /proc/meminfo | head -n 10" "cat /proc/pressure/memory 2>/dev/null || true"
        "getprop ro.hardware.vulkan" "getprop ro.hardware.egl" "getprop debug.hwui.renderer" "getprop ro.soc.model"
    )
    tzk_run_batch "$(tr_msg "M13")" "${cmds[@]}"
}

rodar_m14_controle_ram() {
    local cmds=(
        "pm trim-caches 999999M" "settings put global low_ram_prop_override 0" "setprop ro.config.low_ram false"
        "setprop persist.sys.max_cached_processes 64" "setprop ro.vendor.use_skia_cache true" "setprop persist.sys.dalvik.vm.lib.2 libart.so"
        "setprop dalvik.vm.heapgrowthlimit 512m" "setprop dalvik.vm.heapsize 768m" "setprop dalvik.vm.usejit 1"
        "setprop dalvik.vm.usejitprofiles 1" "setprop persist.sys.purgeable_assets 1"
        "rm -rf /sdcard/Download/*.tmp /sdcard/temp/* /sdcard/tmp/* 2>/dev/null || true"
    )
    tzk_run_batch "$(tr_msg "M14")" "${cmds[@]}"
}

rodar_m15_status_adb() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b🔌 PAREAMENTO AUTOMÁTICO ADB + LEITURA SILENCIOSA%b
" "$COR_DESTAQUE" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %bParear dispositivo automático + ler + limpar em silêncio%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %bLer dispositivo + limpeza silenciosa (já pareado)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %bVer status completo do ADB e do aparelho%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "  Escolha [0-3]: " a_op

    case "$a_op" in
        1)
            tzk_parear_e_ler_adb
            ;;
        2)
            tzk_exigir_pareamento_adb || return 1
            tzk_leitura_silenciosa_pos_pareio
            printf "  [38;5;48m[✓][0m Leitura silenciosa concluída (%s | %s) e lixo limpo.
" "$TZK_MODELO" "${TZK_DEV_RES:-nativa}"
            ;;
        3)
            tzk_exigir_pareamento_adb || return 1
            local cmds=("getprop ro.build.version.sdk" "getprop ro.build.version.release" "getprop ro.product.model" "settings get global adb_enabled" "id" "whoami")
            tzk_run_batch "$(tr_msg "M15")" "${cmds[@]}"
            ;;
        0) return 0 ;;
        *) echo "$(tr_msg "ERR_INVALID")" ;;
    esac
}

rodar_m16_dados_aparelho() {
    local cmds=("getprop ro.product.manufacturer" "getprop ro.product.model" "getprop ro.build.version.release" "getprop ro.build.version.sdk" "getprop ro.hardware" "getprop ro.soc.model" "uname -m" "awk '/MemTotal/{print \$2}' /proc/meminfo" "wm size" "wm density" "df -h /data | tail -n 1")
    tzk_run_batch "$(tr_msg "M16")" "${cmds[@]}"
}

rodar_m17_rede_ip() {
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
    # Apaga logs da bugreport e executa limpeza profunda de buffers/dumps/caches via ADB
    local cmds=(
        "logcat -b all -c"
        "logcat -c"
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
    rm -rf "${TZK_LOG_DIR}"/*.log "${TZK_LOG_DIR}"/*.old 2>/dev/null || true
    tzk_run_batch "$(tr_msg "M19")" "${cmds[@]}"
}

menu_idiomas_interativo() {
    while true; do
        echo ""
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b%s%b — %s: %b%s%b
" "$COR_DESTAQUE" "$(tr_msg "LANG_TITLE")" "$COR_RESET" "$(tr_msg "LANG_ACTIVE")" "$COR_DESTAQUE" "$TZK_LANG" "$COR_RESET"
        linha_borda "rounded" "$TZK_LARGURA_PAINEL"
        printf "  %b[1]%b %bPortuguês Brasileiro (pt-BR)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[2]%b %bEnglish (en-US)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[3]%b %bEspañol (es-ES)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[4]%b %bAdicionar / Ativar novo idioma (.lang)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "> " l_op
        case "$l_op" in
            1) TZK_LANG="pt-BR"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")
" "$TZK_LANG" ;;
            2) TZK_LANG="en-US"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")
" "$TZK_LANG" ;;
            3) TZK_LANG="es-ES"; salvar_preferencias; printf "$(tr_msg "LANG_APPLIED")
" "$TZK_LANG" ;;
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
                printf "$(tr_msg "LANG_ADD_OK")
" "$TZK_LANG"
                ;;
            0) break ;;
            *) echo "$(tr_msg "ERR_INVALID")" ;;
        esac
    done
}

menu_personalizacao_interativo() {
    # Somente você (com seu PIN pessoal) acessa esta personalização clean
    tzk_verificar_dono_personalizacao || return 1

    local draft_modo="$TZK_TEMA_MODO"
    local draft_accent="$TZK_ACCENT_ID"
    local draft_borda="$TZK_BORDA_ESTILO"
    local draft_largura="$TZK_LARGURA_PAINEL"
    local draft_sub="$TZK_MOSTRAR_SUBTITULO"
    local draft_clear="$TZK_LIMPAR_TELA"
    local draft_compat="$TZK_MOSTRAR_COMPAT"

    while true; do
        local prev_num="[38;5;141m" prev_txt="[38;5;183m"
        case "$draft_accent" in
            violet)   prev_num="[38;5;141m"; prev_txt="[38;5;183m" ;;
            lavender) prev_num="[38;5;183m"; prev_txt="[38;5;225m" ;;
            orchid)   prev_num="[38;5;177m"; prev_txt="[38;5;219m" ;;
            plum)     prev_num="[38;5;135m"; prev_txt="[38;5;177m" ;;
            iris)     prev_num="[38;5;105m"; prev_txt="[38;5;147m" ;;
            amethyst) prev_num="[38;5;171m"; prev_txt="[38;5;183m" ;;
        esac

        echo ""
        linha_borda "$draft_borda" "$draft_largura"
        printf "  %b✦ PREVIEW CLEAN (%s • %s • %s)%b
" "$prev_num" "$draft_accent" "$draft_borda" "$draft_largura" "$COR_RESET"
        printf "  %b[01]%b %b%s%b   %b[19]%b %b%s%b
" "$prev_num" "$COR_RESET" "$prev_txt" "$(tr_msg "M01")" "$COR_RESET" "$prev_num" "$COR_RESET" "$prev_txt" "$(tr_msg "M19")" "$COR_RESET"
        linha_borda "$draft_borda" "$draft_largura"
        printf "  %b%s%b
" "$COR_DESTAQUE" "$(tr_msg "CUST_TITLE")" "$COR_RESET"
        printf "  %b[1]%b %bTom de Roxo: violet / lavender / orchid / plum / iris / amethyst (atual: %s)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_accent" "$COR_RESET"
        printf "  %b[2]%b %bBorda Clean: rounded / double / heavy / ascii (atual: %s)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_borda" "$COR_RESET"
        printf "  %b[3]%b %bLargura do Painel [56-78] (atual: %s)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_largura" "$COR_RESET"
        printf "  %b[4]%b %bSubtítulo & Status [1/0] (atual: %s)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$draft_sub" "$COR_RESET"
        printf "  %b[5]%b %bIdioma (atual: %s)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$TZK_LANG" "$COR_RESET"
        printf "  %b[6]%b %bRedefinir meu PIN pessoal%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[7]%b %bAPLICAR E SALVAR%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[8]%b %bRESTAURAR PADRÃO CLEAN%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
        read -r -p "> " p_op
        case "$p_op" in
            1)
                read -r -p "Tom (violet/lavender/orchid/plum/iris/amethyst): " c_in
                case "$c_in" in
                    violet|lavender|orchid|plum|iris|amethyst) draft_accent="$c_in" ;;
                    *) echo "$(tr_msg "ERR_INVALID")" ;;
                esac
                ;;
            2)
                read -r -p "Borda (rounded/double/heavy/ascii): " b_in
                case "$b_in" in
                    rounded|double|heavy|ascii) draft_borda="$b_in" ;;
                    *) echo "$(tr_msg "ERR_INVALID")" ;;
                esac
                ;;
            3)
                read -r -p "Largura [56-78]: " w_in
                if [[ "$w_in" =~ ^[0-9]+$ ]] && (( w_in >= 56 && w_in <= 78 )); then
                    draft_largura="$w_in"
                else
                    echo "$(tr_msg "ERR_INVALID")"
                fi
                ;;
            4) [[ "$draft_sub" == "1" ]] && draft_sub="0" || draft_sub="1" ;;
            5) menu_idiomas_interativo ;;
            6)
                read -r -s -p "Novo PIN pessoal: " novo_pin
                echo ""
                if [[ -n "$novo_pin" ]]; then
                    tzk_sha256 "$novo_pin" > "$TZK_OWNER_PIN_FILE"
                    printf "  [38;5;48m[✓] PIN atualizado.[0m
"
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
                printf "$(tr_msg "CUST_APPLIED")
" "$TZK_CONF_FILE"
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
            *) echo "$(tr_msg "ERR_INVALID")" ;;
        esac
    done
}

rodar_m20_ajustes_tzk() {
    echo ""
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b%s%b
" "$COR_DESTAQUE" "$(tr_msg "M20")" "$COR_RESET"
    linha_borda "rounded" "$TZK_LARGURA_PAINEL"
    printf "  %b[1]%b %bFazer backup (exige ADB pareado)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[2]%b %bRestaurar último backup (exige ADB pareado)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[3]%b %bAplicar pacote global (exige ADB pareado)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[4]%b %bIdiomas (i18n)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[5]%b %bPersonalização Exclusiva (PIN do Dono)%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    printf "  %b[0]%b %bVoltar%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$COR_RESET"
    read -r -p "> " s_op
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
            printf "%s
" "$snap" > "${TZK_BACKUP_DIR}/ultimo.txt"
            printf "$(tr_msg "BACKUP_OK")
" "$snap"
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
            printf "$(tr_msg "RESTORE_OK")
" "$snap"
            tzk_log "RESTORE" "$snap"
            ;;
        3)
            tzk_exigir_pareamento_adb || return 1
            tzk_run_batch "$(tr_msg "M20")" "${TZK_CODIGOS_GLOBAIS[@]}"
            ;;
        4) menu_idiomas_interativo ;;
        5) menu_personalizacao_interativo ;;
        0) return 0 ;;
        *) echo "$(tr_msg "ERR_INVALID")" ;;
    esac
}

rodar_m21_sair() {
    tr_msg "EXIT_MSG"; echo ""
    tzk_log "SAIR" "Encerrado"
    exit 0
}

tzk_status_adb_curto() {
    if tzk_adb_connected; then
        printf "[38;5;48m● ADB PAREADO[0m"
    else
        printf "[38;5;177m○ PAREAMENTO OBRIGATÓRIO[0m"
    fi
}

menu_principal_tzk() {
    carregar_preferencias
    aplicar_paleta_visual

    while true; do
        [[ "${TZK_LIMPAR_TELA:-1}" == "1" ]] && { clear 2>/dev/null || true; }
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "  %b✦ %s%b %b[%s]%b
" "$COR_DESTAQUE" "$(tr_msg "TITLE_MAIN")" "$COR_RESET" "$COR_LETRA_OP" "$TZK_LANG" "$COR_RESET"
        if [[ "$TZK_MOSTRAR_SUBTITULO" == "1" ]]; then
            printf "  %b%s%b  •  %b  •  %b%s%b
"                 "$COR_LETRA_OP" "$TZK_MODELO" "$COR_RESET" "$(tzk_status_adb_curto)" "$COR_DESTAQUE" "$TZK_ACCENT_ID" "$COR_RESET"
        fi
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"

        printf "  %b▸ FPS & GRÁFICOS%b
" "$COR_SECAO" "$COR_RESET"
        printf "  %b[01]%b %b%-26s%b %b[02]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M01")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M02")" "$COR_RESET"
        printf "  %b[03]%b %b%-26s%b %b[04]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M03")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M04")" "$COR_RESET"
        printf "  %b[05]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M05")" "$COR_RESET"

        printf "  %b▸ TOQUE & SENSIBILIDADE%b
" "$COR_SECAO" "$COR_RESET"
        printf "  %b[06]%b %b%-26s%b %b[07]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M06")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M07")" "$COR_RESET"
        printf "  %b[08]%b %b%-26s%b %b[09]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M08")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M09")" "$COR_RESET"
        printf "  %b[10]%b %b%-26s%b %b[11]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M10")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M11")" "$COR_RESET"

        printf "  %b▸ SISTEMA, TELA & LOGS%b
" "$COR_SECAO" "$COR_RESET"
        printf "  %b[12]%b %b%-26s%b %b[13]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M12")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M13")" "$COR_RESET"
        printf "  %b[14]%b %b%-26s%b %b[15]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M14")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M15")" "$COR_RESET"
        printf "  %b[16]%b %b%-26s%b %b[17]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M16")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M17")" "$COR_RESET"
        printf "  %b[18]%b %b%-26s%b %b[19]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M18")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M19")" "$COR_RESET"

        printf "  %b▸ CONFIGURAÇÃO%b
" "$COR_SECAO" "$COR_RESET"
        printf "  %b[20]%b %b%-26s%b %b[21]%b %b%s%b
" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M20")" "$COR_RESET" "$COR_DESTAQUE" "$COR_RESET" "$COR_LETRA_OP" "$(tr_msg "M21")" "$COR_RESET"

        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "%b" "$COR_LETRA_OP"
        read -r -p "$(tr_msg "PROMPT_MENU")" op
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
            11)    tzk_exigir_pareamento_adb && rodar_m11_motor_ppi_guru ;;
            12)    tzk_exigir_pareamento_adb && rodar_m12_tela_x86 ;;
            13)    tzk_exigir_pareamento_adb && rodar_m13_segredinho_bbs ;;
            14)    tzk_exigir_pareamento_adb && rodar_m14_controle_ram ;;
            15)    rodar_m15_status_adb ;;
            16)    tzk_exigir_pareamento_adb && rodar_m16_dados_aparelho ;;
            17)    tzk_exigir_pareamento_adb && rodar_m17_rede_ip ;;
            18)    tzk_exigir_pareamento_adb && rodar_m18_diagnostico_jogo ;;
            19)    tzk_exigir_pareamento_adb && rodar_m19_limpar_bugreport_logs ;;
            20)    rodar_m20_ajustes_tzk ;;
            21)    rodar_m21_sair ;;
            *)     echo "$(tr_msg "ERR_INVALID")" ;;
        esac

        echo ""
        read -r -p "$(tr_msg "PRESS_ENTER")" _
    done
}

TZK_VERSION="v10.0.0-clean-violet-mandatory-adb"

tzk_show_help() {
    cat <<EOF
TZK ADB ${TZK_VERSION} — Clean Aesthetic Purple Edition

Uso:
  bash $(basename "$0") [opção]

Opções:
  -h, --help       Mostra esta ajuda e sai
  -v, --version    Exibe a versão atual do script
  --check-env      Verifica ambiente (SHELL, HOME, modelo, adb)
  --reset-ui       Restaura configurações visuais clean padrão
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
        cat > "${HOME}/TZK-ADB/tzk_ui.conf" <<EOF
TZK_LANG="pt-BR"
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
