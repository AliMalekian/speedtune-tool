#!/usr/bin/env bash
# SpeedTune - All-in-One Linux Performance & Power Optimizer
# Single-file, pure ASCII, zero external dependencies.

set -u

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
ORIG_USER="${SUDO_USER:-$(id -un)}"
ORIG_HOME="$(eval echo "~$ORIG_USER" 2>/dev/null || echo "$HOME")"
ORIG_UID="$(id -u "$ORIG_USER" 2>/dev/null || echo "0")"
BACKUP_DIR="$ORIG_HOME/.config/speedtune/autostart-backup"

if [ -t 1 ]; then
    C_RESET="\033[0m"
    C_MAGENTA="\033[0;35m"
    C_CYAN="\033[0;36m"
    C_GREEN="\033[0;32m"
    C_YELLOW="\033[0;33m"
    C_RED="\033[0;31m"
    C_WHITE="\033[1;37m"
    C_GRAY="\033[0;90m"
else
    C_RESET=""; C_MAGENTA=""; C_CYAN=""; C_GREEN=""; C_YELLOW=""; C_RED=""; C_WHITE=""; C_GRAY=""
fi

has_cmd() { command -v "$1" >/dev/null 2>&1; }

run_as_user() {
    if [ "$ORIG_USER" != "root" ] && has_cmd sudo; then
        sudo -u "$ORIG_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$ORIG_UID/bus" "$@" 2>/dev/null
    else
        "$@" 2>/dev/null
    fi
}

pause_return() {
    printf "\n${C_GRAY}Press Enter to return to menu...${C_RESET}"
    read -r _
}

show_header() {
    clear 2>/dev/null || true
    printf "${C_MAGENTA}==================================================================${C_RESET}\n"
    printf "${C_MAGENTA}      SpeedTune - Performance & Power Optimizer  [LINUX]          ${C_RESET}\n"
    printf "${C_MAGENTA}==================================================================${C_RESET}\n"
    printf "${C_GRAY}  Time: %s${C_RESET}\n\n" "$(date '+%Y-%m-%d %H:%M:%S')"
}

action_power_hibernate() {
    show_header
    printf "${C_WHITE}--- [1] HIBERNATE, SUSPEND & POWER PROFILE MANAGER ---${C_RESET}\n\n"
    printf "${C_YELLOW}[Available Sleep States]${C_RESET}\n"
    [ -r /sys/power/state ] && printf "  /sys/power/state: %s\n" "$(cat /sys/power/state)"
    if has_cmd powerprofilesctl; then
        printf "  Active profile  : %s\n" "$(powerprofilesctl get 2>/dev/null || echo 'unknown')"
    fi
    printf "\n"
    printf "  [1] Set Power Profile: Performance (powerprofilesctl)\n"
    printf "  [2] Set Power Profile: Balanced\n"
    printf "  [3] Set Power Profile: Power Saver\n"
    printf "  [4] Suspend (Sleep) now\n"
    printf "  [5] Hibernate now (requires swap)\n"
    printf "  [0] Back\n\n"
    printf "Select (0-5): "
    read -r ans
    case "$ans" in
        1) has_cmd powerprofilesctl && powerprofilesctl set performance && printf "${C_GREEN}[OK] Performance mode enabled.${C_RESET}\n" ;;
        2) has_cmd powerprofilesctl && powerprofilesctl set balanced && printf "${C_GREEN}[OK] Balanced mode enabled.${C_RESET}\n" ;;
        3) has_cmd powerprofilesctl && powerprofilesctl set power-saver && printf "${C_GREEN}[OK] Power Saver mode enabled.${C_RESET}\n" ;;
        4) has_cmd systemctl && systemctl suspend ;;
        5) has_cmd systemctl && systemctl hibernate ;;
    esac
    pause_return
}

action_visual_perf() {
    show_header
    printf "${C_WHITE}--- [2] DESKTOP VISUAL PERFORMANCE (LOW-RESOURCE MODE) ---${C_RESET}\n\n"
    printf "  [1] Disable GNOME Animations (Keep crisp fonts & thumbnails)\n"
    printf "  [2] Restore GNOME Animations\n"
    printf "  [0] Back\n\n"
    printf "Select (0-2): "
    read -r ans
    if ! has_cmd gsettings; then
        printf "${C_YELLOW}[INFO] gsettings not found. On XFCE/KDE, disable animations in Window Manager settings.${C_RESET}\n"
        pause_return
        return
    fi
    if [ "$ans" = "1" ]; then
        run_as_user gsettings set org.gnome.desktop.interface enable-animations false
        run_as_user gsettings set org.gnome.nautilus.preferences show-image-thumbnails 'always'
        run_as_user gsettings set org.gnome.desktop.interface font-antialiasing 'rgba'
        printf "${C_GREEN}[OK] Animations disabled; thumbnails and smooth font antialiasing kept enabled.${C_RESET}\n"
    elif [ "$ans" = "2" ]; then
        run_as_user gsettings set org.gnome.desktop.interface enable-animations true
        printf "${C_GREEN}[OK] GNOME animations restored.${C_RESET}\n"
    fi
    pause_return
}

action_startup_manager() {
    show_header
    printf "${C_WHITE}--- [3] STARTUP APPS (~/.config/autostart) AUDIT & BACKUP ---${C_RESET}\n\n"
    local autostart="$ORIG_HOME/.config/autostart"
    mkdir -p "$autostart" "$BACKUP_DIR"
    shopt -s nullglob
    local files=("$autostart"/*.desktop)
    shopt -u nullglob

    if [ "${#files[@]}" -eq 0 ]; then
        printf "${C_GREEN}[OK] No user autostart entries found in %s${C_RESET}\n" "$autostart"
    else
        local i=1
        for f in "${files[@]}"; do
            printf "  [%d] %s\n" "$i" "$(basename "$f")"
            i=$((i + 1))
        done
    fi

    printf "\n  [A] Backup & Disable ALL autostart entries\n"
    printf "  [R] Restore autostart entries from backup\n"
    printf "  [0] Back\n\n"
    printf "Select (A/R/0): "
    read -r cmd
    case "$cmd" in
        A|a)
            for f in "${files[@]}"; do
                mv "$f" "$BACKUP_DIR/"
                printf "${C_GREEN}  [DISABLED] %s${C_RESET}\n" "$(basename "$f")"
            done
            printf "${C_CYAN}[SUCCESS] Backed up to %s${C_RESET}\n" "$BACKUP_DIR"
            ;;
        R|r)
            shopt -s nullglob
            local bfiles=("$BACKUP_DIR"/*.desktop)
            shopt -u nullglob
            for bf in "${bfiles[@]}"; do
                mv "$bf" "$autostart/"
                printf "${C_GREEN}  [RESTORED] %s${C_RESET}\n" "$(basename "$bf")"
            done
            ;;
    esac
    pause_return
}

action_status() {
    show_header
    printf "${C_WHITE}--- [4] LIVE RAM / CPU STATUS & TOP PROCESSES ---${C_RESET}\n\n"
    free -h
    printf "\n${C_YELLOW}Top 10 Memory Processes:${C_RESET}\n"
    ps -eo pid,comm,%mem,%cpu --sort=-%mem | head -n 11
    pause_return
}

action_create_shortcut() {
    show_header
    printf "${C_WHITE}--- [5] CREATE DESKTOP SHORTCUT ---${C_RESET}\n\n"
    local app_dir="$ORIG_HOME/.local/share/applications"
    local desktop_file="$app_dir/speedtune.desktop"
    mkdir -p "$app_dir"
    cat > "$desktop_file" <<EOF
[Desktop Entry]
Type=Application
Name=SpeedTune
Comment=Performance and Power Optimizer
Exec=bash "$SCRIPT_PATH"
Icon=$SCRIPT_DIR/assets/logo.png
Terminal=true
Categories=System;Settings;
EOF
    chmod +x "$desktop_file"
    chown "$ORIG_USER":"$ORIG_USER" "$desktop_file" 2>/dev/null || true
    printf "${C_GREEN}[SUCCESS] Launcher created: %s${C_RESET}\n" "$desktop_file"
    if [ -d "$ORIG_HOME/Desktop" ]; then
        cp -f "$desktop_file" "$ORIG_HOME/Desktop/speedtune.desktop"
        chmod +x "$ORIG_HOME/Desktop/speedtune.desktop"
        chown "$ORIG_USER":"$ORIG_USER" "$ORIG_HOME/Desktop/speedtune.desktop" 2>/dev/null || true
    fi
    pause_return
}

while true; do
    show_header
    printf "  ${C_CYAN}[1]${C_RESET} Hibernate, Suspend & Power Profile Manager\n"
    printf "  ${C_GREEN}[2]${C_RESET} Visual Effects: Best Performance (+ Thumbnails & Smooth Fonts)\n"
    printf "  ${C_YELLOW}[3]${C_RESET} Startup Apps Audit, Backup & Disable ALL / Restore\n"
    printf "  [4] Live RAM / CPU Status & Top Processes\n"
    printf "  [5] Create Desktop Shortcut with SpeedTune Icon\n"
    printf "  ${C_GRAY}[0] Exit${C_RESET}\n\n"
    printf "${C_MAGENTA}==================================================================${C_RESET}\n"
    printf "Select an option (0-5): "
    read -r choice
    case "$choice" in
        1) action_power_hibernate ;;
        2) action_visual_perf ;;
        3) action_startup_manager ;;
        4) action_status ;;
        5) action_create_shortcut ;;
        0) printf "${C_GRAY}Bye.${C_RESET}\n"; exit 0 ;;
        *) printf "${C_RED}[WARN] Invalid selection: '%s'${C_RESET}\n" "$choice"; sleep 1 ;;
    esac
done
