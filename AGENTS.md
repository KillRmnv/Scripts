# AGENTS.md

Personal dotfiles + workstation provisioning scripts. **Not a software project**: no build, test, lint, typecheck, CI, pre-commit, or package manifest. Do not invent or run such commands. There is also no `opencode.json`.

Docs and script comments are in **Russian** — keep new prose/messages in Russian to match.

## Layout mirrors XDG paths
Each top-level dir maps to a location under `$HOME`, not to one app:
- `IDE/nvim/` → `~/.config/nvim`
- `IDE/vscode/`, `IDE/zed/`, `IDE/c++ vs code/`, `IDE/python vs code/` → editor configs (dir names contain spaces — quote paths)
- `Shell/fish/` → `~/.config/fish`; `Shell/bashrc`, `Shell/zsh.sh` → rc files
- `Terminal/kitty/`, `Terminal/ghostty/`, `Terminal/wezterm/`, `Terminal/warp-terminal/` → terminal configs
- `wm/niri/`, `wm/awesome/` → window-manager configs (`wm/awesome/AGENTS.md` documents that one)
- `etc/` → misc dotfiles (`starship.toml`, `settings.json`, `userChrome.css`, fonts, `Network.md`) + `clean_up.sh`, `find_dirs.sh`
- `grub/themes` → boot theming (`hyprshade/shaders` currently deleted in the working tree)

Edits here are not live until deployed to the real config path. Keep filenames as-is — some intentionally lack extensions (`IDE/c++ vs code/tasks C++`, `etc/fonts`, `grub/themes`).

## Manual verification (no test suite)
- **Now there is one:** `bash Installation/decl/check.sh` — `bash -n` over every script in `Installation/`, manifest validation for both sets, presence of the legacy fallback scripts. Run it after touching any installer.
- Shell: `bash -n <script>` — the only other cheap check. Many scripts are `sudo` + `set -e` and mutate the system; read before running, never run as a "dry test".
- Installers: always preview first with `--dry-run` (prints the resolved command list, executes nothing).
- Neovim Lua: `luac -p` / `stylua --check` (stylua comes from Mason inside nvim).
- Reload instead of rebuilding: awesome `Mod4+Ctrl+R`; niri/kitty are read at startup.

## Installation: two parallel paths, both valid
There is a **declarative** path (new) and the **legacy scripts** (kept as a deliberate fallback). Never delete the legacy ones — `decl/check.sh` fails if they disappear.

Declarative (data in manifests, logic in one library):
- `Installation/lib/manifest.sh` — shared parser/validator/runner used by both sets. Format is documented in its header.
- `Installation/manifest/` + `Installation/decl/install.sh` → main set (strong PC), `arch` + `debian`.
- `Installation/low_end/manifest/` + `Installation/low_end/decl/install.sh` → **separate** weak-PC set, `arch` + `debian` + `void`. It is not a trimmed main set; its groups and service handling differ (runit on Void, manual `initdb`, `fish-shell` package name, `font-jetbrains-mono` is *not* a Nerd Font). Do not merge the two sets.
- Commands: `bash Installation/decl/check.sh`, `bash Installation/decl/gen_docs.sh`, and `bash <set>/decl/install.sh <distro> --dry-run|--list|--only <group>`.

Editing an installer:
- Package lists belong in `manifest/<distro>.conf` under `PKG[group]`; `scheme.conf` fixes the group list and its order.
- Step records are `ВИД@@КОМАНДА@@ПРИМЕЧАНИЕ` — the separator is `@@` **not** `|`, because payloads contain pipes (`curl … | sh`).
- `PRE_STEPS` (external repos) run **before** packages; `STEPS` run after, `common.conf` before `<distro>.conf`.
- Only `$REAL_USER`, `$REAL_HOME`, `$M_TOP` may be referenced — `$USER`/`$HOME` are rejected by the validator because under `sudo` they mean root. This check has already caught real bugs.
- Manifests are sourced inside a function, so every array must be declared with `-g` (`declare -gA` / `declare -ga`); distro files append with `STEPS+=(...)` or they clobber `common.conf`.
- Generated `MANIFEST.md` files contain machine-specific `$REAL_USER` paths; they are docs, not runnable.

Legacy (untouched, still working):
- Arch/CachyOS: `arch_based/main_install.sh` → `arch_based/aur_packages.sh` → optional `arch_based/games.sh` (pacman gaming/AMD stack) and `arch_based/aur_games.sh` (yay gaming) → `common/language_packages.sh` → `common/llama_cpp.sh`. `main_install.sh` is also where Fish becomes the default shell (`chsh`).
- Debian/Ubuntu: `debian_based/main.sh` → optional `debian_based/gh.sh`, `debian_based/fish.sh` → `package_managers/install_brew.sh` → `common/language_packages.sh`.
- `common/cli_tools.sh` installs non-package-manager tools (starship/superfile/pi/fresh/zed); `common/network.sh` is a one-liner that sets the TTL 65 iptables rule (see `etc/Network.md`).
- `low_end/{arch,debian,void}.sh` run separately with `sudo bash <distro>.sh` and each ends by calling `external_tools.sh` via `$SCRIPT_DIR` (never run that manually; the declarative path calls it with a `delegate` step instead of duplicating the list). When editing these, preserve the `SCRIPT_DIR` + `REAL_USER="${SUDO_USER:-$USER}"` / `REAL_HOME="$(getent passwd ...)"` preamble.
- Requires a reboot/logout afterwards for the `docker` group and default shell to take effect.
- `aur_packages.sh` mixes `yay` and a stray `paru` call; treat that as intentional local state, not a typo to "fix" blindly.
- `decl/README.md` lists every intentional behavioural difference from the legacy scripts (e.g. `debian_based/main.sh` line 163 `exec fish` silently skipped 8 blocks; `chsh` under `sudo` changed root's shell; `makepkg` cannot run as root). Read it before "fixing" a manifest to match an old script.

### Docs drift from scripts
`Installation/README.md`, `Installation/OVERVIEW.md` and `Installation/low_end/README.md` are stale in places — trust the scripts. Known mismatches: `debian_based/ubuntu.sh`, `gh_ubuntu.sh`, `fish_ubuntu.sh`, `jq_ubuntu.sh`, `wm_de.sh`, `hyprland.sh` do not exist (real names: `main.sh`, `gh.sh`, `fish.sh`); there is **no** `low_end/alpine.sh` even though `low_end/README.md` describes one at length; `common/language_packages.sh` now only installs `posting` (via uv) and `ghgrab` (pipx). Don't "fix" a script to match the README.

## Shell / Fish
- `Shell/fish/` has only `config.fish`, `fish_plugins`, `fish_variables` — there is **no** `functions/` or `completions/` dir in this repo (fisher installs those into `~/.config/fish`).
- `fish_variables` is fisher-generated machine state with stale absolute paths (`/home/killrmnv/...`, old username). Don't hand-edit it; `fish_plugins` lists 2 plugins while `_fisher_plugins` there lists 10 — the file is a snapshot, not the source of truth.
- `config.fish` hardcodes machine paths: `JAVA_HOME=/usr/lib/jvm/java-27-openjdk`, `MAVEN_HOME=~/apache-maven-3.9.9-bin/...`, `CARGO_HOME`, brew at `/home/linuxbrew/.linuxbrew`. Fish prompt comes from the `pure` fisher plugin; **starship is only initialized in `Shell/bashrc`**, not in fish. The old value was `/usr/lib/jvm/java-21-openjdk-amd64` — a nonexistent Ubuntu-multiarch leftover that broke Zed's jdtls; real JDKs here are `java-21-openjdk` and `java-27-openjdk`. Note `JAVA_HOME` in `Installation/manifest/debian.conf` is a *Debian* path and is correct there — don't "fix" it.
- `alias zed='~/.local/bin/zed'` is broken (fish aliases don't expand `~`) — keep that in mind before "using" it.
- Fish files are not bash: `set -gx`, `fish_add_path`, `test`, `and`/`or`.

## Neovim (JVIM)
- Load order is explicit: `init.lua` → `require("io.github.israiloff")` → a fixed `require` list in `IDE/nvim/lua/io/github/israiloff/init.lua`. Adding a new config module means adding it there in the right position, not just dropping a file in.
- Plugin specs live in `config/plugins.lua`, consumed by `config/lazy.lua` (Lazy.nvim bootstraps itself on first launch). `mapleader = " "`, `maplocalleader = "\\"`.
- `config/copilot.lua` exists but its `require` is commented out in the init list — Copilot is intentionally disabled.
- `lazy-lock.json` is listed in `IDE/nvim/.gitignore` yet is tracked in git; keep committing it unless the user says otherwise.
- `IDE/nvim/README.md` documents keymaps/troubleshooting.

## Zed (`IDE/zed/settings.json`)
This is a **JSONC** file (comments + trailing commas) — plain `jq` and `python3 -m json.tool` both reject it. Validate with a strip-then-parse step, or just let Zed complain.
- Three *different* JDK knobs, easy to confuse:
  - `lsp.jdtls.settings.java_home` — JVM that **runs jdtls** (needs 21+). Without it the extension falls back to `$JAVA_HOME` from the environment and dies with `Failed to determine Java version: Failed to execute '$JAVA_HOME/bin/java -version'`. This exact error was caused by the stale `java-21-openjdk-amd64` path, not by a JDK version problem.
  - `lsp.jdtls.initialization_options.settings.java.home` — JDK jdtls uses to compile/analyse the project.
  - `...java.configuration.runtimes` — named JDKs for compliance (`JavaSE-21`, `JavaSE-27`); without them jdtls complains about unknown language level from `pom.xml`/`build.gradle`.
- jdtls version in use is downloaded by the extension to `~/.local/share/zed/extensions/work/java/jdtls/` (1.60/1.61/1.62 cached as of 2026-10); 1.62.0 ships JDT core 3.48, which knows Java 27. Verified working: jdtls launches and serves LSP on `/usr/lib/jvm/java-27-openjdk`.
- Java projects on this machine: `~/microservices-example-app` (Gradle, `javaVersion = 21` in `gradle/version.gradle`) and `~/SetPareser/SetParser` (Maven, source/target 26) — hence both 21 and 27 are listed in `runtimes`.
- `format.settings.url` pointed at `~/.config/jdtls/palantir_java_jdtls.xml`, a file that does not exist; the reference was commented out and the Eclipse default formatter is used. Restore palantir only after creating that directory and file.
- Zed logs live at `~/.local/share/zed/logs/Zed.log` (not `~/.local/state/zed/logs`) — grep it first when an LSP will not start.
- The repo copy `IDE/zed/settings.json` is synced from `~/.config/zed/settings.json`; the live file additionally has machine-local `fish_add_path`/alias blocks that are intentionally *not* in the repo.

## Niri (`wm/niri/`)
- `config.kdl` is the entrypoint; it `include optional=true`s four files from `dms/`: `colors.kdl`, `layout.kdl`, `alttab.kdl`, `binds.kdl`.
- **Do not hand-edit `dms/*.kdl`** — the DMS shell regenerates them (files carry `DO NOT EDIT / AUTO-GENERATED BY DMS`). Custom config belongs elsewhere, or drop the corresponding `include`.
- `dms/cursor.kdl`, `dms/outputs.kdl`, `dms/windowrules.kdl` are empty placeholders; `dms/wpblur.kdl` has content but is **not** included by `config.kdl` (it is DMS-generated wallpaper-blur config).

## Awkward scripts
- `etc/find_dirs.sh` is `find_large_dirs`: `./find_dirs.sh <size> [path] [count]`, e.g. `./find_dirs.sh 1G /var 50`. Needs `bc`; scanning `/` needs root.
- `etc/clean_up.sh` is destructive (`rm -rf /tmp/*`, `rm -rf ~/.cache/*`, journal vacuum, `apt autoremove`) and Debian-specific. Never run it unprompted.
- `Installation/wallpaper-engine/`: known memory leak on wallpaper switch; recover with `clean.sh` (drops dentry/inode caches). `README.md` has the manual build + `/usr/local/bin` copy steps.

## Misc
- Repo is a git repo on `main`, remote `git@github.com:KillRmnv/Scripts.git`. Only commit when explicitly asked.
- Working tree often carries unrelated deletions/modifications (e.g. `IDE/idea/settings.zip`, `etc/hydra`); stage only intended paths.