#!/bin/bash
# Installation/low_end/decl/install.sh
#
# Декларативная установка набора low_end — СЛАБЫЙ / ЗАПАСНОЙ ПК.
# Данные — в ../manifest/, парсер — в ../../lib/manifest.sh.
#
# Старые скрипты ../arch.sh, ../debian.sh, ../void.sh и ../external_tools.sh
# не тронуты и остаются запасным вариантом. Различия нового и старого
# поведения перечислены в MANIFEST.md.
#
#   sudo bash decl/install.sh void --dry-run
#   sudo bash decl/install.sh arch
#   sudo bash decl/install.sh debian --only core terminal
#
# Alpine здесь не поддерживается: скрипта alpine.sh не существует ни в этом
# наборе, ни в основном (../low_end/README.md упоминает его, но это неверно).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# shellcheck source=../../lib/manifest.sh
. "$SCRIPT_DIR/../../lib/manifest.sh"

m_main "$SCRIPT_DIR/../manifest" "low_end/decl/install.sh" "arch|debian|void" "$@"