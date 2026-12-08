# EndeavourOS + XFCE — Desktop Recovery Guide

This guide documents the verified XFCE desktop appearance, fonts, themes, and panel layout, along with recovery procedures for a fresh installation.

> **Important:** Previous panel/GTK CSS customizations were intentionally excluded from the replication plan. Do **not** automatically restore historical CSS backups (`~/.config/gtk-3.0/gtk.css`, `~/.config/xfce4-docklike-plugin/gtk.css`, or `~/.config/xfce-theme-backup/`). Get the base XFCE desktop and themes working cleanly first.

---

## 1. Base XFCE Packages

```bash
sudo pacman -Syu
sudo pacman -S xfce4 xfce4-goodies xfce4-whiskermenu-plugin xfce4-docklike-plugin
```

---

## 2. Verified Active Appearance & Fonts

Verified on **December 8, 2026** via `xfconf-query`:

| Setting | `xfconf` Channel / Property | Verified Value |
|---|---|---|
| GTK Theme | `xsettings` `/Net/ThemeName` | `Flat-Remix-GTK-Grey-Darkest-Solid` |
| Icon Theme | `xsettings` `/Net/IconThemeName` | `We10X-black-dark` |
| Cursor Theme | `xsettings` `/Gtk/CursorThemeName` | `Win10OS-cursors` |
| XFWM4 Theme | `xfwm4` `/general/theme` | `Windows-10-Dark` |
| Interface Font | `xsettings` `/Gtk/FontName` | `Noto Sans 10` |
| Monospace Font | `xsettings` `/Gtk/MonospaceFontName` | `NotoSansM Nerd Font Mono 10` |
| Window Title Font | `xfwm4` `/general/title_font` | `Noto Sans Semi-Bold 11` |
| Sound Theme | `xsettings` `/Net/SoundThemeName` | `ocean` |

---

## 3. Installing Themes, Icons, Cursors, and Fonts

### 3.1 GTK Theme (`Flat-Remix-GTK-Grey-Darkest-Solid`)

Supplied by the `flat-remix-gtk` package (verified `20240730-1`):

```bash
sudo pacman -S flat-remix-gtk
```

Activate in **XFCE Settings → Appearance → Style**.

### 3.2 Icon Theme (`We10X-black-dark`)

- **Preserved in repository:** [assets/themes/We10X-black-icon-theme.tar.gz](../assets/themes/We10X-black-icon-theme.tar.gz) (12 MB, GPLv3, upstream `yeyushengfan258/We10X-icon-theme`).
- **Important:** `We10X-black-dark` uses relative symlinks (`animations`, `emotes`, `preferences`) pointing to `../We10X-black/`, so both `We10X-black` and `We10X-black-dark` are included in the archive and must be extracted together:

  ```bash
  mkdir -p ~/.local/share/icons
  tar -xzf assets/themes/We10X-black-icon-theme.tar.gz -C ~/.local/share/icons/
  ```

- Activate in **XFCE Settings → Appearance → Icons**.

### 3.3 Cursor Theme (`Win10OS-cursors`)

- **Preserved in repository:** [assets/themes/Win10OS-cursors.tar.gz](../assets/themes/Win10OS-cursors.tar.gz) (330 KB).
- Extract to `~/.icons/` (or `~/.local/share/icons/`):

  ```bash
  mkdir -p ~/.icons
  tar -xzf assets/themes/Win10OS-cursors.tar.gz -C ~/.icons/
  ```

- Activate in **XFCE Settings → Mouse and Touchpad → Theme**.

### 3.4 Window Manager Theme (`Windows-10-Dark`)

- **Preserved in repository:** [assets/themes/Windows-10-Dark.tar.gz](../assets/themes/Windows-10-Dark.tar.gz) (982 KB, GPLv3, upstream `B00merang-Project/Windows-10-Dark`, `.git` excluded).
- Extract to `~/.themes/`:

  ```bash
  mkdir -p ~/.themes
  tar -xzf assets/themes/Windows-10-Dark.tar.gz -C ~/.themes/
  ```

- Activate in **XFCE Settings → Window Manager → Style**.

### 3.5 Fonts

- Install `noto-fonts`, `ttf-noto-nerd` (or the `NotoSansM` Nerd Font), and any additional fonts from your external `fonts.zip` archive (stored outside Git in `~/Documentos/fonts.zip` due to GitHub's 100 MB limit) into `~/.local/share/fonts/` followed by `fc-cache -fv`.
- Select the verified fonts in **XFCE Settings → Appearance → Fonts** and **Window Manager → Style**.

---

## 4. Portable XFCE & Thunar Configuration Backup

Portable XFCE and Thunar configuration files are preserved under [config/xfce4/](../config/xfce4/) and [config/Thunar/](../config/Thunar/):

- **Included:** `xfce4-panel.xml`, `panel/docklike-4.rc`, `xfwm4.xml`, `xsettings.xml`, `xfce4-desktop.xml`, `xfce4-keyboard-shortcuts.xml`, `keyboards.xml`, `xfce4-terminal.xml`, `xfce4-session.xml`, `xfce4-notifyd.xml`, `xfce4-mime-settings.xml`, `thunar.xml`, `ristretto.xml`, `helpers.rc`, and `Thunar/{uca.xml,accels.scm}`.
- **Excluded intentionally:** `displays.xml` (monitor/EDID hardware-specific), `desktop/icons.screen0.yaml` (screen-resolution specific), and old custom panel CSS (`gtk-3.0/gtk.css`, `xfce4-docklike-plugin/gtk.css`).
- **Referenced images ([assets/images/](../assets/images/)):** `xfce4-desktop.xml` and `xfce4-panel.xml` reference `2434338.jpg`, `2434347.jpg`, and `start_menu.svg` under `/home/gabrielcalheiros/Imagens/`.

To restore portable XFCE/Thunar configs, images, and archived themes cleanly for **any** username (test first with `--dry-run`), use [scripts/restore_xfce.sh](../scripts/restore_xfce.sh):

```bash
./scripts/restore_xfce.sh --dry-run
./scripts/restore_xfce.sh
```

The script copies `config/xfce4/` and `config/Thunar/`, copies `assets/images/*` to `$HOME/Imagens/`, rewrites `/home/gabrielcalheiros/Imagens/` to `$HOME/Imagens/` in the copied `xfce4-desktop.xml` and `xfce4-panel.xml`, and extracts the three archives from `assets/themes/`. If running inside an active XFCE session, reload the panel with `xfce4-panel -r`.

Inspect or reload the panel with:

```bash
xfconf-query -c xfce4-panel -lv
xfce4-panel -r
```

---

## 5. Historical CSS Reference (Excluded from Automatic Restore)

Earlier customization experiments used `~/.config/gtk-3.0/gtk.css` and `~/.config/xfce4-docklike-plugin/gtk.css` with the dark palette below:

| Role | Hex |
|---|---|
| Panel | `#111214` |
| Menu | `#17181B` |
| Main surface | `#1B1C1F` |
| Secondary surface | `#24262A` |
| Hover | `#303238` |
| Border | `#383A40` |

Do not apply custom CSS until the base XFCE session, themes, and panel are confirmed stable. Note that `#whiskermenu-window` transparency overrides did not work reliably with this GTK theme.
