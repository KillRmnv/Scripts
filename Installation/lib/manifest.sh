#!/bin/bash
# Installation/lib/manifest.sh
#
# Общий парсер манифестов. Используется обоими наборами:
#   Installation/decl/install.sh          (основной набор: arch, debian)
#   Installation/low_end/decl/install.sh  (слабый ПК: arch, debian, void)
#
# Это библиотека: она ничего не делает при простом вызове и не имеет main.
#
# ---------------------------------------------------------------------------
# ФОРМАТ МАНИФЕСТА
# ---------------------------------------------------------------------------
# Набор манифестов = директория с файлами scheme.conf, common.conf и
# <дистрибутив>.conf.
#
# scheme.conf:
#   MANIFEST_SET            имя набора ("main" | "low")
#   MANIFEST_PM_UPDATE      команда обновления системы
#   MANIFEST_PM_INSTALL     команда установки пакета без списка пакетов
#   MANIFEST_REQUIRES_BREW  1, если набору нужен предустановленный brew
#   MANIFEST_GROUPS=(...)   канонические группы в порядке выполнения
#
# <дистрибутив>.conf:
#   declare -A PKG=([группа]="пакет1 пакет2 ...")   -- всё, что ставится пакетным менеджером
#   declare -a PRE_STEPS=( ... )                     -- внешние репозитории: ДО установки пакетов
#   declare -a STEPS=( ... )                         -- всё, что пакетным менеджером не ставится
#
# common.conf:
#   declare -a STEPS=( ... )                         -- общие для всех дистрибутивов шаги
#
# ПОРЯДОК ВЫПОЛНЕНИЯ (одинаков для всех наборов):
#   1. PRE_STEPS дистрибутива   — внешние репозитории (PPA, NodeSource, get.docker.com)
#   2. группы из MANIFEST_GROUPS — пакеты пакетного менеджера
#   3. STEPS из common.conf     — общие шаги (uv, zed, starship, fish, docker-группа)
#   4. STEPS из <дистрибутив>.conf — специфичные шаги
#
# Формат записи в STEPS и PRE_STEPS:  ВИД@@КОМАНДА@@ПРИМЕЧАНИЕ
#
# Разделитель полей — "@@", а не "|", потому что в командах есть пайпы
# (например `curl ... | sh`). Поле примечания может быть пустым.
#
# Команда выполняется дословно и в ней САМИМ РАЗВИТИЕМ должны стоять `sudo`,
# где нужно. Подставляются $REAL_USER и $REAL_HOME (см. m_prepare_user).
#
# Поля $USER и $HOME использовать ЗАПРЕЩЕНО: под `sudo` они указывают на root.
# Это проверяет m_validate().
#
# Виды записи (kind) — влияют на выполнение и на отчёт:
#   systemd     включение сервиса (systemctl enable --now)
#   runit       включение сервиса через runit (ln -s /etc/sv/X /var/service/)
#   optional    команда, ошибка которой не валит установку (|| true)
#   delegate    вызов существующего скрипта этого репозитория
#   manual      ничего не выполняется, печатается инструкция для человека
#   всё прочее (repo, script, uv, pipx, cargo, brew, deb, url_extract, cmd)
#               выполняется как обычная команда
# ---------------------------------------------------------------------------

[ -n "${_MANIFEST_LIB_LOADED:-}" ] && return 0
_MANIFEST_LIB_LOADED=1

M_LIB_VERSION=1
M_SEP="@@"

M_DIR=""
M_DISTRO=""
M_SET=""
M_PM_UPDATE=""
M_PM_INSTALL=""
M_REQUIRES_BREW=0
M_ERRORS=0

m_err()  { printf '  ! %s\n' "$*" >&2; M_ERRORS=$((M_ERRORS + 1)); }
m_warn() { printf '  ~ %s\n' "$*" >&2; }
m_fatal() { printf 'ОШИБКА: %s\n' "$*" >&2; exit 1; }
m_info() { printf '=== %s\n' "$*"; }

# Разбор одной записи STEPS в глобальные M_KIND / M_PAYLOAD / M_NOTE.
m_split_step() {
    local rec="$1"
    case "$rec" in
        *"$M_SEP"*"$M_SEP"*) : ;;
        *) m_fatal "запись STEPS без двух разделителей '$M_SEP': $rec" ;;
    esac
    M_KIND="${rec%%"$M_SEP"*}"
    local rest="${rec#*"$M_SEP"}"
    M_PAYLOAD="${rest%%"$M_SEP"*}"
    M_NOTE="${rest#*"$M_SEP"}"
}

# Подстановка переменных реального пользователя в команду.
m_expand() {
    local cmd="$1"
    cmd="${cmd//\$REAL_USER/$M_REAL_USER}"
    cmd="${cmd//\$REAL_HOME/$M_REAL_HOME}"
    cmd="${cmd//\$M_TOP/$M_TOP}"
    printf '%s' "$cmd"
}

# Определение реального пользователя. Под `sudo` $USER = root, поэтому
# переменные группы docker / оболочки по умолчанию / шрифтов применились бы
# не к тому пользователю. Этот блок обязателен во всех скриптах этого репозитория.
m_prepare_user() {
    M_REAL_USER="${SUDO_USER:-$USER}"
    M_REAL_HOME="$(getent passwd "$M_REAL_USER" | cut -d: -f6)"
    if [ -z "$M_REAL_HOME" ]; then
        m_fatal "не удалось определить домашний каталог для '$M_REAL_USER'"
    fi
}

# m_load <каталог-манифестов> <дистрибутив>
m_load() {
    local dir="$1" distro="$2"
    M_DIR="$dir"
    M_DISTRO="$distro"
    M_TOP="$(cd "$dir/.." && pwd)"
    M_SET=""; M_PM_UPDATE=""; M_PM_INSTALL=""; M_REQUIRES_BREW=0
    M_ERRORS=0
    unset M_GROUPS PKG STEPS PRE_STEPS

    local scheme="$dir/scheme.conf" common="$dir/common.conf" dconf="$dir/$distro.conf"
    [ -f "$scheme" ] || m_fatal "нет манифеста схемы: $scheme"
    [ -f "$common" ] || m_fatal "нет общего манифеста: $common"
    [ -f "$dconf" ] || m_fatal "дистрибутив '$distro' не объявлен в наборе '$dir' (ожидался $dconf)"

    # shellcheck source=/dev/null
    . "$scheme"
    # shellcheck source=/dev/null
    . "$common"
    # shellcheck source=/dev/null
    . "$dconf"

    [ "${MANIFEST_VERSION:-0}" = "$M_LIB_VERSION" ] ||
        m_fatal "$scheme: MANIFEST_VERSION=${MANIFEST_VERSION:-нет}, библиотека ждёт $M_LIB_VERSION"
    M_SET="${MANIFEST_SET:-}"
    M_PM_UPDATE="${MANIFEST_PM_UPDATE:-}"
    M_PM_INSTALL="${MANIFEST_PM_INSTALL:-}"
    M_REQUIRES_BREW="${MANIFEST_REQUIRES_BREW:-0}"
    [ -n "${MANIFEST_GROUPS:-}" ] || m_fatal "$scheme: не задан MANIFEST_GROUPS"
    M_GROUPS=("${MANIFEST_GROUPS[@]}")
    [ -n "$M_PM_INSTALL" ] || m_fatal "$dconf: не задан MANIFEST_PM_INSTALL"
    declare -p PKG >/dev/null 2>&1 || m_fatal "$dconf: не объявлен PKG (ассоциативный массив)"
    declare -p STEPS >/dev/null 2>&1 || STEPS=()
    declare -p PRE_STEPS >/dev/null 2>&1 || PRE_STEPS=()
}

# Проверки целостности одного массива записей.
m_check_steps() {
    local -n _arr="$1"
    local src="$2" rec
    for rec in "${_arr[@]}"; do
        m_split_step "$rec"
        [ -n "$M_KIND" ]   || m_err "$src: пустой вид записи: $rec"
        [ -n "$M_PAYLOAD" ] || m_err "$src: пустая команда в записи: $rec"
        case "$M_PAYLOAD" in
            *http://*) m_err "$src: небезопасная ссылка (http): $M_PAYLOAD" ;;
        esac
        # Под `sudo` $USER/$HOME указывают на root — это источник реальных багов.
        # Перед проверкой вырезаются фрагменты в одинарных кавычках: там
        # подстановки не раскрываются, а \$USER/\$HOME экранированы и остаются
        # текстом (например, строка, записываемая в ~/.bashrc).
        if printf '%s' "$M_PAYLOAD" | sed "s/'[^']*'//g" | grep -qP '(?<!\\)\$\{?(USER|HOME)\}?\b'; then
            m_err "$src: команда ссылается на \$USER/\$HOME (под sudo это root), используй \$REAL_USER/\$REAL_HOME: $M_PAYLOAD"
        fi
    done
}

# Проверки целостности. Возвращает 0, если ошибок нет.
m_validate() {
    local where
    where="$(basename "$M_DIR")/$M_DISTRO.conf"

    local g
    for g in "${M_GROUPS[@]}"; do
        if [ -z "${PKG[$g]+set}" ]; then
            m_err "$where: группа '$g' из MANIFEST_GROUPS не объявлена в PKG"
        fi
    done

    local k
    for k in "${!PKG[@]}"; do
        local found=0
        for g in "${M_GROUPS[@]}"; do [ "$g" = "$k" ] && found=1 && break; done
        [ "$found" -eq 1 ] || m_err "$where: в PKG есть группа '$k', которой нет в MANIFEST_GROUPS"
    done

    m_check_steps PRE_STEPS "$where: PRE_STEPS"
    m_check_steps STEPS "$where: STEPS"

    [ "$M_ERRORS" -eq 0 ]
}

# Префлайт: проверяется всё, что нельзя проверить без запуска.
m_preflight() {
    if [ "$M_REQUIRES_BREW" = "1" ] && ! command -v brew >/dev/null 2>&1; then
        m_fatal "набору '$M_SET' для '$M_DISTRO' нужен Homebrew, а brew не найден в PATH.
    Установи его один раз:  sudo bash $M_TOP/package_managers/install_brew.sh
    (формула ставятся в /home/linuxbrew/.linuxbrew, путь должен быть в PATH)"
    fi
    return 0
}

# Печать плана (используется и для --dry-run, и для отчёта перед запуском).
# m_plan [группа...]
m_plan() {
    local -a groups=("$@")
    [ ${#groups[@]} -eq 0 ] && groups=("${M_GROUPS[@]}")

    m_print_steps PRE_STEPS "до установки пакетов"

    local g pkgs first=1
    if [ ${#groups[@]} -gt 0 ]; then
        for g in "${groups[@]}"; do
            [ -n "${PKG[$g]+set}" ] || m_fatal "неизвестная группа: $g"
        done
        if [ "$first" -eq 1 ] && [ -n "$M_PM_UPDATE" ]; then
            printf '    %s\n' "$M_PM_UPDATE"
        fi
    fi
    for g in "${groups[@]}"; do
        pkgs="${PKG[$g]}"
        if [ -z "$pkgs" ]; then
            m_info "$g: пакетов нет, пропуск"
            continue
        fi
        m_info "$g"
        printf '    %s %s\n' "$M_PM_INSTALL" "$pkgs"
    done

    m_print_steps STEPS "после установки пакетов"
}

m_print_steps() {
    local -n _arr="$1"
    local title="$2" rec
    [ ${#_arr[@]} -eq 0 ] && return 0
    m_info "$title"
    for rec in "${_arr[@]}"; do
        m_split_step "$rec"
        printf '  [%s] %s\n' "$M_KIND" "$(m_expand "$M_PAYLOAD")"
        [ -n "$M_NOTE" ] && printf '      %s\n' "$M_NOTE"
        case "$M_KIND" in
            manual) printf '      ^^ инструкция для человека, автоматически не выполняется\n' ;;
        esac
    done
    printf '\n'
}

# Выполнение плана.
m_run() {
    local -a groups=("$@")
    [ ${#groups[@]} -eq 0 ] && groups=("${M_GROUPS[@]}")

    m_run_steps PRE_STEPS

    local g pkgs first=1
    for g in "${groups[@]}"; do
        [ -n "${PKG[$g]+set}" ] || m_fatal "неизвестная группа: $g"
        if [ "$first" -eq 1 ] && [ -n "$M_PM_UPDATE" ]; then
            m_info "Обновление системы"
            bash -c "$M_PM_UPDATE"
            first=0
        fi
        pkgs="${PKG[$g]}"
        [ -n "$pkgs" ] || continue
        m_info "$g"
        bash -c "$M_PM_INSTALL $pkgs"
    done

    m_run_steps STEPS
}

m_run_steps() {
    local -n _arr="$1"
    local rec
    for rec in "${_arr[@]}"; do
        m_split_step "$rec"
        local cmd; cmd="$(m_expand "$M_PAYLOAD")"
        printf '\n>>> [%s] %s\n' "$M_KIND" "$cmd"
        [ -n "$M_NOTE" ] && printf '    %s\n' "$M_NOTE"
        case "$M_KIND" in
            manual)
                printf '    инструкция: %s\n' "$cmd"
                printf '    (автоматически не выполняется)\n'
                ;;
            delegate)
                bash -c "$cmd"
                ;;
            optional)
                bash -c "$cmd" || printf '    (пропущено: команда завершилась с ошибкой)\n'
                ;;
            *)
                bash -c "$cmd"
                ;;
        esac
    done
}
# ---------------------------------------------------------------------------
# Общий раннер. Вызывается из decl/install.sh обоих наборов, чтобы разбор
# аргументов и порядок работы не расходились между наборами.
#
#   m_main <каталог-манифестов> <подсказка-в-usage> <поддерживаемые-дистрибутивы...> -- <аргументы>
# ---------------------------------------------------------------------------
m_usage() {
    local runner="$1" distros="$2"
    cat <<EOF
Использование: sudo bash $runner <$distros> [опции]

Опции:
  --dry-run          напечатать план и выйти, ничего не выполнять
  --only <группа>    поставить только указанные группы (можно повторять)
  --list             напечатать список групп и выйти
  --plan             напечатать план и спросить подтверждение
  -h, --help         эта справка

Запускать от root (sudo): часть шагов ставит софт в профиль реального
пользователя и меняет его группу docker и оболочку по умолчанию.
Первый запуск делайте с --dry-run: он ничего не выполняет.
EOF
}

m_main() {
    local manifest_dir="$1" runner="$2" distros="$3"
    shift 3

    local DRY_RUN=0 PLAN_ONLY=0 LIST_ONLY=0
    declare -a WANT=()
    local DISTRO=""

    while [ $# -gt 0 ]; do
        case "$1" in
            --dry-run) DRY_RUN=1; shift ;;
            --plan)    PLAN_ONLY=1; shift ;;
            --list)    LIST_ONLY=1; shift ;;
            --only)
                shift
                [ $# -gt 0 ] || m_fatal "--only требует имя группы"
                WANT+=("$1"); shift
                ;;
            -h|--help) m_usage "$runner" "$distros"; exit 0 ;;
            -*)        printf 'Неизвестная опция: %s\n\n' "$1" >&2; m_usage "$runner" "$distros" >&2; exit 2 ;;
            *)         DISTRO="$1"; shift ;;
        esac
    done

    [ -n "$DISTRO" ] || { m_usage "$runner" "$distros" >&2; exit 2; }

    m_load "$manifest_dir" "$DISTRO"

    if [ "$LIST_ONLY" -eq 1 ]; then
        printf 'Набор: %s\nДистрибутив: %s\n\nГруппы:\n' "$M_SET" "$M_DISTRO"
        local g n
        for g in "${M_GROUPS[@]}"; do
            n="${PKG[$g]}"
            printf '  %-10s %s пакет(ов)\n' "$g" "$(printf '%s' "$n" | wc -w)"
        done
        exit 0
    fi

    m_validate || m_fatal "манифест не прошёл проверку (см. ошибки выше)"

    if [ "$DRY_RUN" -eq 1 ] || [ "$PLAN_ONLY" -eq 1 ]; then
        m_prepare_user
        printf 'План установки: набор=%s дистрибутив=%s пользователь=%s\n\n' \
            "$M_SET" "$M_DISTRO" "$M_REAL_USER"
        m_plan "${WANT[@]+"${WANT[@]}"}"
        if [ "$PLAN_ONLY" -eq 1 ]; then
            printf '\nВыполнить? [y/N] '
            read -r ans
            case "$ans" in
                [yY]|[yY][eE][sS]) : ;;
                *) printf 'Отменено.\n'; exit 0 ;;
            esac
        else
            exit 0
        fi
    fi

    m_preflight
    m_prepare_user

    printf 'Установка набора "%s" для "%s" от имени %s\n' "$M_SET" "$M_DISTRO" "$M_REAL_USER"
    printf 'Посмотреть план без выполнения: sudo bash %s %s --dry-run\n\n' "$runner" "$M_DISTRO"

    m_run "${WANT[@]+"${WANT[@]}"}"

    cat <<EOF

Готово. Требуется logout/reboot, чтобы применились:
  - группа docker для $M_REAL_USER
  - fish как оболочка по умолчанию
EOF
}
