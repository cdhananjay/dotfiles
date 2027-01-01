# Dotfiles

Personal Arch Linux + Hyprland dotfiles, mirroring `$HOME` structure.

> For automated setup by an AI agent, see [AGENTS.md](AGENTS.md).

## Screenshots

![Desktop with Waybar](Pictures/1.png)

![Ghostty terminal with fastfetch](Pictures/2.png)

![Tiled workspace with Yazi, Ghostty, and editor](Pictures/3.png)

![Fuzzel application launcher](Pictures/4.png)

## Directory Structure

```text
dotfiles/
├── .bashrc
├── .config/
│   ├── copyq/themes/zinc-dark.ini
│   ├── dolphinrc
│   ├── fuzzel/fuzzel.ini
│   ├── ghostty/config.ghostty
│   ├── gtk-3.0/settings.ini
│   ├── hypr/
│   │   ├── hyprland.lua
│   │   ├── hyprlock.conf
│   │   └── hyprpaper.conf
│   ├── kdeglobals
│   ├── mimeapps.list
│   ├── swayosd/
│   │   ├── config.toml
│   │   └── style.css
│   ├── waybar/
│   │   ├── config.jsonc
│   │   └── style.css
│   └── yazi/yazi.toml
├── .local/
│   ├── bin/pkg-fzf
│   └── share/
│       ├── applications/
│       │   ├── btop.desktop
│       │   ├── nm-connection-editor.desktop
│       │   ├── package-remove.desktop
│       │   ├── pacman-install.desktop
│       │   ├── qv4l2.desktop
│       │   ├── qvidcap.desktop
│       │   ├── shutdown.desktop
│       │   ├── uuctl.desktop
│       │   ├── vlc.desktop
│       │   ├── xgps.desktop
│       │   ├── xgpsspeed.desktop
│       │   └── yay-install.desktop
│       └── icons/hicolor/scalable/apps/
│           ├── pacman-install.svg
│           ├── pkg-remove.svg
│           ├── power-shutdown.svg
│           └── yay-install.svg
├── Pictures/
│   ├── 1.png
│   ├── 2.png
│   ├── 3.png
│   ├── 4.png
│   └── Wallpapers/wallpaper.jpg
├── extensions/
│   └── yt-tweaks.json
└── sddm/
    ├── theme.conf
    └── hyprlock/
        ├── Main.qml
        ├── background.jpg
        ├── metadata.desktop
        └── theme.conf
```

## Requirements

Target system: **Arch Linux** (with Hyprland's Lua config format — currently verified on `hyprland 0.57.2`).

### Official Repository Packages (`pacman`)

| Category | Packages | Used by |
| --- | --- | --- |
| Hyprland desktop | `hyprland` `hyprlock` `hyprpaper` | Window manager, lock screen, wallpaper |
| Bar / Launcher / OSD | `waybar` `fuzzel` `swayosd` | Status bar, app launcher, volume/brightness/media OSD |
| Screenshots / Clipboard | `grim` `slurp` `wl-clipboard` `copyq` | Region/full screenshots (`Print` / `Shift+Print`), clipboard history (`Super+V`) |
| Terminal & apps | `ghostty` `yazi` `dolphin` | Terminal, TUI file manager (`Super+Shift+F`), GUI file manager |
| Media | `vlc` `vlc-plugins-all` | Media player with full codec/plugin support (H.264/FFmpeg, subtitles, etc.) |
| Screen recording | `gpu-screen-recorder-ui` | ShadowPlay-style fullscreen overlay UI for GPU Screen Recorder |
| CLI & shell tools | `eza` `zoxide` `fzf` `playerctl` | `.bashrc` aliases/`cd`, `pkg-fzf`, media keys |
| Audio / Network / Bluetooth | `pipewire` `pipewire-pulse` `wireplumber` `networkmanager` `bluez` `bluetui` `brightnessctl` | Waybar modules (`pulseaudio`, `network` via `nmtui`, `bluetooth` via `bluetui`, `backlight`) |
| Fonts & icons | `adwaita-fonts` `ttf-adwaitamono-nerd` `breeze-icons` `gnu-free-fonts` | `Adwaita Sans`, `AdwaitaMono Nerd Font (Propo)`, `FreeSans`, `breeze-dark` icons |
| Graphics (Intel iGPU) | `vulkan-intel` | Prevents GTK 4 apps (e.g. `swayosd-server`) from waking the NVIDIA dGPU on hybrid laptops |

Install command:

```bash
sudo pacman -S --needed \
  hyprland hyprlock hyprpaper \
  waybar fuzzel swayosd \
  grim slurp wl-clipboard copyq \
  ghostty yazi dolphin \
  vlc vlc-plugins-all gpu-screen-recorder-ui \
  eza zoxide fzf playerctl \
  pipewire pipewire-pulse wireplumber \
  networkmanager bluez bluetui brightnessctl \
  adwaita-fonts ttf-adwaitamono-nerd breeze-icons gnu-free-fonts \
  vulkan-intel
```

### AUR Packages

| Package | Used by |
| --- | --- |
| `yay` | `.bashrc` (`add-yay` alias) and `.local/bin/pkg-fzf` (`install-yay` mode) |
| `zen-browser-bin` | Default browser in `.config/hypr/hyprland.lua` (`Super+Shift+B`) and `.config/mimeapps.list` |
| `xdm-app-bin` | Xtreme Download Manager (paired with the XDM Browser Monitor v9+ extension) |

Install `yay` if you don't already have it, then:

```bash
yay -S --needed zen-browser-bin xdm-app-bin
```

#### Zen Browser Extensions

- Bitwarden Password Manager
- Block Site
- Bring Back Leetcode Dislikes
- ClearURLs
- Dark Reader
- Neetly
- Time Tracker - Web Habit Builder, Website Blocker & Focus Timer
- uBlock Origin
- Unhook - Remove YouTube Recommended & Shorts
- XDM Browser Monitor v9+
- YT Tweaks ([extensions/yt-tweaks.json](extensions/yt-tweaks.json))

### System Services

Enable the services referenced by the Waybar modules:

```bash
sudo systemctl enable --now NetworkManager.service bluetooth.service
```

> `swayosd-server`, `waybar`, and `hyprpaper` are autostarted by `.config/hypr/hyprland.lua`.

## Setup

### Option 1: Copy directly into `$HOME`

```bash
cp -r .bashrc .config .local Pictures "$HOME/"
```

### Option 2: Symlink with GNU Stow

```bash
sudo pacman -S --needed stow
stow -d /path/to/dotfiles -t "$HOME" .
```

After installing the desktop entries, refresh the menu cache if needed:

```bash
update-desktop-database "$HOME/.local/share/applications"
```

### Option 3: SDDM Login Screen (matches `hyprlock.conf`)

Install the custom Qt 6 SDDM theme and enable it system-wide:

```bash
sudo cp -r sddm/hyprlock /usr/share/sddm/themes/
sudo install -Dm644 sddm/theme.conf /etc/sddm.conf.d/theme.conf
```

You can preview it without logging out via:

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hyprlock
```

## Notes for Other Machines

These files contain machine-specific paths and hardware identifiers you may want to update:

- **Hardcoded `/home/meow/` paths**:
  - `.config/hypr/hyprpaper.conf` (`path`)
  - `.config/hypr/hyprlock.conf` (`path`)
  - `.local/share/applications/{pacman-install,yay-install,package-remove}.desktop` (`Exec`)
- **Monitor**: `.config/hypr/hyprland.lua` configures `eDP-1` at `1920x1080@144.00`, scale `1.25`, with `xwayland.force_zero_scaling = true`. `.local/share/applications/vlc.desktop` sets `QT_QPA_PLATFORM=xcb QT_SCALE_FACTOR=1.25` to match that scale so VLC renders sharply; update `QT_SCALE_FACTOR` if you use a different monitor scale.
- **Laptop devices**: `.config/waybar/config.jsonc` references `nvidia_wmi_ec_backlight`, `BAT1`, and `ACAD`.

## Excluded Files

For privacy and portability, secrets, browser profiles, caches, histories, and app state are intentionally excluded (e.g., `~/.config/gh/`, `~/.config/zen/`, `~/.config/antigravity/`, `~/.config/pulse/`, `~/.config/dconf/`, `~/.config/go/`, `~/.config/session/`, `~/.bash_history`, `~/.viminfo`, `~/.cache/`, `~/.gemini/`).
