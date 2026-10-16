#!/bin/bash
# Installation/decl/check.sh
#
# Единственная проверка в этом репозитории. Ничего не устанавливает и не
# требует прав root.
#
#   1. bash -n по всем скриптам Installation/ (включая старые, они остаются
#      рабочим вариантом).
#   2. Валидация манифестов обоих наборов: покрытие групп, формат записей,
#      безопасность ссылок, запрет $USER/$HOME.
#   3. Сверка списков дистрибутивов с реальными файлами манифестов.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LIB="$INSTALL_DIR/lib/manifest.sh"

# shellcheck source=../lib/manifest.sh
. "$LIB"

FAILED=0
pass() { printf '  \033[32mOK\033[0m   %s\n' "$*"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$*"; FAILED=1; }

printf '\n=== 1. Синтаксис скриптов (bash -n) ===\n'
shopt -s nullglob
while IFS= read -r -d '' f; do
    if bash -n "$f" 2>/tmp/check_err; then
        pass "${f#$INSTALL_DIR/}"
    else
        fail "${f#$INSTALL_DIR/}: $(head -1 /tmp/check_err)"
    fi
done < <(find "$INSTALL_DIR" -name '*.sh' -type f -print0)
rm -f /tmp/check_err

check_set() {
    local dir="$1" distro="$2" label="$3"
    printf '\n=== %s: набор %s ===\n' "$label" "$distro"
    if ! m_load "$dir" "$distro"; then
        fail "$distro: не удалось загрузить манифесты"
        return
    fi
    if m_validate; then
        local g n
        n=0
        for g in "${M_GROUPS[@]}"; do n=$((n + $(printf '%s' "${PKG[$g]}" | wc -w))); done
        pass "$distro: манифест корректен (групп: ${#M_GROUPS[@]}, пакетов: $n, шагов: ${#PRE_STEPS[@]} + ${#STEPS[@]})"
    else
        fail "$distro: ошибки валидации выше"
    fi
}

printf '\n=== 2. Манифесты: основной набор ===\n'
for d in arch debian; do check_set "$INSTALL_DIR/manifest" "$d" "manifest"; done

printf '\n=== 3. Манифесты: low_end ===\n'
for d in arch debian void; do check_set "$INSTALL_DIR/low_end/manifest" "$d" "low_end/manifest"; done

printf '\n=== 4. Покрытие дистрибутивов ===\n'
check_coverage() {
    local dir="$1" label="$2"
    shift 2
    local -a declared=("$@")   # ожидаемые дистрибутивы
    local present=() f base
    for f in "$dir"/*.conf; do
        base="$(basename "$f" .conf)"
        [ "$base" = scheme ] || [ "$base" = common ] || present+=("$base")
    done
    local exp act
    for exp in "${declared[@]}"; do
        local ok=0
        for act in "${present[@]}"; do [ "$exp" = "$act" ] && ok=1 && break; done
        [ "$ok" -eq 1 ] && pass "$label: $exp есть" || fail "$label: ожидался манифест $exp.conf, а его нет"
    done
    for act in "${present[@]}"; do
        local ok=0
        for exp in "${declared[@]}"; do [ "$exp" = "$act" ] && ok=1 && break; done
        [ "$ok" -eq 1 ] || fail "$label: лишний манифест $act.conf не описан в check.sh"
    done
}
check_coverage "$INSTALL_DIR/manifest" "manifest" arch debian
check_coverage "$INSTALL_DIR/low_end/manifest" "low_end" arch debian void

printf '\n=== 5. Старые скрипты на месте (фолбэк) ===\n'
for f in arch_based/main_install.sh arch_based/aur_packages.sh arch_based/games.sh \
         arch_based/aur_games.sh debian_based/main.sh debian_based/gh.sh debian_based/fish.sh \
         common/language_packages.sh common/llama_cpp.sh common/cli_tools.sh common/network.sh \
         package_managers/install_brew.sh \
         low_end/arch.sh low_end/debian.sh low_end/void.sh low_end/external_tools.sh \
         wallpaper-engine/clean.sh; do
    [ -f "$INSTALL_DIR/$f" ] && pass "$f" || fail "$f ОТСУТСТВУЕТ (это фолбэк-скрипт, он не должен исчезнуть)"
done

printf '\n'
if [ "$FAILED" -eq 0 ]; then
    printf '\033[32mВсе проверки пройдены.\033[0m\n\n'
else
    printf '\033[31mЕсть ошибки (см. FAIL выше).\033[0m\n\n'
fi
exit "$FAILED"