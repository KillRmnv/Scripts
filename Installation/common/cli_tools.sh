#!/bin/bash

# Установка утилит (дистрибутивонезависимо)
# tldr (через pacman в Arch, но оставлено для совместимости)
# starship (в Arch через pacman, но скрипт универсальный)

set -e

echo "=== Установка Starship (если нет в PATH) ==="
if ! command -v starship &> /dev/null; then
    curl -sS https://starship.rs/install.sh | sh
fi

echo "=== Установка Superfile (если нет в PATH) ==="
if ! command -v superfile &> /dev/null; then
    bash -c "$(curl -sLo- https://superfile.dev/install.sh)"
fi

curl -fsSL https://pi.dev/install.sh | sh

#fresh text editor
curl https://raw.githubusercontent.com/sinelaw/fresh/refs/heads/master/scripts/install.sh | sh

curl -f https://zed.dev/install.sh | sh

# Расширения pi: billion-context, modern-web-guidance, pi-subagents,
# pi-web-access, vision, pi-plan-mode. При сбое сети legacy-скрипт не падает.
bash "$(dirname "$0")/pi_extensions.sh" || echo "Предупреждение: установка расширений pi не удалась (нет сети?), продолжаем."

echo "Готово!"