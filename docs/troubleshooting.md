# Troubleshooting & Known Issues

This document collects verified fixes and lessons learned from previous EndeavourOS installations.

---

## 1. OpenEXR `SIGILL` Crash in GIMP / Konsole (Non-AVX-512 CPUs)

- **Symptom:** GIMP, Konsole, Krita, or Blender crash immediately with `SIGILL` (illegal instruction) in `libOpenEXRCore-3_5.so.34` (`vmovdqu64 %zmm0,...`).
- **Cause:** `openexr 3.5.3-2` was compiled with AVX-512 instructions, which are unsupported on Intel Core i5-7400 (Kaby Lake, max AVX2).
- **Current status:** `openexr 3.5.5-1` is currently installed without `IgnorePkg`.
- **Fallback workaround (only if `SIGILL` recurs):**
  1. Downgrade to `openexr-3.5.2-1-x86_64.pkg.tar.zst` (if cached in `/var/cache/pacman/pkg/` or Arch Linux Archive):

     ```bash
     sudo pacman -U /var/cache/pacman/pkg/openexr-3.5.2-1-x86_64.pkg.tar.zst
     ```

  2. Temporarily hold upgrades in `/etc/pacman.conf`:

     ```ini
     IgnorePkg = openexr
     ```

  3. Remove `IgnorePkg = openexr` once a fixed upstream package is confirmed working.

---

## 2. `sudo` Failing After Fresh Install (`systemd-homed`)

- **Symptom:** Recorded in the original `README.md` — on some fresh EndeavourOS installs, `sudo` failed until `systemd-homed` was enabled.
- **Check & Fix:**

  ```bash
  systemctl status systemd-homed
  sudo systemctl enable --now systemd-homed
  ```

---

## 3. NVIDIA 535xx DKMS Fails to Load on LTS Kernel

- **Checks:**

  ```bash
  uname -r
  dkms status
  modinfo -F filename nvidia
  ```

- **Common causes:**
  - Missing `linux-lts-headers` (DKMS cannot build the module for `linux-lts` without matching headers).
  - `nouveau` not blacklisted in `/etc/modprobe.d/blacklist-nouveau.conf`.
  - Rebuild DKMS modules manually if needed: `sudo dkms autoinstall`.

---

## 4. GRUB Boots Regular Kernel Instead of LTS

- Inspect `/boot/grub/grub.cfg` with `grep -E "submenu |menuentry " /boot/grub/grub.cfg`.
- Set `GRUB_DEFAULT='SUBMENU_ID>LINUX_LTS_ENTRY_ID'` in `/etc/default/grub` and run `sudo grub-mkconfig -o /boot/grub/grub.cfg`.
