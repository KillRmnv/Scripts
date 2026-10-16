# `decl/` — декларативная установка основного набора

Список пакетов хранится в манифестах (`../manifest/`), а не в длинных
`sudo`-строках внутри скриптов. Парсер и порядок работы — в `../lib/manifest.sh`.

## Запуск

```bash
cd Installation

# 1. Посмотреть план (ничего не выполняется, sudo не нужен):
bash decl/install.sh arch --dry-run
bash decl/install.sh debian --dry-run

# 2. Посмотреть список групп:
bash decl/install.sh arch --list

# 3. Поставить:
sudo bash decl/install.sh arch
sudo bash decl/install.sh debian

# 4. Поставить только часть (например, терминал и медиа):
sudo bash decl/install.sh debian --only terminal media
```

Опции: `--dry-run`, `--plan` (план + подтверждение), `--list`, `--only <группа>`.

**Первый запуск всегда делайте с `--dry-run`.** Скрипт идёт по списку из
манифеста и выполняет его дословно, включая `curl … | sh` от имени
пользователя; отменить на середине можно только руками.

## Проверка

```bash
bash decl/check.sh
```

Это единственная автопроверка в репозитории. Она ничего не ставит и не требует
root. Проверяет: `bash -n` по всем скриптам `Installation/`, корректность
манифестов обоих наборов (покрытие групп, формат записей, https вместо http,
запрет `$USER`/`$HOME` в командах), наличие всех ожидаемых дистрибутивов и
наличие старых фолбэк-скриптов.

## Документация

```bash
bash decl/gen_docs.sh
```

Генерирует `decl/MANIFEST.md` и `low_end/decl/MANIFEST.md` из манифестов.
`Installation/README.md`, `Installation/OVERVIEW.md` и
`Installation/low_end/README.md` генератор **не трогает** — они исторические.

## Старые скрипты — не удалять

`arch_based/`, `debian_based/`, `common/` и `package_managers/` лежат рядом и
работают как раньше. Если декларативный путь не подошёл, пользуйтесь ими.
`decl/check.sh` специально следит, чтобы они остались на месте.

## Отличия от старого поведения

Новый путь — не побайтовая копия старых скриптов. Ниже список намеренных
изменений; каждое из них исправляет реальный дефект.

### `debian_based/main.sh`

| Было | Стало | Почему |
|---|---|---|
| `exec fish` в строке 163 | шагов больше нет | `exec` заменял процесс скрипта, из-за чего 8 блоков ниже (git-lfs, mpvpaper, zoxide, dust, klavaro, chafa, jq, net-tools) **никогда не выполнялись** |
| `uv` устанавливался дважды (строки 123 и 168) | один условный шаг | дубликат |
| `python3 -m venv myenv` + `pip install zev` | шага нет | venv создавался в текущем каталоге, откуда запускали скрипт; пакет был бесполезен |
| `git clone mpvpaper` без возврата `cd` | клон в `/tmp` с `--depth 1` и уборкой за собой | падал бы при любом запуске не из домашнего каталога |
| `brew install btop/lazygit/zoxide/dust` молча | `MANIFEST_REQUIRES_BREW=1` + префлайт | скрытая зависимость от `package_managers/install_brew.sh`; теперь `install.sh` падает **до** любых `sudo` с понятным текстом |
| Obsidian `1.12.4_amd64.deb` | шаг `manual` | версия зашита в URL и протухает |
| `dpkg-reconfigure wireshark-common` | `DEBIAN_FRONTEND=noninteractive` | иначе скрипт висит на диалоге |
| `export JAVA_HOME` только в этой сессии | запись в `~/.bashrc` | значение терялось после выхода |
| нет симлинков `bat`/`fd` | добавлены | как в `low_end/debian.sh`: apt даёт `batcat` и `fd-find` |
| нет `.bashrc` для PATH | добавлен | повторяет шаг из исходного скрипта |

### `arch_based/main_install.sh`

| Было | Стало | Почему |
|---|---|---|
| `chsh -s /usr/bin/fish` под `sudo` | `chsh … "$REAL_USER"` | под `sudo` менялась оболочка **root**, а не пользователя |
| `fish -c "… fisher install …"` под `sudo` | `sudo -u "$REAL_USER" fish -c …` | fisher ставился в `/root/.config/fish` |
| `bash decl`-зависимый `pipx install ghgrab` (падал) | `python-pipx` в группе `langs` | без pipx шаг обрывал установку на `set -e` |
| `curl -f zed.dev/install.sh` от root | от реального пользователя | иначе бинарник в `/root/.local` |
| PostgreSQL не включался | `systemctl enable --now postgresql` | как в `low_end/arch.sh` |

### `arch_based/aur_packages.sh`

| Было | Стало | Почему |
|---|---|---|
| `git clone /tmp/yay && makepkg` под `sudo` | `sudo -u "$REAL_USER" … makepkg` | makepkg запрещено запускать от root |
| `paru -S toofan-bin` рядом с `yay` | сохранено как есть, с комментарием | это локальное состояние машины, не опечатка |

### Общее (`common/*.sh`)

| Было | Стало | Почему |
|---|---|---|
| каждый инструмент ставился безусловно | шаги с проверкой (`command -v …`) | starship ставится пакетом на Arch и скриптом в `cli_tools.sh` — двойная установка |
| llama.cpp отдельным шагом сети | шаг в общих манифестах | сохраняет порядок «после остального» |

## Формат манифеста

Подробно — в шапке `../lib/manifest.sh`. Коротко:

- `scheme.conf` — версия формата, имя набора, группы и их порядок.
- `common.conf` — шаги, общие для всех дистрибутивов.
- `<дистрибутив>.conf` — `PKG[группа]` для пакетного менеджера, `PRE_STEPS`
  (внешние репозитории, выполняются **до** пакетов) и `STEPS` (остальное).
- Запись шага: `ВИД@@КОМАНДА@@ПРИМЕЧАНИЕ`. Разделитель — `@@`, потому что в
  командах есть пайпы.
- Подставляются `$REAL_USER`, `$REAL_HOME`, `$M_TOP`. Использовать `$USER` и
  `$HOME` запрещено — валидатор это проверяет, потому что под `sudo` они
  указывают на root.
- Порядок выполнения: `PRE_STEPS` → группы → `common.conf` → `<дистрибутив>.conf`.

Виды шагов: `pkg`/`aur`/`paru`/`repo`/`script`/`uv`/`pipx`/`cargo`/`brew`/`deb`/
`url_extract`/`build`/`manual`/`delegate`/`systemd`/`runit`/`optional`/`cmd`.

## Известные ограничения

- `MANIFEST.md` содержит уже подставленные `$REAL_USER`/`$REAL_HOME` вашей
  машины, потому что генерируется на ней. Это документация, не исполняемый
  файл.
- Манифесты не умеют «откатывать» уже установленное: это установщик, а не
  менеджер состояния. Повторный запуск безопасен лишь настолько, насколько
  шаги идемпотентны (`command -v`, `grep -q`, `[ ! -e ]`).
- `Installation/README.md` и `Installation/OVERVIEW.md` по-прежнему устарели:
  они упоминают несуществующие `debian_based/ubuntu.sh`, `gh_ubuntu.sh`,
  `fish_ubuntu.sh`, `jq_ubuntu.sh`, `wm_de.sh`, `hyprland.sh`. Реальные имена —
  `main.sh`, `gh.sh`, `fish.sh`. Проверяй по `decl/check.sh` и манифестам.