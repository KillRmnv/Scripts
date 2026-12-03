#!/bin/bash
# AUR гейминг пакеты
set -e

echo "=== CachyOS Proton (Steam Play) ==="
yay -S --noconfirm proton-cachyos-slr

echo "=== Heroic Games Launcher (Epic + GOG + Amazon) ==="
yay -S --noconfirm heroic-games-launcher

yay -S vesktop-bin
# echo "=== Eden — Nintendo Switch эмулятор ==="
# eden-nightly-bin — PGO-оптимизированная nightly сборка (рекомендуется)
# yay -S --noconfirm eden-nightly-bin

echo "Готово!"