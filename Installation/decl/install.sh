#!/bin/bash
# Installation/decl/install.sh
#
# Декларативная установка ОСНОВНОГО набора (сильный ПК): arch_based/ +
# debian_based/ + common/. Данные — в ../manifest/, парсер — в ../lib/manifest.sh.
#
# Это НОВЫЙ путь. Старые скрипты (arch_based/main_install.sh,
# arch_based/aur_packages.sh, debian_based/main.sh, common/*.sh) не тронуты и
# остаются запасным вариантом: если с манифестами что-то не так — запускай их
# как раньше. Различия нового и старого поведения перечислены в MANIFEST.md.
#
#   sudo bash decl/install.sh arch --dry-run
#   sudo bash decl/install.sh arch
#   sudo bash decl/install.sh debian --only terminal media

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# shellcheck source=../lib/manifest.sh
. "$SCRIPT_DIR/../lib/manifest.sh"

m_main "$SCRIPT_DIR/../manifest" "decl/install.sh" "arch|debian" "$@"