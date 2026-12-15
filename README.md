# Personal Computer Replication Repository (EndeavourOS + XFCE)

> **Note:** Despite the historical repository name (`KDE_Desktop_Configuration`), the active desktop environment is **EndeavourOS with XFCE**.

This repository is the source of truth for reproducing my personal computer on a fresh **EndeavourOS** installation—covering system and kernel configuration, NVIDIA drivers, XFCE desktop recovery, themes, fonts, packages, personal utilities (`~/.local/bin/`), and troubleshooting notes.

---

## Repository Structure

| Directory | Purpose |
|---|---|
| [`docs/`](docs/) | Consolidated, verified replication, XFCE recovery, script, and troubleshooting guides |
| [`config/`](config/) | Portable XFCE & Thunar configs (`config/xfce4/`, `config/Thunar/`), user dotfiles (`shell`, `git`, `VSCodium`, `btop`), and reference system configs (`config/system/`) |
| [`packages/`](packages/) | Automated installer ([`desktop_setup.sh`](packages/desktop_setup.sh)), game list ([`games.txt`](packages/games.txt)), and live package manifests (`packages/manifests/`) |
| [`scripts/`](scripts/) | Personal utilities for `~/.local/bin/` ([`scripts/bin/`](scripts/bin/)), cleanup/launchers, and sanitized work templates ([`scripts/work-templates/`](scripts/work-templates/)) |
| [`assets/`](assets/) | Bundled archives: [`icons.zip`](assets/icons.zip), [`assets/themes/`](assets/themes/) (`We10X-black-dark`, `Win10OS-cursors`, `Windows-10-Dark`), [`assets/images/`](assets/images/), and [`o95.wav`](assets/o95.wav) |
| [`notes/`](notes/) | Standalone guides and checklists (UMU/Proton gaming, Android apps, self-hosted server ideas) |

---

## Target Environment

### Verified Current State (December 8, 2026)

- **OS:** EndeavourOS (Arch Linux `x86_64`, rolling release)
- **Hardware:** PCWARE `IPMH110G`, Intel Core i5-7400 (AVX2, no AVX-512), NVIDIA GeForce GTX 1050 Ti (`GP107`)
- **Kernels:** `linux` (`7.3.7.arch1-1`) + `linux-lts` (`6.18.67-1`, currently running) with matching `-headers`
- **Graphics:** `nvidia-535xx-dkms` (`535.309.01-1`) + `nouveau` blacklisted (`/etc/modprobe.d/blacklist-nouveau.conf`)
- **OpenEXR:** `openexr 3.5.5-1` installed without `IgnorePkg` (historical `3.5.2-1` hold is no longer active)
- **Desktop:** XFCE `4.20.2` / XFWM4 `4.20.0` (X11, SDDM)
  - **GTK Theme:** `Flat-Remix-GTK-Grey-Darkest-Solid` (`flat-remix-gtk`)
  - **Icon Theme:** `We10X-black-dark`
  - **Cursor Theme:** `Win10OS-cursors`
  - **Window Manager Theme:** `Windows-10-Dark`
  - **Fonts:** `Noto Sans 10` (interface), `NotoSansM Nerd Font Mono 10` (monospace), `Noto Sans Semi-Bold 11` (window titles)

### Historical / Unverified Notes

- **GRUB LTS Default:** The replication goal is to boot `linux-lts` by default via a nested `GRUB_DEFAULT='SUBMENU_ID>LINUX_LTS_ENTRY_ID'` entry. Currently `/etc/default/grub` has `GRUB_DEFAULT='0'`.
- **Custom Panel CSS:** Historical GTK/Docklike CSS customizations are **intentionally excluded** from automatic restoration.

---

## How to Replicate on a New Machine

Follow this 12-step order to avoid driver, kernel, or theming conflicts (operations requiring `sudo` are marked):

1. **Hardware Inspection:** Check CPU (AVX-512 support), GPU model, and monitors (`inxi -Fxxx`).
2. **EndeavourOS Installation:** Install EndeavourOS (XFCE). If `sudo` fails on a fresh install, verify `systemd-homed` ([Troubleshooting](docs/troubleshooting.md)).
3. **Kernel Installation (`sudo`):** Install `linux`, `linux-headers`, `linux-lts`, `linux-lts-headers` ([System Replication Guide](docs/system-replication.md#2-kernel-configuration-regular--lts)).
4. **GRUB Configuration (`sudo`):** Set `GRUB_DEFAULT='SUBMENU_ID>LINUX_LTS_ENTRY_ID'` in `/etc/default/grub` and run `sudo grub-mkconfig -o /boot/grub/grub.cfg` (see `config/system/grub.reference`).
5. **NVIDIA / GPU Driver Installation (`sudo`, hardware-dependent):** For GTX 1050 Ti / Pascal, install `dkms` + `nvidia-535xx-dkms` stack and run [`scripts/apply_system_configs.sh`](scripts/apply_system_configs.sh) (`--apply` for Nouveau blacklist); see [System Replication Guide](docs/system-replication.md#31-install-driver-packages-gpu-agnostic-branching) for Turing+ (`nvidia-open-dkms`) or AMD/Intel GPUs.
6. **Automated Bootstrap (`packages`, `XFCE`, `dotfiles`, `~/.local/bin`):** Run [`scripts/bootstrap.sh`](scripts/bootstrap.sh) (`--dry-run` first, e.g. `./scripts/bootstrap.sh --tier core`) or run the individual steps below:
   - Packages (`yay`): [`packages/desktop_setup.sh`](packages/desktop_setup.sh) (`--category` / `--all` / `--list-categories`).
   - XFCE & Themes: [`scripts/restore_xfce.sh`](scripts/restore_xfce.sh) (`--monitor eDP-1` if on a laptop), then install `flat-remix-gtk`.
   - Dotfiles & Utilities: `config/{shell,git,VSCodium,btop}` and `scripts/bin/*` → `~/.local/bin/`.
8. **Font Restoration:** Install `noto-fonts` / `ttf-noto-nerd` and (optionally) extract extra fonts from your external `fonts.zip` archive (stored outside Git in `~/Documentos/fonts.zip`) into `~/.local/share/fonts/` followed by `fc-cache -fv`.
9. **Personal Utility Installation:** Copy [`scripts/bin/`](scripts/bin/) to `~/.local/bin/` and ensure `~/.local/bin` is on `$PATH` ([Scripts & Utilities](docs/scripts-and-utilities.md)).
10. **Application Setup:** Configure VSCodium extensions (handled by `desktop_setup.sh` when `codium` is installed) and any optional apps from `packages/manifests/`.
11. **Repository Integrity Check:** Run [`scripts/validate_repo.sh`](scripts/validate_repo.sh) to verify scripts, XML/JSON, archives, and docs.
12. **Final Verification:** Complete the checklist in [System Replication Guide](docs/system-replication.md#6-verification-checklist) (manual verification on target hardware).

---

## Documentation Index

- [System Replication Guide](docs/system-replication.md) — Hardware, kernels, GRUB, NVIDIA 535xx DKMS, OpenEXR status, packages
- [XFCE Desktop Recovery Guide](docs/xfce-recovery.md) — Themes, icons, cursors, fonts, panel layout, CSS exclusion policy
- [Scripts & Personal Utilities](docs/scripts-and-utilities.md) — Catalog of `~/.local/bin/` utilities, dependencies, and work templates
- [Troubleshooting & Known Issues](docs/troubleshooting.md) — OpenEXR `SIGILL`, `systemd-homed`, DKMS, GRUB
- [Git Multi-Repository Workflow](docs/git-multi-repository-workflow.md) — Syncing `~/Documentos/` via `00_GESTAO_PROJETOS/scripts/` (pull/push, PAT `.env`, logs, systemd user setup)
- **Notes:** [Installing Games with UMU + Proton](notes/Install_Games_With_Hydra.md) | [Android App Checklist](notes/android.md) | [Self-Hosted Server Notes](notes/server.md)

---

## Maintenance

When changing system configuration on the active machine:

1. Verify live XFCE settings with `xfconf-query -c xsettings -lv` and `xfconf-query -c xfwm4 -lv`, and package versions with `pacman -Q`.
2. Sync any new or updated personal scripts between `~/.local/bin/` and [`scripts/bin/`](scripts/bin/).
3. Keep secrets, credentials, internal IPs, and generated `*.log` files out of Git (see [`.gitignore`](.gitignore)).
4. Update the relevant guide in [`docs/`](docs/) rather than creating duplicate markdown files in the root.
