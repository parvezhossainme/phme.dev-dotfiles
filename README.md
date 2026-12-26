# PHME Dotfiles

Personal Arch Linux + Hyprland desktop configuration, kept as a reproducible backup of my live setup.

Built on the ML4W dotfiles base (2.9.9.5 stable layout), customized for this machine.

## Repository

- GitHub: https://github.com/parvezhossainme/phme.dev-dotfiles
- Branch: `main`
- Clone target: `~/.mydotfiles/phme.dev-dotfiles`

The live configuration is symlinked from this repo: `~/.config/*` entries, `~/wallpapers`, and the home dotfiles (`.bashrc`, `.zshrc`, `.gtkrc-2.0`, `.Xresources`) point into `dotfiles/`.

## Repository Layout

- `dotfiles/` — home config tree installed into `$HOME`
  - `.config/hypr` — Hyprland keybindings, workspaces, monitors, gaps, decorations, rules, scripts
  - `.config/waybar` — Waybar config, modules and themes
  - `.config/quickshell` — Sidebar, Calendar, Power, Dock, Statusbar, Wallpaper, Welcome, Overview widgets
  - `.config/rofi`, `.config/swaync`, `.config/wlogout`, `.config/walker` — launcher, notifications, logout and app selection
  - `.config/kitty`, `.config/btop`, `.config/fastfetch`, `.config/ohmyposh` — terminal and CLI tools
  - `.config/gtk-3.0`, `.config/gtk-4.0`, `.config/matugen`, `.config/qt6ct`, `.config/xsettingsd` — GTK/Qt theming
  - `.config/waypaper`, `.config/vim` — wallpaper and editor config
  - `.config/bashrc`, `.config/zshrc`, `.config/fish` — shell configuration
- `phme.dev/phme-apps` — CLI that installs and auto-updates PDFcraft and Wordcraft AppImages
- `phme.dev/phme-docker` — CLI to manually turn Docker on/off (kept off by default)
- `phme.dev/phme-gpu` — live GPU / hybrid-graphics dashboard and per-app NVIDIA launcher
- `phme.dev/kasumi-greeter/` — backup copies of the kasumi login-screen config files (greeter settings, monitor/keyboard config, greetd config)

## Screenshots

### Waybar

![Waybar desktop](docs/screenshots/waybar.jpg)

### Quickshell / Kasumi statusbar

![Quickshell Kasumi statusbar desktop](docs/screenshots/quickshell-statusbar.jpg)

## Personal Changes

### Workspaces and monitors

Workspace rules live in `.config/hypr/workspaces.lua` (loaded by `hyprland.lua`) and `.config/hypr/hyprland-gui.lua` (HyprMod settings):

| Workspace | Monitor | Rule |
| --- | --- | --- |
| 1 | `HDMI-A-1` | default workspace on external display |
| 2 | `eDP-1` | default workspace on laptop display |
| 3 | `eDP-1` | pinned to laptop display |
| 4 | `HDMI-A-1` | pinned to external display |

Monitors (`.config/hypr/monitors.lua` + `.config/hypr/hyprland-gui.lua`): laptop `eDP-1` (2560x1600@165Hz, scale 1.67) and external `HDMI-A-1` (1920x1080@100Hz, scale 1.0).

### Window gaps and decorations

Defined in `.config/hypr/conf/windows/default.lua` and `.config/hypr/conf/decorations/default.lua`:

- `gaps_in = 3`, `gaps_out = 4`, `border_size = 2`
- Layout: `dwindle`
- Rounding `10`, inactive opacity `0.9`, blur and shadows enabled
- Alternative styles in `.config/hypr/conf/windows/` (border variants, glass, transparent, no-border, no-border-more-gaps, gamemode with `gaps_in/out = 0`)

### Applications and desktop fixes

- **Screenshot editor**: `swappy -f` in the `screenshot-editor` setting, used by the **Edit** action in the screenshot menu.
- **Emoji picker**: `rofi -modi emoji -show emoji` in `emojipicker.sh`, which requires the `rofi-emoji` package (not installed by default). The `SUPER + CTRL + E` binding is commented out in `.config/hypr/conf/keybindings/default.lua`; install the package and uncomment it to enable.
- **No Flatpak dependency**: Flatpak is removed. Waybar launchers use the local settings app and Quickshell IPC (`qs ipc call sidebar/welcome/calendar/power toggle`); update scripts only run `flatpak update` if `flatpak` exists.
- **Icons**: Rofi and xsettingsd are pinned to the `kora` icon theme; `gdk-pixbuf2` (official, with glycin SVG support) is required so SVG app icons render.

### Login screen (kasumi on greetd)

The login manager is the Quickshell greeter from [Sam1624/kasumi](https://github.com/Sam1624/kasumi) run by `greetd` on tty1. It replaces only the login screen — the desktop UI and keybindings are unchanged.

Backed-up config files in `phme.dev/kasumi-greeter/`:

| Repo file | Live path | Purpose |
| --- | --- | --- |
| `config.json` | `/var/lib/kasumi-greeter/config.json` | Theme `kasumi`, user `parvezdev`, session `hyprland` |
| `local.lua` | `/etc/kasumi-greeter/local.lua` | Login-screen keyboard layout and monitor setup |
| `greetd-config.toml` | `/etc/greetd/config.toml` | greetd runs `/usr/share/kasumi-greeter/greeter/launch.sh` as `greeter` |

Restore a config file, for example:

```bash
sudo install -Dm644 phme.dev/kasumi-greeter/greetd-config.toml /etc/greetd/config.toml
sudo install -Dm644 phme.dev/kasumi-greeter/local.lua /etc/kasumi-greeter/local.lua
install -Dm644 phme.dev/kasumi-greeter/config.json /var/lib/kasumi-greeter/config.json
```

Rollback to a TUI login manager (`ly` was removed; reinstall it first) and check logs:

```bash
~/.mydotfiles/kasumi/scripts/greeter.sh disable
sudo pacman -S ly
sudo systemctl enable ly@tty2.service
sudo reboot

~/.mydotfiles/kasumi/scripts/greeter.sh status
journalctl -b -t kasumi-greeter
journalctl -b -u greetd
```

Note: kasumi logs a Quickshell warning when `quickshell` was built against a different Qt minor version than the installed one; rebuild `quickshell` if the greeter crashes on boot (greetd auto-restarts it, and falls back to `agreety` after two failures).

## `phme.dev/phme-apps`

Auto-updatable AppImage manager for PDFcraft and Wordcraft, linked as `~/.local/bin/phme-apps`.

```bash
phme-apps install [pdfcraft|wordcraft|all]   # install latest release
phme-apps update  [pdfcraft|wordcraft|all]   # update only when a newer release exists
phme-apps check   [pdfcraft|wordcraft|all]   # compare installed vs latest (no changes)
phme-apps status  [pdfcraft|wordcraft|all]   # show local install details
phme-apps uninstall <pdfcraft|wordcraft|all> # remove app, icon and desktop entry
phme-apps help
```

What it does:

- Queries the latest GitHub release of `storytold/pdfcraft` or `storytold/wordcraft`
- Downloads `{app}-{version}-linux-{arch}.AppImage` and verifies it against the release's `SHA256SUMS.txt`
- Stores versioned files in `~/Applications/`, keeps a stable `~/Applications/<app>.AppImage` symlink, removes older versions
- Extracts the app icon to `~/Applications/<app>.png` and writes `~/.local/share/applications/<app>.desktop`

## `phme.dev/phme-docker`

Manual Docker on/off helper, linked as `~/.local/bin/phme-docker`. Docker is
kept **off by default** (stopped + disabled); nothing starts at boot until you
turn it on.

```bash
phme-docker on      # enable + start Docker (starts now and on boot)
phme-docker off     # stop + disable Docker
phme-docker status  # show service/socket state, dockerd PID and socket file
phme-docker help
```

Uses `sudo` in a terminal; when run without a terminal, it falls back to
`pkexec` (polkit password dialog).

## `phme.dev/phme-gpu`

Live GPU / hybrid-graphics dashboard for kitty, linked as `~/.local/bin/phme-gpu`.
Shows the graphics mode, both GPUs, processes with GPU device nodes open, and
which GPU Chrome's GPU process is using.

```bash
phme-gpu                 # live dashboard (refresh every 2s)
phme-gpu --once          # print one report and exit
phme-gpu --interval 5    # change refresh interval
phme-gpu run <command>   # launch an app on the NVIDIA dGPU (e.g. phme-gpu run chrome)
phme-gpu help
```

## Quick Start / Restore

```bash
git clone https://github.com/parvezhossainme/phme.dev-dotfiles.git ~/.mydotfiles/phme.dev-dotfiles
REPO="$HOME/.mydotfiles/phme.dev-dotfiles"

mkdir -p ~/.local/bin ~/.config
ln -sfn "$REPO/phme.dev/phme-apps"   ~/.local/bin/phme-apps
ln -sfn "$REPO/phme.dev/phme-docker" ~/.local/bin/phme-docker
ln -sfn "$REPO/phme.dev/phme-gpu"    ~/.local/bin/phme-gpu
ln -sfn "$REPO/dotfiles/wallpapers"  "$HOME/wallpapers"

for f in .bashrc .zshrc .gtkrc-2.0 .Xresources; do
    ln -sfn "$REPO/dotfiles/$f" "$HOME/$f"
done

for d in "$REPO/dotfiles/.config"/*; do
    ln -sfn "$d" "$HOME/.config/$(basename "$d")"
done
```

Then install the managed apps and make sure Docker starts off:

```bash
phme-apps install all
phme-docker off
```

## Update Workflow

When you change configs:

```bash
cd ~/.mydotfiles/phme.dev-dotfiles
git add -A
git commit -m "Update dotfiles"
git push origin main
```

## Notes

- `.gitignore` excludes temp/backup files (`*.bak`, `*.old`, `*.tmp`, `* (copy *).*`, `fish_variables`), runtime toggle markers (`waybar-disabled`, `gamemode-enabled`, `hide-fastfetch`, `wallpaper_cache`) and local agent config (`.claude/`).
- Waybar first-click fix: `.config/ml4w/bin/lspci` caches the static `lspci -vnn` output in `$XDG_RUNTIME_DIR` so Hyprland's `systeminfo` (which Waybar 0.16 calls synchronously on the first workspace click after start, to detect the Lua dispatch protocol) answers in ~40 ms instead of waking/scanning with `lspci` (up to ~2.3 s when cold). `hypr/conf/ml4w.lua` puts `~/.config/ml4w/bin` first on Hyprland's `PATH`; `hypr/conf/autostart.lua` fills the cache at login. Other `lspci` calls pass through to `/usr/bin/lspci`.
- Always review before committing:

```bash
git status
git diff --staged
```

## Keybindings

Source: `dotfiles/.config/hypr/conf/keybindings/default.lua` (`mainMod = SUPER`). Commented-out binds are not listed.

### Applications and tools

| Shortcut | Action |
| --- | --- |
| `SUPER + Enter` | Open terminal |
| `SUPER + B` | Open browser |
| `SUPER + E` | Open file manager |
| `SUPER + A` | Open application launcher (Rofi) |
| `SUPER + V` | Open clipboard manager (cliphist) |
| `SUPER + CTRL + C` | Open Calendar widget (Quickshell) |
| `SUPER + CTRL + K` | Show keybindings |
| `SUPER + CTRL + S` | Toggle sidebar widget (Quickshell) |
| `SUPER + Tab` | Open Select Window overview |
| `SUPER + CTRL + T` | Open Waybar theme switcher |
| `CTRL + ALT + T` | Open Select Theme window menu |

### Workspaces

| Shortcut | Action |
| --- | --- |
| `SUPER + 1..0` | Focus workspace 1..10 |
| `SUPER + SHIFT + 1..0` | Move active window to workspace 1..10 |
| `SUPER + mouse scroll down` | Switch to next workspace |
| `SUPER + mouse scroll up` | Switch to previous workspace |
| `SUPER + ALT + F` | Toggle special workspace `magic` |
| `SUPER + ALT + S` | Toggle window in/out of special workspace `magic` |

### Window management

| Shortcut | Action |
| --- | --- |
| `SUPER + Q` | Kill active window |
| `SUPER + SHIFT + Q` | Quit active window and all open instances |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + M` | Toggle maximize window |
| `SUPER + T` | Toggle floating |
| `SUPER + SHIFT + T` | Toggle floating for all windows on workspace |
| `SUPER + ALT + T` | Toggle floating + pinned |
| `SUPER + G` | Toggle window group |
| `SUPER + J` | Toggle split |
| `SUPER + K` | Swap split |
| `SUPER + Arrow Keys` | Move focus (left/right/up/down) |
| `SUPER + SHIFT + Arrow Keys` | Resize active window (keyboard, 100px steps) |
| `SUPER + ALT + Arrow Keys` | Swap tiled window in direction |
| `SUPER + mouse drag` | Move window |
| `SUPER + mouse right-drag` | Resize window |

### Screenshots and OCR

| Shortcut | Action |
| --- | --- |
| `SUPER + PRINT` | Screenshot menu (Copy / Save / Copy+Save / Edit with `swappy`) |
| `SUPER + S` | Instant full-screen screenshot |
| `SUPER + SHIFT + S` | Instant area screenshot + copy |
| `SUPER + ALT + A` | Extract text from area (OCR via `tesseract`) |

### System, theme, and wallpaper

| Shortcut | Action |
| --- | --- |
| `SUPER + CTRL + P` | Open power menu (Quickshell) |
| `SUPER + CTRL + L` | Lock screen |
| `SUPER + CTRL + R` | Reload Hyprland configuration (`hyprctl reload`) |
| `SUPER + SHIFT + R` | Reload Hyprland config (script) |
| `SUPER + SHIFT + B` | Reload Waybar |
| `SUPER + CTRL + B` | Toggle Waybar |
| `SUPER + SHIFT + M` | Toggle light/dark theme |
| `SUPER + ALT + G` | Toggle game mode (gaps become 0) |
| `SUPER + SHIFT + H` | Toggle Hyprsunset (night light) |
| `SUPER + SHIFT + W` | Change wallpaper (random) |
| `SUPER + CTRL + W` | Open wallpaper selector |
| `SUPER + ALT + W` | Start random wallpaper automation |
| `SUPER + P` / `XF86Display` | Cycle display mode |

### Media and hardware keys

| Key | Action |
| --- | --- |
| `Volume Up / Down` | Raise / lower volume 5% (`wpctl`) |
| `Volume Mute` | Mute audio |
| `Mic Mute` | Mute microphone |
| `Brightness Up / Down` | Increase / decrease brightness 5% (`brightnessctl`) |
| `Next / Play / Pause / Prev` | Media playback control (`playerctl`) |
| `Fn + F4` | Cycle keyboard backlight (`asusctl`) |
| `Fn + F10` | Toggle touchpad |
| `Fn + F12` | Toggle airplane mode |
