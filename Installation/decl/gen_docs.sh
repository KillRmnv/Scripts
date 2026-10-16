#!/bin/bash
# Installation/decl/gen_docs.sh
#
# Генерирует сводку пакетов из манифестов:
#   decl/MANIFEST.md           — основной набор
#   low_end/decl/MANIFEST.md   — набор low_end
#
# Существующие Installation/README.md, Installation/OVERVIEW.md и
# Installation/low_end/README.md НЕ трогаются: они исторические и местами
# расходятся с реальными скриптами. Этот генератор пишет только свои файлы,
# чтобы источником правды был код, а не руками переписанная таблица.
#
#   bash decl/gen_docs.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=../lib/manifest.sh
. "$INSTALL_DIR/lib/manifest.sh"

fail() { printf 'ОШИБКА: %s\n' "$*" >&2; exit 1; }

gen_set() {
    local dir="$1" out="$2" label="$3" distros="$4"
    shift 4
    local -a dlist=("$@")

    local tmp; tmp="$(mktemp)"
    {
        printf '<!-- СГЕНЕРИРОВАНО: bash decl/gen_docs.sh. Не редактировать вручную. -->\n\n'
        printf '# %s — сводка пакетов\n\n' "$label"
        printf 'Источник: `%s/*.conf`. Файл создан генератором, руками не править.\n\n' "${dir#"$INSTALL_DIR"/}"

        printf '## Поддерживаемые дистрибутивы\n\n'
        local d
        for d in "${dlist[@]}"; do printf -- '- `%s`\n' "$d"; done
        printf '\n'
    } > "$tmp"

    for d in "${dlist[@]}"; do
        m_load "$dir" "$d" || fail "не удалось загрузить манифест $d"
        m_validate || fail "манифест $d не прошёл валидацию"

        {
            printf '## `%s`\n\n' "$d"

            printf '### Пакеты по группам\n\n'
            printf '| Группа | Пакеты |\n|---|---|\n'
            local g
            for g in "${M_GROUPS[@]}"; do
                local pk; pk="${PKG[$g]// /, }"
                [ -n "$pk" ] || pk='_(нет)_'
                printf '| `%s` | %s |\n' "$g" "$pk"
            done
            printf '\n'

            printf '### Шаги до установки пакетов (PRE_STEPS)\n\n'
            printf '| Вид | Команда | Зачем |\n|---|---|---|\n'
            print_table PRE_STEPS
            printf '\n'

            printf '### Шаги установки (STEPS)\n\n'
            printf '| Вид | Команда | Зачем |\n|---|---|---|\n'
            print_table STEPS
            printf '\n'
        } >> "$tmp"
    done

    mv "$tmp" "$out"
    printf 'записан %s\n' "$out"
}

# Печать массива записей в виде markdown-таблицы.
print_table() {
    local -n _arr="$1"
    local rec
    if [ ${#_arr[@]} -eq 0 ]; then
        printf '| — | _(нет)_ | |\n'
        return 0
    fi
    m_prepare_user
    for rec in "${_arr[@]}"; do
        m_split_step "$rec"
        printf '| `%s` | `%s` | %s |\n' \
            "$M_KIND" "$(m_expand "$M_PAYLOAD" | sed 's/|/\\|/g')" "${M_NOTE//|/\\|}"
    done
}

gen_set "$INSTALL_DIR/manifest" "$SCRIPT_DIR/MANIFEST.md" \
        "Основной набор (сильный ПК)" "arch|debian" arch debian

gen_set "$INSTALL_DIR/low_end/manifest" "$INSTALL_DIR/low_end/decl/MANIFEST.md" \
        "Набор low_end (слабый / запасной ПК)" "arch|debian|void" arch debian void

printf '\nГотово. Файлы Installation/README.md, Installation/OVERVIEW.md и\n'
printf 'Installation/low_end/README.md не изменялись.\n'