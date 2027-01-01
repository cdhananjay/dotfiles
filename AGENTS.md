# Agent Guide: Replicating This System

This document instructs an AI agent on how to replicate the source Arch Linux + Hyprland system from this repository onto a fresh Arch Linux installation.

## 1. Pre-flight Checks

1. Confirm the target OS is **Arch Linux** (`cat /etc/os-release`) and the current user has `sudo` privileges.
2. Inspect the target username (`$USER`) and `$HOME`. If `$HOME` is not `/home/meow`, you **must** update hardcoded paths in Step 4 before or right after deploying.

## 2. Install Packages

### Official Repositories (`pacman`)

Install the desktop, terminal, shell, audio/network/bluetooth, and font packages:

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
  vulkan-intel sddm
```

Optional system utilities enabled on the source machine:

```bash
sudo pacman -S --needed power-profiles-daemon ufw
```

### AUR Packages (`yay`)

If `yay` is not installed, build and install `yay` (or `yay-bin`) from the AUR first, then install:

```bash
yay -S --needed zen-browser-bin xdm-app-bin
```

Installed Zen Browser extensions (install manually in-browser or via Firefox Sync):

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
- YT Tweaks (import settings from `extensions/yt-tweaks.json`)

## 3. Enable System Services

Enable the core services required by SDDM and Waybar modules:

```bash
sudo systemctl enable --now NetworkManager.service bluetooth.service
sudo systemctl enable sddm.service
```

> Note: `swayosd-server`, `waybar`, `hyprpaper`, and `copyq --start-server` are autostarted by `.config/hypr/hyprland.lua` inside the Hyprland session.

Additional services/timers enabled on the source machine (enable if desired/applicable):

```bash
sudo systemctl enable --now power-profiles-daemon.service ufw.service systemd-timesyncd.service
sudo systemctl enable --now fstrim.timer
```

## 4. Adapt Machine-Specific Settings

Before or immediately after copying files into `$HOME`, check and update these machine-specific values:

1. **Hardcoded `/home/meow/` paths** (update if `$HOME` differs):
   - `.config/hypr/hyprpaper.conf` (`path`)
   - `.config/hypr/hyprlock.conf` (`path`)
   - `.local/share/applications/pacman-install.desktop` (`Exec`)
   - `.local/share/applications/yay-install.desktop` (`Exec`)
   - `.local/share/applications/package-remove.desktop` (`Exec`)
2. **Monitor configuration** in `.config/hypr/hyprland.lua`:
   - Source machine uses `eDP-1` at `1920x1080@144.00`, scale `1.25`, with `xwayland.force_zero_scaling = true`.
   - `.local/share/applications/vlc.desktop` launches VLC with `QT_QPA_PLATFORM=xcb QT_SCALE_FACTOR=1.25` so Qt 5 renders sharply under XWayland at that scale. Check `hyprctl monitors` on the target hardware and adjust both `scale` and `QT_SCALE_FACTOR` if needed.
3. **Laptop hardware identifiers** in `.config/waybar/config.jsonc`:
   - Source machine references `nvidia_wmi_ec_backlight`, `BAT1`, and `ACAD`. Check `/sys/class/backlight/` and `/sys/class/power_supply/` on the target machine and update accordingly.

## 5. Deploy User Dotfiles into `$HOME`

Copy the user configuration directories and files into `$HOME/` (do **not** copy `sddm/`, `extensions/`, `README.md`, or `AGENTS.md` into `$HOME/`):

```bash
cp -r .bashrc .config .local Pictures "$HOME/"
```

*(If using GNU Stow instead, make sure `sddm/`, `extensions/`, `README.md`, and `AGENTS.md` are ignored via `.stow-local-ignore` before running `stow -d . -t "$HOME" .`.)*

Then ensure the helper script is executable and refresh the desktop entry cache:

```bash
chmod +x "$HOME/.local/bin/pkg-fzf"
update-desktop-database "$HOME/.local/share/applications"
```

## 6. Install SDDM Theme

Install the custom Qt 6 SDDM theme and configuration system-wide:

```bash
sudo cp -r sddm/hyprlock /usr/share/sddm/themes/
sudo install -Dm644 sddm/theme.conf /etc/sddm.conf.d/theme.conf
```

## 7. Verification

Run the following checks to confirm replication succeeded:

1. Verify key binaries and Hyprland version compatibility (configs target Hyprland `0.57.2` Lua format):
   ```bash
   hyprland --version
   command -v waybar fuzzel swayosd-server grim slurp wl-copy copyq ghostty yazi dolphin vlc gsr-ui eza zoxide fzf playerctl yay zen-browser xdm-app
   ```
2. Verify `$HOME/.local/bin/pkg-fzf` is executable (`test -x "$HOME/.local/bin/pkg-fzf"`).
3. Verify no unintended `/home/meow/` paths remain if `$HOME` is different:
   ```bash
   grep -rn "/home/meow" "$HOME/.config/hypr" "$HOME/.local/share/applications"
   ```
4. Verify services are enabled:
   ```bash
   systemctl is-enabled sddm.service NetworkManager.service bluetooth.service
   ```
5. Optionally preview the SDDM theme inside a graphical session:
   ```bash
   sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hyprlock
   ```
