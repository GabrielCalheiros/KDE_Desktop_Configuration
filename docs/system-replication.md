# EndeavourOS — System Replication Guide

This document is the consolidated, verified guide for replicating the EndeavourOS operating system, kernel, bootloader, graphics driver, and base package configuration on a new or freshly installed machine.

> Hardware-dependent settings (GPU driver family, GRUB menu IDs, CPU instruction-set workarounds) must be verified against the destination machine before applying them.

---

## 1. Verified Reference Hardware & OS

Inspected on **December 8, 2026** via `inxi -Fxxx`:

| Component | Verified Value | Notes |
|---|---|---|
| Distribution | EndeavourOS (Arch Linux, `x86_64`) | Rolling release |
| Desktop / WM | XFCE `4.20.2` / XFWM4 `4.20.0` (X11) | Display Manager: SDDM |
| Motherboard | PCWARE `IPMH110G` (BIOS `F20 DB`) | UEFI-Legacy |
| CPU | Intel Core i5-7400 @ 3.00 GHz (4C/4T) | Supports AVX2/FMA; **no AVX-512** |
| GPU | NVIDIA GeForce GTX 1050 Ti (`GP107`) | *Note: an older guide mistakenly listed GTX 1080 Ti* |
| Monitors | `HDMI-0` (1920×1080@60, primary right), `HDMI-1` (1024×768@60, left) | Dual-monitor X11 |

---

## 2. Kernel Configuration (Regular + LTS)

The system maintains both the regular Arch kernel (as fallback) and the LTS kernel (preferred daily kernel).

Verified installed packages (December 8, 2026):

```text
linux              7.3.7.arch1-1
linux-headers      7.3.7.arch1-1
linux-lts          6.18.67-1
linux-lts-headers  6.18.67-1
```

### 2.1 Install Both Kernels and Headers

```bash
sudo pacman -S linux linux-headers linux-lts linux-lts-headers
```

### 2.2 Configure GRUB to Boot LTS by Default

> **Current state note:** `/etc/default/grub` on the reference machine currently has `GRUB_DEFAULT='0'`, even though the running kernel is `6.18.67-1-lts`. It also includes `nvidia_drm.modeset=1` in `GRUB_CMDLINE_LINUX_DEFAULT` (see [config/system/grub.reference](../config/system/grub.reference), where the machine-specific swap UUID is redacted). To guarantee LTS boots automatically on a fresh installation where the regular kernel is entry `0` and LTS is nested under *Advanced Options*, configure the nested GRUB identifier explicitly.

1. Inspect the generated menu entry identifiers on the destination machine:

   ```bash
   grep -E "submenu |menuentry " /boot/grub/grub.cfg
   ```

2. Edit `/etc/default/grub` and set `GRUB_DEFAULT` using the submenu ID and LTS entry ID:

   ```ini
   GRUB_DEFAULT='SUBMENU_ID>LINUX_LTS_ENTRY_ID'
   ```

3. Regenerate the GRUB configuration:

   ```bash
   sudo grub-mkconfig -o /boot/grub/grub.cfg
   ```

4. Reboot and verify with `uname -r`. Keep the regular `linux` kernel installed as a fallback.

---

## 3. NVIDIA Driver Configuration (535xx DKMS)

Verified installed packages (December 8, 2026):

```text
dkms                       3.4.5-1
nvidia-535xx-dkms          535.309.01-1
nvidia-535xx-utils         535.309.01-1
lib32-nvidia-535xx-utils   535.309.01-1
linux-firmware-nvidia      20261124-1
```

### 3.1 Install Driver Packages (GPU-Agnostic Branching)

Verify the destination GPU (`lspci -k | grep -A 3 -E "VGA|3D"`) before choosing a driver branch:

- **NVIDIA Pascal / Maxwell (e.g., reference GTX 1050 Ti):**
  ```bash
  sudo pacman -S dkms nvidia-535xx-dkms nvidia-535xx-utils lib32-nvidia-535xx-utils linux-firmware-nvidia
  ```
  *(Note: `nvidia-535xx-*` packages may come from the AUR via `yay` depending on current Arch/EndeavourOS repository availability.)*
- **Newer NVIDIA (Turing / GTX 16xx / RTX 20xx+):** prefer `nvidia-open-dkms`, `nvidia-utils`, `lib32-nvidia-utils`, `linux-firmware-nvidia` instead of `535xx`.
- **AMD / Intel iGPU:** skip `nvidia-*` and Nouveau blacklisting; use `mesa`, `vulkan-radeon` (AMD) or `vulkan-intel` (Intel), and omit `nvidia_drm.modeset=1` from GRUB.

### 3.2 Blacklist Nouveau

Verified contents of `/etc/modprobe.d/blacklist-nouveau.conf`:

```ini
blacklist nouveau
options nouveau modeset=0
```

### 3.3 Verify DKMS & Driver

```bash
dkms status
modinfo -F filename nvidia
nvidia-smi
```

---

## 4. OpenEXR Compatibility Status

- **Historical incident (November 2, 2026):** `openexr 3.5.3-2` caused `SIGILL` crashes in GIMP and Konsole on the Intel i5-7400 (missing AVX-512). Downgrading to `openexr 3.5.2-1` and setting `IgnorePkg = openexr` in `/etc/pacman.conf` temporarily resolved it.
- **Verified current state (December 8, 2026):** The system is running `openexr 3.5.5-1` and `IgnorePkg` is no longer set in `/etc/pacman.conf`. Cached packages (`3.5.2-1` through `3.5.5-1`) remain in `/var/cache/pacman/pkg/` on the reference machine.
- **Recommendation:** On a new installation, test GIMP/Konsole with the current repository `openexr`. Only apply the `3.5.2-1` downgrade and `IgnorePkg = openexr` workaround if `SIGILL` recurs. See [Troubleshooting](troubleshooting.md).

---

## 5. Package Manifests & Restoration Strategy

The captured manifests ([official-packages.txt](../packages/manifests/official-packages.txt) with 568 official packages and [aur-packages.txt](../packages/manifests/aur-packages.txt) with 82 AUR/foreign packages) are a **complete snapshot** of the reference machine, not a minimal install list. [desktop_setup.sh](../packages/desktop_setup.sh) contains 410 unique curated entries across 16 categories (264 in the official manifest, 30 in AUR, 116 optional/uninstalled).

Do **not** blindly install all 650 snapshot packages on another machine. Follow this 5-tier strategy:

1. **Essential System & Desktop (`sudo pacman`):** EndeavourOS base, `linux`, `linux-headers`, `linux-lts`, `linux-lts-headers`, `xfce4`, `xfce4-goodies`.
2. **Graphics & Hardware-Specific (`sudo pacman` / `yay`):** `dkms`, `nvidia-535xx-dkms`, `nvidia-535xx-utils`, `lib32-nvidia-535xx-utils`, `linux-firmware-nvidia` — **hardware-dependent** (verified for GTX 1050 Ti; check destination GPU before installing).
3. **XFCE & Appearance Dependencies (`yay`):** `xfce4-whiskermenu-plugin`, `xfce4-docklike-plugin`, `flat-remix-gtk`, `noto-fonts`, `ttf-noto-nerd` (available via the `xfce_and_replication` category in [desktop_setup.sh](../packages/desktop_setup.sh)).
4. **Applications & Personal Utility Dependencies (`yay`):** `eza`, `jq`, `boxes`, `umu-launcher`, `cifs-utils`, `ntfs-3g`, `vscodium-bin`, plus chosen categories in [desktop_setup.sh](../packages/desktop_setup.sh).
5. **Optional / Reference Snapshot:** Use [official-packages.txt](../packages/manifests/official-packages.txt), [aur-packages.txt](../packages/manifests/aur-packages.txt), and [games.txt](../packages/games.txt) to selectively pick additional apps.

**Captured system reference files ([config/system/](../config/system/)):**
- `blacklist-nouveau.conf`, `pacman.conf`, `dracut-eos-defaults.conf`, `grub.reference` (swap UUID redacted; includes `nvidia_drm.modeset=1`)
- Enabled services: `enabled-system-services.txt` and `enabled-user-services.txt`

---

## 6. Verification Checklist

- [ ] Both `linux` and `linux-lts` (plus `-headers`) are installed.
- [ ] `uname -r` confirms the LTS kernel is booted by default.
- [ ] `/etc/modprobe.d/blacklist-nouveau.conf` is in place.
- [ ] `dkms status` and `nvidia-smi` show the NVIDIA module loaded for the LTS kernel.
- [ ] `openexr` works without `SIGILL` in GIMP/Konsole.
- [ ] Required packages from `packages/desktop_setup.sh` are installed.
- [ ] Proceed to [XFCE Desktop Recovery](xfce-recovery.md).
