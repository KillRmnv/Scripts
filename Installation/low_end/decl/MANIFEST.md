<!-- СГЕНЕРИРОВАНО: bash decl/gen_docs.sh. Не редактировать вручную. -->

# Набор low_end (слабый / запасной ПК) — сводка пакетов

Источник: `low_end/manifest/*.conf`. Файл создан генератором, руками не править.

## Поддерживаемые дистрибутивы

- `arch`
- `debian`
- `void`

## `arch`

### Пакеты по группам

| Группа | Пакеты |
|---|---|
| `core` | curl, wget, gnupg, net-tools, git, base-devel, pkgconf, openssl, tree, bat, ripgrep, fd, fzf, pass, jq, chafa, git-lfs, flatpak, mitmproxy, unzip, zram-generator |
| `langs` | python, python-pip, python-pipx, jdk-openjdk, uv |
| `db` | sqlite, postgresql |
| `editors` | neovim |
| `terminal` | fish, kitty, alacritty |
| `devtools` | btop, lazygit, zoxide, github-cli |
| `wm` | xorg-server, dmenu, awesome, maim, xclip |
| `fonts` | ttf-jetbrains-mono-nerd |
| `docker` | docker, docker-compose |

### Шаги до установки пакетов (PRE_STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| — | _(нет)_ | |

### Шаги установки (STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `delegate` | `/home/kirillrmnv/Scripts/Installation/low_end/external_tools.sh` | внешние инструменты без пакетного менеджера: fisher, posting, pi, fresh, zed |
| `cmd` | `python3 -m pip install --upgrade pip` | обновление системного pip (в ../debian.sh эта строка намеренно удалена из-за PEP 668; здесь дистрибутив не помечает pip как EXTERNALLY-MANAGED) |
| `systemd` | `sudo systemctl enable --now postgresql` | PostgreSQL |
| `systemd` | `sudo systemctl enable --now docker` | docker |
| `cmd` | `sudo usermod -aG docker "kirillrmnv"` | группа docker: требуется logout/reboot |
| `cmd` | `grep -q '^/usr/bin/fish$' /etc/shells \|\| echo '/usr/bin/fish' \| sudo tee -a /etc/shells >/dev/null; chsh -s /usr/bin/fish "kirillrmnv"` | fish как оболочка по умолчанию |
| `cmd` | `if [ -e /etc/systemd/zram-generator.conf ]; then sudo cp -a /etc/systemd/zram-generator.conf /etc/systemd/zram-generator.conf.bak; fi` | zram: бэкап существующего конфига, если он был |
| `cmd` | `printf '%s\n' '[zram0]' 'compression-algorithm = zstd' 'zram-size = ram / 2' 'swap-priority = 100' 'fs-type = swap' \| sudo tee /etc/systemd/zram-generator.conf >/dev/null` | zram: конфиг zram-generator (размер = ram / 2) |
| `systemd` | `sudo systemctl daemon-reload && sudo systemctl restart systemd-zram-setup@zram0.service && sudo systemctl start dev-zram0.swap` | zram: применить конфиг и включить своп сейчас |
| `cmd` | `if ! command -v yay >/dev/null 2>&1; then sudo pacman -S --needed --noconfirm git base-devel && rm -rf /tmp/yay && sudo -u "kirillrmnv" git clone https://aur.archlinux.org/yay.git /tmp/yay && sudo -u "kirillrmnv" bash -c 'cd /tmp/yay && makepkg -si --noconfirm'; fi` | bootstrap AUR-пакетов: установка yay (если ещё нет) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm ghgrab-bin` | загрузчик файлов с GitHub |
| `optional` | `sudo -u "kirillrmnv" yay -S --noconfirm windscribe-cli-v2-bin` | Windscribe CLI (пропускается, если не соберётся) |
| `aur` | `sudo -u "kirillrmnv" yay -S --noconfirm dbeaver-bin` | DBeaver CE |

## `debian`

### Пакеты по группам

| Группа | Пакеты |
|---|---|
| `core` | curl, wget, gnupg, net-tools, git, build-essential, pkg-config, libssl-dev, openssl, tree, bat, ripgrep, fd-find, fzf, pass, jq, chafa, git-lfs, flatpak, unzip |
| `langs` | python3, python3-pip, openjdk-21-jdk, pipx |
| `db` | sqlite3, postgresql, postgresql-contrib |
| `editors` | neovim |
| `terminal` | fish, kitty, alacritty |
| `devtools` | btop |
| `wm` | xorg, dmenu, awesome, maim, xclip |
| `fonts` | _(нет)_ |
| `docker` | _(нет)_ |

### Шаги до установки пакетов (PRE_STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `repo` | `curl -fsSL https://yazi-rs.github.io/builds/yazi-keyring.gpg \| sudo tee /usr/share/keyrings/yazi-keyring.gpg >/dev/null && echo 'deb [signed-by=/usr/share/keyrings/yazi-keyring.gpg] https://yazi-rs.github.io/builds/ stable main' \| sudo tee /etc/apt/sources.list.d/yazi.list >/dev/null && sudo apt update` | репозиторий yazi (файловый менеджер) |

### Шаги установки (STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `delegate` | `/home/kirillrmnv/Scripts/Installation/low_end/external_tools.sh` | внешние инструменты без пакетного менеджера: fisher, posting, pi, fresh, zed |
| `cmd` | `[ -x /usr/bin/batcat ] && [ ! -e /usr/local/bin/bat ] && sudo ln -s /usr/bin/batcat /usr/local/bin/bat; [ -x /usr/bin/fdfind ] && [ ! -e /usr/local/bin/fd ] && sudo ln -s /usr/bin/fdfind /usr/local/bin/fd` | Debian ставит bat как batcat, а fd как fd-find (конфликт имён в apt) — делаем привычные симлинки |
| `script` | `sudo -u "kirillrmnv" bash -c 'curl -LsSf https://astral.sh/uv/install.sh \| sh'` | uv: обходит PEP 668 |
| `uv` | `sudo -u "kirillrmnv" uv tool install mitmproxy` | mitmproxy: перехват трафика |
| `script` | `sudo -u "kirillrmnv" sh -c 'curl -f https://zed.dev/install.sh \| sh'` | zed: иначе бинарник попал бы в /root/.local |
| `repo` | `wget -qO- https://dbeaver.io/debs/dbeaver.gpg.key \| sudo gpg --dearmor -o /usr/share/keyrings/dbeaver.gpg.key && echo 'deb [signed-by=/usr/share/keyrings/dbeaver.gpg.key] https://dbeaver.io/debs/dbeaver-ce /' \| sudo tee /etc/apt/sources.list.d/dbeaver.list >/dev/null && sudo apt update` | репозиторий DBeaver CE |
| `cmd` | `sudo apt install -y dbeaver-ce` | DBeaver CE: графический клиент к БД |
| `url_extract` | `mkdir -p "/home/kirillrmnv/.local/share/fonts" && curl -fsSL -o /tmp/JetBrainsMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip && unzip -o /tmp/JetBrainsMono.zip -d "/home/kirillrmnv/.local/share/fonts/" && rm -f /tmp/JetBrainsMono.zip && sudo -u "kirillrmnv" fc-cache -f` | Nerd Font JetBrains Mono: в apt нет |
| `cmd` | `if ! command -v docker >/dev/null 2>&1; then curl -fsSL https://get.docker.com -o /tmp/get-docker.sh && sudo sh /tmp/get-docker.sh && rm -f /tmp/get-docker.sh; fi` | docker CE: в Ubuntu нет в стандартном репозитории |
| `cmd` | `sudo usermod -aG docker "kirillrmnv"` | группа docker: требуется logout/reboot |
| `script` | `if ! command -v lazygit >/dev/null 2>&1; then V=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest \| grep -Po '"tag_name": *"v\K[^"]*') && curl -Lo /tmp/lazygit.tar.gz https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${V}_Linux_x86_64.tar.gz && tar xf /tmp/lazygit.tar.gz -C /tmp lazygit && sudo mv /tmp/lazygit /usr/local/bin/ && rm -f /tmp/lazygit.tar.gz; fi` | lazygit: в apt нет, ставится из релиза GitHub |
| `script` | `if ! command -v zoxide >/dev/null 2>&1; then sudo -u "kirillrmnv" sh -c 'curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh \| sh'; fi` | zoxide: умный cd |
| `repo` | `if ! command -v gh >/dev/null 2>&1; then (type -p wget >/dev/null \|\| (sudo apt update && sudo apt install wget -y)) && sudo mkdir -p -m 755 /etc/apt/keyrings && wget -nv -O /tmp/gh.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg && sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null < /tmp/gh.gpg && rm -f /tmp/gh.gpg && sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg && sudo mkdir -p -m 755 /etc/apt/sources.list.d && echo 'deb [arch='$(dpkg --print-architecture)' signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main' \| sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null && sudo apt update && sudo apt install gh -y; fi` | GitHub CLI из официального репозитория |
| `cmd` | `grep -q '^/usr/bin/fish$' /etc/shells \|\| echo '/usr/bin/fish' \| sudo tee -a /etc/shells >/dev/null; chsh -s /usr/bin/fish "kirillrmnv"` | fish как оболочка по умолчанию |
| `deb` | `if ! command -v windscribe >/dev/null 2>&1; then curl -fsSL -o /tmp/windscribe.deb 'https://assets.windscribe.com/clients/linux/latest?platform=ubuntu' && (sudo dpkg -i /tmp/windscribe.deb \|\| sudo apt -f install -y) && rm -f /tmp/windscribe.deb; fi` | Windscribe: официальный .deb |
| `manual` | `ghgrab не имеет пакета для Debian: скачай бинарник вручную со страницы релизов GitHub и положи в /usr/local/bin` | в ../debian.sh на это место стоял вывод-подсказка; автоматической установки нет |

## `void`

### Пакеты по группам

| Группа | Пакеты |
|---|---|
| `core` | curl, wget, gnupg, net-tools, git, base-devel, pkgconf, openssl, tree, bat, ripgrep, fd, fzf, pass, jq, unzip, xtools, yazi, ffmpeg, 7zip, poppler, zoxide, resvg, ImageMagick |
| `langs` | python3, python3-pip, python3-pipx, openjdk17, uv |
| `db` | sqlite, postgresql |
| `editors` | neovim |
| `terminal` | fish-shell, kitty, alacritty |
| `devtools` | btop, lazygit, zoxide, github-cli |
| `wm` | xorg-server, dmenu, awesome, maim, xclip |
| `fonts` | font-jetbrains-mono |
| `docker` | docker, docker-compose |

### Шаги до установки пакетов (PRE_STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| — | _(нет)_ | |

### Шаги установки (STEPS)

| Вид | Команда | Зачем |
|---|---|---|
| `delegate` | `/home/kirillrmnv/Scripts/Installation/low_end/external_tools.sh` | внешние инструменты без пакетного менеджера: fisher, posting, pi, fresh, zed |
| `cmd` | `sudo pipx ensurepath` | путь pipx в PATH |
| `cmd` | `sudo -u "kirillrmnv" pipx install uv` | uv через pipx (рекомендуемый способ для Void) |
| `cmd` | `sudo mkdir -p /var/lib/postgres && sudo chown postgres:postgres /var/lib/postgres && sudo chmod 700 /var/lib/postgres && if [ ! -d /var/lib/postgres/data ]; then sudo -u postgres initdb -D /var/lib/postgres/data; fi` | ручная инициализация кластера PostgreSQL (в Void нет автоматической) |
| `runit` | `sudo ln -sfn /etc/sv/postgresql /var/service/` | включение PostgreSQL через runit |
| `runit` | `sudo ln -sfn /etc/sv/docker /var/service/` | включение docker через runit |
| `cmd` | `sudo usermod -aG docker "kirillrmnv"` | группа docker: требуется logout/reboot |
| `cmd` | `grep -q '^/usr/bin/fish$' /etc/shells \|\| echo '/usr/bin/fish' \| sudo tee -a /etc/shells >/dev/null; sudo chsh -s /usr/bin/fish "kirillrmnv"` | fish как оболочка по умолчанию |
| `cmd` | `sudo xbps-install -S --yes dbeaver` | DBeaver |

