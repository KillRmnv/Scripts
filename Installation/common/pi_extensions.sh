#!/bin/bash

# Установка расширений pi через `pi install`.
# Дистрибутивонезависимо.
#
# Требует уже установленный pi (обычно ставится шагом `curl -fsSL
# https://pi.dev/install.sh | sh` в cli_tools.sh / манифестах).
# `pi install` идемпотентен: уже установленные пакеты просто обновляются.

set -euo pipefail

# --- Определение реального пользователя ------------------------------------
# Под `sudo bash pi_extensions.sh` $USER/$HOME указывают на root; реальный
# пользователь берётся из $SUDO_USER. Если скрипт уже запущен от реального
# пользователя (например, через sudo -u ... env HOME=...), $SUDO_USER=root
# и отбрасывается.
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    REAL_USER="$SUDO_USER"
    REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
else
    REAL_USER="${USER:-$(id -un)}"
    REAL_HOME="$HOME"
fi

if [ -z "$REAL_HOME" ] || [ "$REAL_USER" = "root" ]; then
    echo "Ошибка: не удалось определить реального пользователя (root без sudo?)." >&2
    echo "Запускай от обычного пользователя или через sudo." >&2
    exit 1
fi

as_user() {
    if [ "$(id -u)" -eq 0 ]; then
        sudo -u "$REAL_USER" env HOME="$REAL_HOME" PATH="$REAL_HOME/.local/bin:$PATH" "$@"
    else
        env HOME="$REAL_HOME" PATH="$REAL_HOME/.local/bin:$PATH" "$@"
    fi
}

PI_BIN=""
if [ -x "$REAL_HOME/.local/bin/pi" ]; then
    PI_BIN="$REAL_HOME/.local/bin/pi"
elif command -v pi >/dev/null 2>&1; then
    PI_BIN="$(command -v pi)"
fi

if [ -z "$PI_BIN" ]; then
    echo "Ошибка: pi не найден в PATH и $REAL_HOME/.local/bin/pi." >&2
    echo "Сначала установи pi: curl -fsSL https://pi.dev/install.sh | sh" >&2
    exit 1
fi

PI_PACKAGES=(
    npm:billion-context
    npm:modern-web-guidance
    npm:pi-subagents
    npm:pi-web-access
    npm:@getpipher/vision
    npm:@narumitw/pi-plan-mode
)

FAILED=0
for pkg in "${PI_PACKAGES[@]}"; do
    echo "=== Расширение pi: $pkg ==="
    if ! as_user "$PI_BIN" install "$pkg"; then
        echo "Предупреждение: не удалось установить $pkg" >&2
        FAILED=1
    fi
done

if [ "$FAILED" -ne 0 ]; then
    echo "Некоторые расширения pi установить не удалось." >&2
    exit 1
fi

echo "Готово: расширения pi установлены."
