# noctalia-niri-umbriel

Reproducible, symlinked dotfiles for **Umbriel**, **Niri**, **Noctalia (v5 series)**, **XDG Desktop Portals (Luciole)**, **Fastfetch**, and the **on-screen keyboard (`wvkbd`) toggle widget**.

> **Compatibility Warning:** These configurations were created for the **Noctalia v5 series** (`v5.8.0`, Umbriel `1.1.0`, Niri `26.04`) and may **not** be compatible with Noctalia **v6** or later breaking releases.

## What's Included

| Path | Symlinked To | Purpose |
| --- | --- | --- |
| `umbriel/config.toml` | `~/.config/umbriel/config.toml` | Umbriel config (`Super+Y` 3-mode toggle, `Ctrl+H/J/K/L`, Noctalia `Alt+Tab`/`Super+Tab` window switcher, blur, reversed 4-finger gestures, `xwayland = false`, `xdg-desktop-portal-gtk` float rule) |
| `niri/` | `~/.config/niri/{config.kdl,noctalia.kdl,cfg}` | Full Niri configuration |
| `noctalia/config.toml` | `~/.config/noctalia/config.toml` | Hand-written Noctalia config (`polkit_agent`, `widget.osk`, idle suspend) |
| `noctalia/settings.toml` | `~/.local/state/noctalia/settings.toml` | Noctalia GUI state (Noctalia writes through symlinks without breaking them) |
| `xdg-desktop-portal/` | `~/.config/xdg-desktop-portal/{umbriel,niri}-portals.conf` | Luciole `FileChooser` + `gnome-keyring` `Secret` portal |
| `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` | Fastfetch config (`logo.type = "kitty"` for resized PNG rendering) |
| `local-bin/wvkbd-toggle` | `~/.local/bin/wvkbd-toggle` | Toggle script for the Noctalia OSK custom widget |

## Usage

```bash
git clone <your-repo-url> ~/Work/noctalia-niri-umbriel
cd ~/Work/noctalia-niri-umbriel

# Interactive (asks niri | umbriel | both)
./install.sh

# Or pass the target directly
./install.sh umbriel
./install.sh niri
./install.sh both
```

### What `install.sh` Does
1. Asks you to confirm Noctalia **v5** compatibility.
2. Detects which compositors (`niri`, `umbriel`) are already installed and leaves uninstalled ones **disabled** until you install them explicitly.
3. Creates timestamped `.bak.*` backups before replacing any existing non-symlink files.
4. Symlinks all matching configs so edits on either side update immediately.
5. Applies global Flatpak overrides:
   ```bash
   flatpak override --user --env=GTK_USE_PORTAL=1
   flatpak override --user --env=QT_QPA_PLATFORMTHEME=xdgdesktopportal
   ```
6. Runs `umbriel config validate` (when Umbriel is installed and selected).
7. Checks for missing dependencies.

## Dependencies

- **Compositor(s):** `umbriel` and/or `niri`
- **Shell & Portals:** `noctalia` (**v5 series**), `luciole`, `xdg-desktop-portal-gtk`
- **Apps & Tools:** `kitty`, `fastfetch`, `imagemagick` (`magick`), `wvkbd` (`wvkbd-mobintl` for the OSK widget), `flatpak`
- **Optional:** `helium-browser`, `nautilus`, `WhiteSur-cursors`
