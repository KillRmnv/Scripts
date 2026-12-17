<!-- СГЕНЕРИРОВАНО: bash decl/gen_docs.sh. Не редактировать вручную. -->

# Основной набор (сильный ПК) — сводка пакетов

Источник: `manifest/*.conf`. Файл создан генератором, руками не править.

## Поддерживаемые дистрибутивы

- `arch`
- `debian`

## `arch`

### Пакеты по группам

| Группа | Пакеты |
|---|---|
| `core` | curl, wget, gnupg, net-tools, git, base-devel, pkgconf, openssl, tree, bat, ripgrep, fd, fzf, pass, jq, git-lfs, flatpak, yazi, ffmpeg, 7zip, poppler, zoxide, resvg, ImageMagick |
| `langs` | python, python-pip, python-pipx, python-virtualenv, jdk21-openjdk, jdk-openjdk, maven, gradle, nodejs-lts-jod, npm, rustup |
| `build` | cmake, ninja, meson |
| `db` | postgresql, dbeaver |
| `editors` | neovim, obsidian, texlive-meta |
| `terminal` | fish, starship, kitty |
| `devtools` | docker, docker-compose, btop, lazygit, tealdeer, dust, github-cli |
| `tools` | uv, opencode |
| `media` | wireshark-qt, mpv, klavaro, mitmproxy |
| `wm` | adw-gtk-theme, gpu-screen-recorder, xdg-desktop-portal, xdg-desktop-portal-wlr |
| `fonts` | ttf-jetbrains-mono-nerd |
| `misc` | waypaper, zram-generator |

### Шаги до установки пакетов (PRE_STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| — | _(нет)_ | |

### Шаги установки (STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `cmd` | `git lfs install` | Git LFS: инициализация для всех репозиториев пользователя |
| `cmd` | `command -v uv >/dev/null 2>&1 \|\| sudo -u "kirillrmnv" bash -c 'curl -LsSf https://astral.sh/uv/install.sh \| sh'` | uv: на Arch ставится пакетом, на Debian — скриптом |
| `uv` | `sudo -u "kirillrmnv" uv tool install --python 3.13 posting` | posting: TUI-клиент для тестирования API |
| `optional` | `sudo -u "kirillrmnv" pipx install ghgrab` | ghgrab: загрузчик файлов с GitHub (нужен pipx) |
| `script` | `command -v starship >/dev/null 2>&1 \|\| curl -sS https://starship.rs/install.sh \| sh` | starship: пропускается, если уже есть в PATH |
| `script` | `bash -c "$(curl -sLo- https://superfile.dev/install.sh)"` | superfile: файловый менеджер в терминале |
| `script` | `curl -fsSL https://pi.dev/install.sh \| sh` | pi: coding agent |
| `optional` | `sudo -u "kirillrmnv" env HOME="/home/kirillrmnv" bash "/home/kirillrmnv/Scripts/Installation/common/pi_extensions.sh"` | pi: расширения billion-context, modern-web-guidance, pi-subagents, pi-web-access, vision, pi-plan-mode |
| `script` | `curl https://raw.githubusercontent.com/sinelaw/fresh/refs/heads/master/scripts/install.sh \| sh` | fresh: текстовый редактор |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl -f https://zed.dev/install.sh \| sh'` | zed: редактор (в ~/.local/bin реального пользователя) |
| `cmd` | `sudo -u "kirillrmnv" fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish \| source && fisher install jorgebucaran/fisher'` | fisher: менеджер плагинов fish |
| `systemd` | `sudo systemctl enable --now docker` | docker: включение сервиса (если пакет уже был) |
| `cmd` | `sudo usermod -aG docker "kirillrmnv"` | группа docker: требуется logout/reboot |
| `cmd` | `grep -q '^/usr/bin/fish$' /etc/shells \|\| echo '/usr/bin/fish' \| sudo tee -a /etc/shells >/dev/null; chsh -s /usr/bin/fish "kirillrmnv"` | fish как оболочка по умолчанию: требуется logout/reboot |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl -LsSf https://llama.app/install.sh \| sh'` | llama.cpp: сборка из исходников (долго, можно пропустить --only) |
| `cmd` | `if ! command -v yay >/dev/null 2>&1; then sudo pacman -S --needed --noconfirm git base-devel && rm -rf /tmp/yay && sudo -u "kirillrmnv" git clone https://aur.archlinux.org/yay.git /tmp/yay && sudo -u "kirillrmnv" bash -c 'cd /tmp/yay && makepkg -si --noconfirm'; fi` | bootstrap AUR-пакетов: установка yay (если ещё нет) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm pgadmin4` | PGAdmin 4 (веб-интерфейс к PostgreSQL) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm oxker-bin` | TUI-монитор docker-контейнеров |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm mpvpaper` | анимированные обои через MPV |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm google-chrome` | Google Chrome |
| `optional` | `sudo -u "kirillrmnv" yay -S --noconfirm windscribe-cli-v2-bin` | Windscribe CLI (пропускается, если не соберётся) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm ghgrab-bin` | загрузчик файлов с GitHub |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm linux-wallpaperengine-git` | linux-wallpaperengine (см. wallpaper-engine/README.md) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm lazysql` | lazysql: TUI для MySQL |
| `paru` | `sudo -u "kirillrmnv" paru -S --noconfirm toofan-bin` | toofan (в исходном скрипте вызывается через paru, не yay) |
| `systemd` | `sudo systemctl enable --now postgresql` | PostgreSQL: включение сервиса |
| `cmd` | `if [ -e /etc/systemd/zram-generator.conf ]; then sudo cp -a /etc/systemd/zram-generator.conf /etc/systemd/zram-generator.conf.bak; fi` | zram: бэкап существующего конфига, если он был |
| `cmd` | `printf '%s\n' '[zram0]' 'compression-algorithm = zstd' 'zram-size = ram / 2' 'swap-priority = 100' 'fs-type = swap' \| sudo tee /etc/systemd/zram-generator.conf >/dev/null` | zram: конфиг zram-generator (размер = ram / 2) |
| `systemd` | `sudo systemctl daemon-reload && sudo systemctl restart systemd-zram-setup@zram0.service && sudo systemctl start dev-zram0.swap` | zram: применить конфиг и включить своп сейчас |

## `debian`

### Пакеты по группам

| Группа | Пакеты |
|---|---|
| `core` | curl, wget, gpg, gnupg2, apt-transport-https, ca-certificates, git, build-essential, tree, bat, ripgrep, fd-find, fzf, pass, jq, git-lfs, flatpak, net-tools, software-properties-common |
| `langs` | python3-pip, python3-pipx, python3.12, python3.12-venv, openjdk-21-jdk, openjdk-25-jdk, openjdk-25-source, maven, gradle, pkg-config, libssl-dev |
| `build` | meson, ninja-build, gcc, libwayland-dev, libpipewire-0.3-dev, libsystemd-dev |
| `db` | postgresql, postgresql-contrib |
| `editors` | neovim, texlive-full, texstudio |
| `terminal` | fish |
| `devtools` | libopenblas-dev, libopenblas0 |
| `tools` | _(нет)_ |
| `media` | mpv, libmpv-dev, klavaro, chafa |
| `wm` | _(нет)_ |
| `fonts` | _(нет)_ |
| `misc` | libfuse2, libgtk-4-1, libadwaita-1-0, libvte-2.91-0, gnome-shell-extension-manager, gnome-software-plugin-flatpak |

### Шаги до установки пакетов (PRE_STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `repo` | `sudo add-apt-repository ppa:deadsnakes/ppa -y && sudo apt update` | PPA deadsnakes: свежие python3.12 |
| `repo` | `sudo curl -fsSL https://deb.nodesource.com/setup_lts.x \| sudo -E bash -` | NodeSource: Node.js LTS (в apt слишком старый) |
| `repo` | `sudo add-apt-repository ppa:neovim-ppa/unstable -y && sudo apt update` | PPA neovim-ppa: свежий Neovim |
| `repo` | `sudo add-apt-repository ppa:sunderme/texstudio -y && sudo apt update` | PPA texstudio: TeXstudio |
| `repo` | `sudo curl -fsSL https://www.pgadmin.org/static/packages_pgadmin_org.pub \| sudo gpg --dearmor -o /usr/share/keyrings/packages-pgadmin-org.gpg && sudo sh -c 'echo "deb [signed-by=/usr/share/keyrings/packages-pgadmin-org.gpg] https://ftp.postgresql.org/pub/pgadmin/pgadmin4/apt/$(lsb_release -cs) pgadmin4 main" > /etc/apt/sources.list.d/pgadmin4.list' && sudo apt update` | репозиторий PGAdmin 4 |
| `cmd` | `if ! command -v docker >/dev/null 2>&1; then curl -fsSL https://get.docker.com -o /tmp/get-docker.sh && sudo sh /tmp/get-docker.sh && rm -f /tmp/get-docker.sh; fi` | Docker CE: в Ubuntu нет в стандартном репозитории |

### Шаги установки (STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `cmd` | `git lfs install` | Git LFS: инициализация для всех репозиториев пользователя |
| `cmd` | `command -v uv >/dev/null 2>&1 \|\| sudo -u "kirillrmnv" bash -c 'curl -LsSf https://astral.sh/uv/install.sh \| sh'` | uv: на Arch ставится пакетом, на Debian — скриптом |
| `uv` | `sudo -u "kirillrmnv" uv tool install --python 3.13 posting` | posting: TUI-клиент для тестирования API |
| `optional` | `sudo -u "kirillrmnv" pipx install ghgrab` | ghgrab: загрузчик файлов с GitHub (нужен pipx) |
| `script` | `command -v starship >/dev/null 2>&1 \|\| curl -sS https://starship.rs/install.sh \| sh` | starship: пропускается, если уже есть в PATH |
| `script` | `bash -c "$(curl -sLo- https://superfile.dev/install.sh)"` | superfile: файловый менеджер в терминале |
| `script` | `curl -fsSL https://pi.dev/install.sh \| sh` | pi: coding agent |
| `optional` | `sudo -u "kirillrmnv" env HOME="/home/kirillrmnv" bash "/home/kirillrmnv/Scripts/Installation/common/pi_extensions.sh"` | pi: расширения billion-context, modern-web-guidance, pi-subagents, pi-web-access, vision, pi-plan-mode |
| `script` | `curl https://raw.githubusercontent.com/sinelaw/fresh/refs/heads/master/scripts/install.sh \| sh` | fresh: текстовый редактор |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl -f https://zed.dev/install.sh \| sh'` | zed: редактор (в ~/.local/bin реального пользователя) |
| `cmd` | `sudo -u "kirillrmnv" fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish \| source && fisher install jorgebucaran/fisher'` | fisher: менеджер плагинов fish |
| `systemd` | `sudo systemctl enable --now docker` | docker: включение сервиса (если пакет уже был) |
| `cmd` | `sudo usermod -aG docker "kirillrmnv"` | группа docker: требуется logout/reboot |
| `cmd` | `grep -q '^/usr/bin/fish$' /etc/shells \|\| echo '/usr/bin/fish' \| sudo tee -a /etc/shells >/dev/null; chsh -s /usr/bin/fish "kirillrmnv"` | fish как оболочка по умолчанию: требуется logout/reboot |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl -LsSf https://llama.app/install.sh \| sh'` | llama.cpp: сборка из исходников (долго, можно пропустить --only) |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl --proto "=https" --tlsv1.2 -sSf https://sh.rustup.rs \| sh -s -- -y'` | Rust toolchain (rustup), в ~/.cargo |
| `script` | `curl -fsSL https://opencode.ai/install \| bash` | opencode: AI-ассистент для кода |
| `cargo` | `sudo -u "kirillrmnv" bash -c 'source "/home/kirillrmnv/.cargo/env" && cargo install oxker'` | oxker: TUI-монитор docker-контейнеров |
| `brew` | `brew install btop` | btop: монитор ресурсов (из Homebrew) |
| `brew` | `brew install lazygit` | lazygit: TUI для git (из Homebrew) |
| `brew` | `brew install zoxide` | zoxide: умный cd (из Homebrew) |
| `brew` | `brew install dust` | dust: современный du (из Homebrew) |
| `cmd` | `[ -x /usr/bin/batcat ] && [ ! -e /usr/local/bin/bat ] && sudo ln -s /usr/bin/batcat /usr/local/bin/bat; [ -x /usr/bin/fdfind ] && [ ! -e /usr/local/bin/fd ] && sudo ln -s /usr/bin/fdfind /usr/local/bin/fd` | симлинки bat/fd на привычные имена |
| `cmd` | `DEBIAN_FRONTEND=noninteractive sudo dpkg-reconfigure wireshark-common` | права на захват дампов без root: noninteractive, чтобы не висеть на диалоге |
| `url_extract` | `mkdir -p "/home/kirillrmnv/.local/share/fonts" && curl -fsSL -o /tmp/JetBrainsMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip && unzip -o /tmp/JetBrainsMono.zip -d "/home/kirillrmnv/.local/share/fonts/" && rm -f /tmp/JetBrainsMono.zip && sudo -u "kirillrmnv" fc-cache -f` | Nerd Font JetBrains Mono: в apt нет, тянем zip с GitHub |
| `build` | `git clone --single-branch --depth 1 https://github.com/GhostNaN/mpvpaper /tmp/mpvpaper && cd /tmp/mpvpaper && meson setup build --prefix=/usr/local && ninja -C build && ninja -C build install && rm -rf /tmp/mpvpaper` | mpvpaper: анимированные обои (сборка из исходников) |
| `manual` | `Скачай и установи Obsidian вручную: https://obsidian.md/download` | Obsidian не имеет стабильной ссылки на .deb: в исходном скрипте была зашита версия 1.12.4, которая протухает. Качай с официальной страницы. |
| `cmd` | `grep -q 'JAVA_HOME' "/home/kirillrmnv/.bashrc" \|\| printf 'export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64\nexport PATH=$JAVA_HOME/bin:$PATH\n' >> "/home/kirillrmnv/.bashrc"` | JAVA_HOME в ~/.bashrc (в исходном скрипте был только export в этой сессии и терялся) |
| `cmd` | `grep -q '.local/bin' "/home/kirillrmnv/.bashrc" \|\| printf 'export PATH="$HOME/.local/bin:$PATH"\n' >> "/home/kirillrmnv/.bashrc"` | каталог ~/.local/bin в PATH |
| `systemd` | `sudo systemctl enable --now postgresql` | PostgreSQL: включение сервиса |

