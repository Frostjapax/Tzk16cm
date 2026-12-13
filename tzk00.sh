#!/usr/bin/env bash
set -u

# ==============================================================================
# TZK ADB v7 — DEVELOPER SUITE (ARQUITETURA ORGANIZADA + QA + PERSONALIZAÇÃO)
# - Painel solo com 20 opções sequenciais (01 a 20), sem Painel Administrativo
# - Sistema de idiomas dinâmico (pt-BR, en-US, es-ES + idiomas .lang)
# - Personalização completa com pré-visualização ao vivo e persistência
# - Indicadores de compatibilidade ([VERDE] / [AMARELO] / [VERMELHO])
# ==============================================================================

HOME="${HOME:-/tmp}"
TZK_HOME="${HOME}/TZK-ADB"
TZK_BACKUP_DIR="${TZK_HOME}/backups"
TZK_LOG_DIR="${TZK_HOME}/logs"
TZK_LANG_DIR="${TZK_HOME}/locales"
TZK_CONF_FILE="${TZK_HOME}/tzk_ui.conf"
TZK_LOG_FILE="${TZK_LOG_DIR}/tzk_adb.log"
TZK_ADMIN_HASH_FILE="${TZK_HOME}/.owner_admin.sha256"

mkdir -p "$TZK_HOME" "$TZK_BACKUP_DIR" "$TZK_LOG_DIR" "$TZK_LANG_DIR"

TZK_MODELO="$(getprop ro.product.model 2>/dev/null || true)"
[[ -z "$TZK_MODELO" ]] && TZK_MODELO="$(uname -m 2>/dev/null || echo "Android")"

# Preferências padrão (preservadas se já existirem em tzk_ui.conf)
TZK_LANG="pt-BR"
TZK_TEMA_MODO="dark"          # dark | light
TZK_ACCENT_ID="purple"        # purple | pink | cyan | emerald | amber | crimson
TZK_BORDA_ESTILO="double"     # double | heavy | rounded | ascii
TZK_LARGURA_PAINEL="64"       # 52 a 78
TZK_MOSTRAR_SUBTITULO="1"    # 1 | 0
TZK_LIMPAR_TELA="1"          # 1 | 0
TZK_MOSTRAR_COMPAT="1"       # 1 | 0

declare -A TZK_I18N_PT_BR=(
    ["TITLE_MAIN"]="TZK ADB — PAINEL DE OTIMIZAÇÃO"
    ["PROMPT_MENU"]="Escolha a opção [01-20]: "
    ["ERR_INVALID"]="[!] Opção inválida. Digite um número de 01 a 20."
    ["PRESS_ENTER"]="Pressione ENTER para voltar ao menu..."
    ["APPLIED_FMT"]="[+] %s aplicado (%d comandos processados)."
    ["BACKUP_OK"]="[+] Backup salvo em %s."
    ["BACKUP_NONE"]="[!] Nenhum backup encontrado."
    ["RESTORE_OK"]="[+] Backup restaurado (%s)."
    ["EXIT_MSG"]="[+] TZK ADB encerrado."
    ["LANG_TITLE"]="SISTEMA DE IDIOMAS (i18n DINÂMICO)"
    ["LANG_ACTIVE"]="Idioma ativo agora"
    ["LANG_APPLIED"]="[+] Idioma alterado e salvo automaticamente: %s"
    ["LANG_ADD_OK"]="[+] Novo idioma cadastrado e ativado: %s"
    ["CUST_TITLE"]="PERSONALIZAÇÃO DO PAINEL (AO VIVO + PERSISTENTE)"
    ["CUST_APPLIED"]="[+] Personalização aplicada e salva em %s."
    ["CUST_RESET"]="[+] Aparência restaurada ao padrão (Escuro + Roxo Neon)."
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
    ["M12"]="Tela X86"
    ["M13"]="Segredinho BBS"
    ["M14"]="Controle de RAM"
    ["M15"]="Status do ADB"
    ["M16"]="Dados do Aparelho"
    ["M17"]="Rede e IP"
    ["M18"]="Diagnóstico do Jogo"
    ["M19"]="Ajustes do TZK"
    ["M20"]="Sair"
)

declare -A TZK_I18N_EN_US=(
    ["TITLE_MAIN"]="TZK ADB — OPTIMIZATION PANEL"
    ["PROMPT_MENU"]="Choose an option [01-20]: "
    ["ERR_INVALID"]="[!] Invalid option. Enter a number from 01 to 20."
    ["PRESS_ENTER"]="Press ENTER to return to the menu..."
    ["APPLIED_FMT"]="[+] %s applied (%d commands processed)."
    ["BACKUP_OK"]="[+] Backup saved to %s."
    ["BACKUP_NONE"]="[!] No backup found."
    ["RESTORE_OK"]="[+] Backup restored (%s)."
    ["EXIT_MSG"]="[+] TZK ADB closed."
    ["LANG_TITLE"]="LANGUAGE SYSTEM (DYNAMIC i18n)"
    ["LANG_ACTIVE"]="Active language"
    ["LANG_APPLIED"]="[+] Language switched and saved automatically: %s"
    ["LANG_ADD_OK"]="[+] Custom language registered and activated: %s"
    ["CUST_TITLE"]="PANEL CUSTOMIZATION (LIVE PREVIEW + PERSISTENT)"
    ["CUST_APPLIED"]="[+] Customization applied and saved to %s."
    ["CUST_RESET"]="[+] Appearance reset to default (Dark + Neon Purple)."
    ["M01"]="FF FPS Statistics"
    ["M02"]="GPU + FPS Synchronization"
    ["M03"]="Hz + FPS Synchronization"
    ["M04"]="Free Fire Massinha"
    ["M05"]="FPS Booster"
    ["M06"]="Touch Calibration"
    ["M07"]="Touch Response"
    ["M08"]="X/Y Sensitivity"
    ["M09"]="Display Dragsmith"
    ["M10"]="240Hz Touch"
    ["M11"]="PPI Guru Engine"
    ["M12"]="X86 Display"
    ["M13"]="Segredinho BBS"
    ["M14"]="RAM Management"
    ["M15"]="ADB Status"
    ["M16"]="Device Info"
    ["M17"]="Network & IP"
    ["M18"]="Game Diagnostics"
    ["M19"]="TZK Settings"
    ["M20"]="Exit"
)

declare -A TZK_I18N_ES_ES=(
    ["TITLE_MAIN"]="TZK ADB — PANEL DE OPTIMIZACIÓN"
    ["PROMPT_MENU"]="Elige una opción [01-20]: "
    ["ERR_INVALID"]="[!] Opción inválida. Escribe un número del 01 al 20."
    ["PRESS_ENTER"]="Presiona ENTER para volver al menú..."
    ["APPLIED_FMT"]="[+] %s aplicado (%d comandos procesados)."
    ["BACKUP_OK"]="[+] Respaldo guardado en %s."
    ["BACKUP_NONE"]="[!] No se encontró ningún respaldo."
    ["RESTORE_OK"]="[+] Respaldo restaurado (%s)."
    ["EXIT_MSG"]="[+] TZK ADB cerrado."
    ["LANG_TITLE"]="SISTEMA DE IDIOMAS (i18n DINÁMICO)"
    ["LANG_ACTIVE"]="Idioma activo"
    ["LANG_APPLIED"]="[+] Idioma cambiado y guardado automáticamente: %s"
    ["LANG_ADD_OK"]="[+] Nuevo idioma registrado y activado: %s"
    ["CUST_TITLE"]="PERSONALIZACIÓN DEL PANEL (VISTA PREVIA + PERSISTENTE)"
    ["CUST_APPLIED"]="[+] Personalización aplicada y guardada en %s."
    ["CUST_RESET"]="[+] Apariencia restablecida por defecto (Oscuro + Morado Neón)."
    ["M01"]="Estadísticas de FPS de FF"
    ["M02"]="Sincronía GPU + FPS"
    ["M03"]="Sincronía Hz + FPS"
    ["M04"]="Massinha de Free Fire"
    ["M05"]="Booster de FPS"
    ["M06"]="Calibración Táctil"
    ["M07"]="Respuesta Táctil"
    ["M08"]="Sensibilidad X e Y"
    ["M09"]="Dragsmith en Pantalla"
    ["M10"]="Toque 240Hz"
    ["M11"]="Motor PPI Guru"
    ["M12"]="Pantalla X86"
    ["M13"]="Segredinho BBS"
    ["M14"]="Control de RAM"
    ["M15"]="Estado de ADB"
    ["M16"]="Datos del Dispositivo"
    ["M17"]="Red e IP"
    ["M18"]="Diagnóstico del Juego"
    ["M19"]="Ajustes de TZK"
    ["M20"]="Salir"
)

declare -A TZK_I18N_CUSTOM=()

tr_msg() {
    local key="$1"
    case "$TZK_LANG" in
        pt-BR)
            printf "%s" "${TZK_I18N_PT_BR[$key]:-${TZK_I18N_CUSTOM[$key]:-$key}}"
            ;;
        en-US)
            printf "%s" "${TZK_I18N_EN_US[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}"
            ;;
        es-ES)
            printf "%s" "${TZK_I18N_ES_ES[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}"
            ;;
        *)
            printf "%s" "${TZK_I18N_CUSTOM[$key]:-${TZK_I18N_PT_BR[$key]:-$key}}"
            ;;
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
COR_BORDA=""

aplicar_paleta_visual() {
    case "$TZK_ACCENT_ID" in
        purple)  COR_DESTAQUE="\033[38;5;165m" ;;
        pink)    COR_DESTAQUE="\033[38;5;213m" ;;
        cyan)    COR_DESTAQUE="\033[38;5;51m"  ;;
        emerald) COR_DESTAQUE="\033[38;5;48m"  ;;
        amber)   COR_DESTAQUE="\033[38;5;214m" ;;
        crimson) COR_DESTAQUE="\033[38;5;196m" ;;
        *)       COR_DESTAQUE="\033[38;5;165m" ;;
    esac

    if [[ "$TZK_TEMA_MODO" == "light" ]]; then
        COR_FUNDO="\033[48;5;255m"
        COR_TEXTO="\033[38;5;232m"
        COR_BORDA="\033[38;5;90m"
    else
        COR_FUNDO="\033[48;5;234m"
        COR_TEXTO="\033[38;5;255m"
        COR_BORDA="\033[38;5;54m"
    fi
}

linha_borda() {
    local tipo="${1:-$TZK_BORDA_ESTILO}"
    local largura="${2:-$TZK_LARGURA_PAINEL}"
    local ch_esq="═" ch_meio="═" ch_dir="═"

    case "$tipo" in
        heavy)   ch_esq="┏"; ch_meio="━"; ch_dir="┓" ;;
        rounded) ch_esq="╭"; ch_meio="─"; ch_dir="╮" ;;
        ascii)   ch_esq="+"; ch_meio="-"; ch_dir="+" ;;
        *)       ch_esq="╔"; ch_meio="═"; ch_dir="╗" ;;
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
        printf "%s" "$1" | cksum | awk '{print $1}'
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
    printf "\r  %b[%s%s]%b %3d%%  %s" "$COR_DESTAQUE" "$bar_fill" "$bar_emp" "$COR_RESET" "$pct" "$msg"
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
        sh -c "$cmd" >/dev/null 2>&1
        return $?
    fi
}

tzk_run_cmd() {
    tzk_run_cmd_checked "$1" || true
}

tzk_compat_badge() {
    [[ "${TZK_MOSTRAR_COMPAT:-1}" != "1" ]] && return 0
    local ok_cnt="${1:-0}"
    local total_cnt="${2:-0}"
    if tzk_adb_connected; then
        if (( ok_cnt == total_cnt && total_cnt > 0 )); then
            printf "  \033[38;5;48m[VERDE]\033[0m Compatibilidade confirmada: %d/%d comandos executados via ADB.\n" "$ok_cnt" "$total_cnt"
        elif (( ok_cnt > 0 )); then
            printf "  \033[38;5;214m[AMARELO]\033[0m Parcial (%d/%d via ADB): alguns parâmetros exigem root ou bloqueio OEM.\n" "$ok_cnt" "$total_cnt"
        else
            printf "  \033[38;5;196m[VERMELHO]\033[0m Restrito (0/%d): comando bloqueado pelo Android/OEM ou permissão.\n" "$total_cnt"
        fi
    else
        printf "  \033[38;5;214m[AMARELO]\033[0m ADB não conectado (shell local: %d/%d aplicáveis sem ADB/root).\n" "$ok_cnt" "$total_cnt"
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
    "setprop debug.cpucore.max 1"
    "setprop debug.cpucore.min 0"
    "echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
    "echo performance > /sys/devices/system/cpu/cpu1/cpufreq/scaling_governor"
    "echo performance > /sys/devices/system/cpu/cpu2/cpufreq/scaling_governor"
    "echo performance > /sys/devices/system/cpu/cpu3/cpufreq/scaling_governor"
    "echo 0 > /proc/sys/kernel/random/read_wakeup_threshold"
    "echo 0 > /proc/sys/kernel/random/write_wakeup_threshold"
    "sync"
    "echo 3 > /proc/sys/vm/drop_caches"
    "echo 200 > /proc/sys/vm/vfs_cache_pressure"
    "echo 10 > /proc/sys/vm/dirty_background_ratio"
    "echo 50 > /proc/sys/vm/dirty_ratio"
    "settings put system peak_refresh_rate 120.0"
    "settings put system min_refresh_rate 120.0"
    "settings put secure long_press_timeout 250"
    "settings put system pointer_speed 1"
    "cmd package compile -m speed-profile -a"
    "cmd package bg-dexopt-job"
    "input keyevent 26"
    "input keyevent 82"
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
    linha_borda "rounded" 62
    printf "  %b%s — MODO GRÁFICO + DOWNSCALE + ANGLE%b\n" "$COR_DESTAQUE" "$(tr_msg "M04")" "$COR_RESET"
    linha_borda "rounded" 62
    echo "  [1] 100% Massinha Extrema (LOD 4 + Escala 0.45x + ANGLE)"
    echo "  [2] 50%  Massinha Equilibrada (LOD 2 + Escala 0.65x + ANGLE)"
    echo "  [3] 20%  Massinha Leve / Nítida (LOD 1 + Escala 0.80x + ANGLE)"
    echo "  [4] Restaurar Gráfico Original (Desativar Massinha / Escala 1.0)"
    echo "  [0] Voltar"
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

    # Aplica em AMBOS os pacotes (Free Fire Normal e Free Fire MAX)
    # 1) ANGLE Driver + Texture LOD Offset (sem duplicar offset fixo)
    # 2) Android 12+ Game Mode / Game Overlay Downscale (funciona via ADB sem root!)
    # 3) Otimizações de pipeline gráfico e redução de overdraw/MSAA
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

    # Verificação real pós-aplicação
    local drv_pkgs drv_vals
    drv_pkgs="$(tzk_run_cmd_out "settings get global angle_gl_driver_selection_pkgs")"
    drv_vals="$(tzk_run_cmd_out "settings get global angle_gl_driver_selection_values")"
    if [[ "$drv_pkgs" == *"freefire"* && "$drv_vals" == *"angle"* ]]; then
        printf "  \033[38;5;48m[VERDE]\033[0m ANGLE Driver ativo para: %s (Escala: %sx | %s)\n" "$drv_pkgs" "$scale_ratio" "$lod_val"
        echo "  [i] Feche o Free Fire completamente (forçar parada) e abra de novo para carregar as texturas reduzidas."
    else
        printf "  \033[38;5;214m[AMARELO]\033[0m Conecte o ADB (Sem Fio ou USB) para gravar angle_gl_driver e downscaleFactor=%sx no Android.\n" "$scale_ratio"
    fi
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
        "settings put global zen_mode 0" "settings put global emergency_tone 0" "settings put global debug_app \"\""
        "settings put global wait_for_debugger 0" "settings put global strict_mode_visual 0" "settings put global compatibility_mode 1"
        "settings put global app_idle_constants _" "settings put global backup_enabled 0" "settings put global carrier_apps_handled 1"
        "settings put global development_settings_enabled 1" "settings put global usb_mass_storage_enabled 0" "settings put global wifi_scan_throttle_enabled 0"
        "settings put global ble_scan_always_enabled 0" "settings put global activity_manager_constants _" "settings put global background_check_results _"
        "settings put global network_recommendations_package \"\"" "settings put global use_open_wifi_package \"\"" "settings put global multi_cb_enabled 0"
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
        "echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
        "echo performance > /sys/devices/system/cpu/cpu1/cpufreq/scaling_governor"
        "echo performance > /sys/devices/system/cpu/cpu2/cpufreq/scaling_governor"
        "echo performance > /sys/devices/system/cpu/cpu3/cpufreq/scaling_governor"
        "echo 1 > /sys/devices/system/cpu/cpu0/online"
        "echo 1 > /sys/devices/system/cpu/cpu1/online"
        "echo 1 > /sys/devices/system/cpu/cpu2/online"
        "echo 1 > /sys/devices/system/cpu/cpu3/online"
        "setprop persist.sys.cpu.boost 1" "setprop sys.use_fifo_priority 1" "setprop persist.sys.perf.profile 1"
        "setprop vendor.perf.profile 1" "setprop vendor.power.profile performance" "setprop ro.config.hw_power_mode 1"
        "setprop ro.vendor.use_perf_lock 1" "setprop ro.config.perf_boost 1" "setprop sys.io.scheduler bfq"
        "echo 0 > /sys/block/mmcblk0/queue/rotational" "echo 128 > /sys/block/mmcblk0/queue/read_ahead_kb"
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
        "setprop debug.hwui.layer_cache_size 48" "setprop debug.hwui.texture_cache_size 72" "setprop debug.hwui.path_cache_size 32"
        "setprop debug.hwui.shape_cache_size 4" "setprop debug.hwui.fbo_cache_size 16" "setprop debug.hwui.drop_shadow_cache_size 6"
        "setprop debug.hwui.gradient_cache_size 1" "setprop debug.sf.layer_culling 1" "setprop debug.sf.predict_present_time 1"
        "setprop debug.sf.disable_passes 0" "setprop debug.sf.high_speed_video_processing 1" "setprop debug.sf.early_phase_offset_ns -1200000"
        "setprop debug.sf.early_gl_phase_offset_ns -3000000" "setprop debug.sf.early_app_phase_offset_ns -1500000" "setprop debug.sf.phase_offset_threshold_ns 10000000"
        "setprop debug.hwui.profile false" "setprop debug.hwui.show_overdraw false" "setprop debug.hwui.skia_use_perfetto false"
        "setprop debug.hwui.print_profile_swaps false" "setprop debug.egl.profiler 0" "setprop debug.sf.showfps 0"
        "setprop debug.sf.enable_hwc_vds 0" "setprop debug.hwui.layers_max_cache_bytes 20971520" "setprop debug.egl.max_interval 1"
        "setprop debug.egl.min_interval 1" "setprop debug.sf.frame_rate_multiple_threshold 120" "setprop debug.sf.treat_1080p_as_high_fps 1"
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
        "dumpsys window displays | grep -i density" "dumpsys window displays | grep -i cur" "settings get secure display_density_forced"
        "settings get system font_scale" "settings put system font_scale 1.0" "setprop persist.tzk.ppi.keep_native 1"
        "setprop persist.tzk.ppi.keep_dpi 1" "setprop persist.sys.ui.hw 1" "setprop debug.hwui.renderer skiagl"
        "setprop debug.hwui.use_buffer_age true" "setprop debug.hwui.skip_empty_damage true" "setprop debug.hwui.overdraw false"
        "setprop debug.sf.hw 1" "setprop debug.sf.latch_unsignaled 1" "setprop debug.sf.enable_gl_backpressure 0"
        "setprop debug.egl.swapinterval 1" "settings put global window_animation_scale 0.5" "settings put global transition_animation_scale 0.5"
        "settings put global animator_duration_scale 0.5" "cmd game mode performance com.dts.freefireth" "cmd game mode performance com.dts.freefiremax"
    )
    tzk_run_batch "$(tr_msg "M11")" "${cmds[@]}"
}

rodar_m12_tela_x86() {
    local cmds=(
        "dumpsys display | head -n 25" "dumpsys SurfaceFlinger --displays" "dumpsys SurfaceFlinger --latency"
        "wm size" "wm density" "getprop ro.sf.lcd_density" "getprop debug.sf.hw" "getprop debug.sf.latch_unsignaled"
        "getprop debug.sf.disable_backpressure" "getprop debug.sf.enable_gl_backpressure" "getprop debug.hwui.renderer"
        "getprop debug.hwui.use_buffer_age" "getprop debug.hwui.skip_empty_damage" "getprop debug.egl.swapinterval"
        "getprop ro.hardware.vulkan" "getprop ro.hardware.egl" "settings get system peak_refresh_rate"
        "settings get system min_refresh_rate" "setprop debug.sf.enable_transaction_tracing false" "setprop debug.hwui.overdraw false"
    )
    tzk_run_batch "$(tr_msg "M12")" "${cmds[@]}"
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
        "echo 100 > /proc/sys/vm/swappiness" "echo 3 > /proc/sys/vm/drop_caches" "echo 200 > /proc/sys/vm/vfs_cache_pressure"
        "echo 10 > /proc/sys/vm/dirty_background_ratio" "echo 50 > /proc/sys/vm/dirty_ratio" "sync"
        "pm trim-caches 999999M" "settings put global low_ram_prop_override 0" "setprop ro.config.low_ram false"
        "setprop persist.sys.max_cached_processes 64" "setprop ro.vendor.use_skia_cache true" "setprop persist.sys.dalvik.vm.lib.2 libart.so"
        "setprop dalvik.vm.heapgrowthlimit 512m" "setprop dalvik.vm.heapsize 768m" "setprop dalvik.vm.usejit 1"
        "setprop dalvik.vm.usejitprofiles 1" "setprop persist.sys.purgeable_assets 1"
        "rm -rf /sdcard/Download/*.tmp /sdcard/temp/* /sdcard/tmp/* 2>/dev/null || true"
    )
    tzk_run_batch "$(tr_msg "M14")" "${cmds[@]}"
}

rodar_m15_status_adb() {
    local cmds=("adb get-state 2>/dev/null || true" "adb devices 2>/dev/null || true" "getprop ro.build.version.sdk" "getprop ro.build.version.release" "getprop ro.product.model" "settings get global adb_enabled" "id" "whoami")
    tzk_run_batch "$(tr_msg "M15")" "${cmds[@]}"
}

rodar_m16_dados_aparelho() {
    local cmds=("getprop ro.product.manufacturer" "getprop ro.product.model" "getprop ro.build.version.release" "getprop ro.build.version.sdk" "getprop ro.hardware" "getprop ro.soc.model" "uname -m" "awk '/MemTotal/{print \$2}' /proc/meminfo" "wm size" "wm density" "df -h /data | tail -n 1")
    tzk_run_batch "$(tr_msg "M16")" "${cmds[@]}"
}

rodar_m17_rede_ip() {
    local cmds=(
        "ip -o -4 addr show 2>/dev/null || true" "ip route show 2>/dev/null || true"
        "echo 0 > /proc/sys/kernel/random/read_wakeup_threshold" "echo 0 > /proc/sys/kernel/random/write_wakeup_threshold"
        "settings put global airplane_mode_on 0" "settings put global mobile_data 1" "settings put global data_roaming 0"
        "setprop net.tcp.buffersize.default 4096,87380,704128,4096,16384,110208"
        "setprop net.tcp.buffersize.wifi 524288,1048576,2097152,262144,524288,1048576"
        "setprop net.tcp.buffersize.lte 524288,1048576,2097152,262144,524288,1048576"
        "settings put global ble_scan_always_enabled 0" "settings put global wifi_max_dhcp_retry_count 1"
        "ip link set wlan0 qlen 1000 2>/dev/null || true"
        "echo 1 > /proc/sys/net/ipv4/tcp_no_metrics_save 2>/dev/null || true"
        "echo 1 > /proc/sys/net/ipv4/tcp_window_scaling 2>/dev/null || true"
        "echo 1 > /proc/sys/net/ipv4/tcp_sack 2>/dev/null || true"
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
        "setprop debug.angle.backend angle" "setprop persist.graphics.egl angle" "setprop debug.gpu.force_angle 1"
        "cmd package compile -m speed-profile -a" "cmd package bg-dexopt-job"
        "settings put global background_process_limit 2" "setprop persist.sys.max_cached_processes 2"
    )
    tzk_run_batch "$(tr_msg "M18")" "${cmds[@]}"
}

menu_idiomas_interativo() {
    while true; do
        echo ""
        linha_borda "rounded" 62
        printf "  %b%s%b — %s: %b%s%b\n" "$COR_DESTAQUE" "$(tr_msg "LANG_TITLE")" "$COR_RESET" "$(tr_msg "LANG_ACTIVE")" "$COR_DESTAQUE" "$TZK_LANG" "$COR_RESET"
        linha_borda "rounded" 62
        echo "  [1] Português Brasileiro (pt-BR) [Padrão]"
        echo "  [2] English (en-US)"
        echo "  [3] Español (es-ES)"
        echo "  [4] Adicionar / Ativar novo idioma (.lang)"
        echo "  [0] Voltar"
        read -r -p "> " l_op
        case "$l_op" in
            1)
                TZK_LANG="pt-BR"; salvar_preferencias
                printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG"
                ;;
            2)
                TZK_LANG="en-US"; salvar_preferencias
                printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG"
                ;;
            3)
                TZK_LANG="es-ES"; salvar_preferencias
                printf "$(tr_msg "LANG_APPLIED")\n" "$TZK_LANG"
                ;;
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
            *) echo "$(tr_msg "ERR_INVALID")" ;;
        esac
    done
}

rodar_m20_ajustes_tzk() {
    echo ""
    echo "  [1] Fazer backup"
    echo "  [2] Restaurar último backup"
    echo "  [3] Aplicar pacote global"
    echo "  [4] Idiomas (i18n)"
    echo "  [5] Personalização ao Vivo"
    echo "  [0] Voltar"
    read -r -p "> " s_op
    case "$s_op" in
        1)
            local snap="${TZK_BACKUP_DIR}/snap_$(date '+%Y%m%d_%H%M%S')"
            mkdir -p "$snap"
            tzk_run_cmd "wm size" > "${snap}/wm_size.txt"
            tzk_run_cmd "wm density" > "${snap}/wm_density.txt"
            tzk_run_cmd "settings get global window_animation_scale" > "${snap}/win_anim.txt"
            tzk_run_cmd "settings get global transition_animation_scale" > "${snap}/trans_anim.txt"
            tzk_run_cmd "settings get global animator_duration_scale" > "${snap}/anim_dur.txt"
            printf "%s\n" "$snap" > "${TZK_BACKUP_DIR}/ultimo.txt"
            printf "$(tr_msg "BACKUP_OK")\n" "$snap"
            tzk_log "BACKUP" "$snap"
            ;;
        2)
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
            printf "$(tr_msg "RESTORE_OK")\n" "$snap"
            tzk_log "RESTORE" "$snap"
            ;;
        3) tzk_run_batch "$(tr_msg "M19")" "${TZK_CODIGOS_GLOBAIS[@]}" ;;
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


menu_personalizacao_interativo() {
    local draft_modo="$TZK_TEMA_MODO"
    local draft_accent="$TZK_ACCENT_ID"
    local draft_borda="$TZK_BORDA_ESTILO"
    local draft_largura="$TZK_LARGURA_PAINEL"
    local draft_sub="$TZK_MOSTRAR_SUBTITULO"
    local draft_clear="$TZK_LIMPAR_TELA"
    local draft_compat="$TZK_MOSTRAR_COMPAT"

    while true; do
        local prev_accent_code="\033[38;5;165m"
        case "$draft_accent" in
            purple)  prev_accent_code="\033[38;5;165m" ;;
            pink)    prev_accent_code="\033[38;5;213m" ;;
            cyan)    prev_accent_code="\033[38;5;51m"  ;;
            emerald) prev_accent_code="\033[38;5;48m"  ;;
            amber)   prev_accent_code="\033[38;5;214m" ;;
            crimson) prev_accent_code="\033[38;5;196m" ;;
        esac
        local prev_bg="\033[48;5;234m" prev_fg="\033[38;5;255m"
        [[ "$draft_modo" == "light" ]] && { prev_bg="\033[48;5;255m"; prev_fg="\033[38;5;232m"; }

        echo ""
        echo "--- PRÉ-VISUALIZAÇÃO AO VIVO ---"
        linha_borda "$draft_borda" "$draft_largura"
        printf "%b%b  [PREVIEW] %s (%s | %s | largura=%s)  %b\n" \
            "$prev_bg" "$prev_fg" "$(tr_msg "TITLE_MAIN")" "$draft_modo" "$draft_accent" "$draft_largura" "$COR_RESET"
        printf "%b  ▸ M01: %s   ▸ M19: %s%b\n" "$prev_accent_code" "$(tr_msg "M01")" "$(tr_msg "M19")" "$COR_RESET"
        linha_borda "$draft_borda" "$draft_largura"
        printf "  %b%s%b\n" "$COR_DESTAQUE" "$(tr_msg "CUST_TITLE")" "$COR_RESET"
        echo "  [1] Modo Escuro / Claro (atual: ${draft_modo})"
        echo "  [2] Cor de Destaque: purple / pink / cyan / emerald / amber / crimson (atual: ${draft_accent})"
        echo "  [3] Estilo de Borda: double / heavy / rounded / ascii (atual: ${draft_borda})"
        echo "  [4] Controle de Largura / Escala [52-78] (atual: ${draft_largura})"
        echo "  [5] Alternar Subtítulo do Aparelho [1/0] (atual: ${draft_sub})"
        echo "  [6] Idiomas / Tradução (atual: ${TZK_LANG})"
        echo "  [7] APLICAR E SALVAR ALTERAÇÕES"
        echo "  [8] RESTAURAR APARÊNCIA PADRÃO"
        echo "  [9] Alternar Limpar Tela [1/0] (atual: ${draft_clear})"
        echo "  [10] Alternar Indicador Compatibilidade [1/0] (atual: ${draft_compat})"
        echo "  [0] Voltar"
        read -r -p "> " p_op
        case "$p_op" in
            1) [[ "$draft_modo" == "dark" ]] && draft_modo="light" || draft_modo="dark" ;;
            2)
                read -r -p "Cor (purple/pink/cyan/emerald/amber/crimson): " c_in
                case "$c_in" in
                    purple|pink|cyan|emerald|amber|crimson) draft_accent="$c_in" ;;
                    *) echo "$(tr_msg "ERR_INVALID")" ;;
                esac
                ;;
            3)
                read -r -p "Borda (double/heavy/rounded/ascii): " b_in
                case "$b_in" in
                    double|heavy|rounded|ascii) draft_borda="$b_in" ;;
                    *) echo "$(tr_msg "ERR_INVALID")" ;;
                esac
                ;;
            4)
                read -r -p "Largura [52-78]: " w_in
                if [[ "$w_in" =~ ^[0-9]+$ ]] && (( w_in >= 52 && w_in <= 78 )); then
                    draft_largura="$w_in"
                else
                    echo "$(tr_msg "ERR_INVALID")"
                fi
                ;;
            5) [[ "$draft_sub" == "1" ]] && draft_sub="0" || draft_sub="1" ;;
            6) menu_idiomas_interativo ;;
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
                TZK_ACCENT_ID="purple"
                TZK_BORDA_ESTILO="double"
                TZK_LARGURA_PAINEL="64"
                TZK_MOSTRAR_SUBTITULO="1"
                TZK_LIMPAR_TELA="1"
                TZK_MOSTRAR_COMPAT="1"
                draft_modo="dark"; draft_accent="purple"; draft_borda="double"; draft_largura="64"; draft_sub="1"; draft_clear="1"; draft_compat="1"
                aplicar_paleta_visual
                salvar_preferencias
                tr_msg "CUST_RESET"; echo ""
                ;;
            9) [[ "$draft_clear" == "1" ]] && draft_clear="0" || draft_clear="1" ;;
            10) [[ "$draft_compat" == "1" ]] && draft_compat="0" || draft_compat="1" ;;
            0) break ;;
            *) echo "$(tr_msg "ERR_INVALID")" ;;
        esac
    done
}

tzk_run_cmd_out() {
    local cmd="$1"
    [[ -z "$cmd" ]] && return 0
    if tzk_adb_connected; then
        adb shell "$cmd" 2>/dev/null | tr -d '\r'
    else
        sh -c "$cmd" 2>/dev/null | tr -d '\r'
    fi
}

tzk_status_adb_curto() {
    if tzk_adb_connected; then
        printf "\033[38;5;48m● ADB ONLINE\033[0m"
    else
        printf "\033[38;5;214m● ADB OFF (LOCAL)\033[0m"
    fi
}

menu_principal_tzk() {
    carregar_preferencias
    aplicar_paleta_visual

    while true; do
        [[ "${TZK_LIMPAR_TELA:-1}" == "1" ]] && { clear 2>/dev/null || true; }
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "%b%b  ⚡ %s [%s]%b\n" "$COR_FUNDO" "$COR_DESTAQUE" "$(tr_msg "TITLE_MAIN")" "$TZK_LANG" "$COR_RESET"
        if [[ "$TZK_MOSTRAR_SUBTITULO" == "1" ]]; then
            printf "%b  📱 %s  |  %b  |  🎨 %s/%s%b\n" \
                "$COR_TEXTO" "$TZK_MODELO" "$(tzk_status_adb_curto)" "$TZK_TEMA_MODO" "$TZK_ACCENT_ID" "$COR_RESET"
        fi
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        printf "  %b▸ FPS & GRÁFICOS%b\n" "$COR_DESTAQUE" "$COR_RESET"
        printf "  %b[01]%b %-26s %b[02]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M01")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M02")"
        printf "  %b[03]%b %-26s %b[04]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M03")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M04")"
        printf "  %b[05]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M05")"
        printf "  %b▸ TOQUE & SENSIBILIDADE%b\n" "$COR_DESTAQUE" "$COR_RESET"
        printf "  %b[06]%b %-26s %b[07]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M06")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M07")"
        printf "  %b[08]%b %-26s %b[09]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M08")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M09")"
        printf "  %b[10]%b %-26s %b[11]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M10")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M11")"
        printf "  %b▸ SISTEMA & DIAGNÓSTICO%b\n" "$COR_DESTAQUE" "$COR_RESET"
        printf "  %b[12]%b %-26s %b[13]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M12")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M13")"
        printf "  %b[14]%b %-26s %b[15]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M14")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M15")"
        printf "  %b[16]%b %-26s %b[17]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M16")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M17")"
        printf "  %b[18]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M18")"
        printf "  %b▸ CONFIGURAÇÃO%b\n" "$COR_DESTAQUE" "$COR_RESET"
        printf "  %b[19]%b %-26s %b[20]%b %s\n" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M19")" "$COR_DESTAQUE" "$COR_RESET" "$(tr_msg "M20")"
        linha_borda "$TZK_BORDA_ESTILO" "$TZK_LARGURA_PAINEL"
        read -r -p "$(tr_msg "PROMPT_MENU")" op

        case "$op" in
            1|01)  rodar_m01_fps_ff ;;
            2|02)  rodar_m02_gpu_fps ;;
            3|03)  rodar_m03_hz_fps ;;
            4|04)  rodar_m04_massinha_ff ;;
            5|05)  rodar_m05_booster_fps ;;
            6|06)  rodar_m06_calibracao_toque ;;
            7|07)  rodar_m07_resposta_toque ;;
            8|08)  rodar_m08_sensibilidade_xy ;;
            9|09)  rodar_m09_dragsmith_tela ;;
            10)    rodar_m10_toque_240hz ;;
            11)    rodar_m11_motor_ppi_guru ;;
            12)    rodar_m12_tela_x86 ;;
            13)    rodar_m13_segredinho_bbs ;;
            14)    rodar_m14_controle_ram ;;
            15)    rodar_m15_status_adb ;;
            16)    rodar_m16_dados_aparelho ;;
            17)    rodar_m17_rede_ip ;;
            18)    rodar_m18_diagnostico_jogo ;;
            19)    rodar_m20_ajustes_tzk ;;
            20)    rodar_m21_sair ;;
            *)     echo "$(tr_msg "ERR_INVALID")" ;;
        esac

        echo ""
        read -r -p "$(tr_msg "PRESS_ENTER")" _
    done
}

TZK_VERSION="v8.0.0-solo-interactive"

tzk_show_help() {
    cat <<EOF
TZK ADB ${TZK_VERSION} — Painel Solo (20 opções: 01 a 20)

Uso:
  bash $(basename "$0") [opção]

Opções de linha de comando:
  -h, --help       Mostra esta ajuda e sai
  -v, --version    Exibe a versão atual do script
  --check-env      Verifica ambiente (SHELL, HOME, modelo, adb)
  --reset-ui       Restaura configurações visuais e idioma padrão (pt-BR)
EOF
}

case "${1:-}" in
    -h|--help)
        tzk_show_help
        exit 0
        ;;
    -v|--version)
        echo "TZK ADB ${TZK_VERSION}"
        exit 0
        ;;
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
TZK_ACCENT_ID="purple"
TZK_BORDA_ESTILO="double"
TZK_LARGURA_PAINEL="64"
TZK_MOSTRAR_SUBTITULO="1"
TZK_LIMPAR_TELA="1"
TZK_MOSTRAR_COMPAT="1"
EOF
        echo "[+] Preferências visuais e idioma (pt-BR) restaurados."
        exit 0
        ;;
esac

if [[ "${TZK_SOURCE_ONLY:-0}" != "1" ]]; then
    menu_principal_tzk
fi
