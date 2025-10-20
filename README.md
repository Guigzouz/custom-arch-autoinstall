# Arch Auto Installer with Hyprland + Caelestia Shell

This repository provides a **fully automated Arch Linux installation** script with a **modern desktop setup**, including:

- **UEFI boot**
- **Hyprland** (Wayland compositor)
- **Caelestia Shell + Quickshell**
- Essential GUI tools, system utilities, and fonts

The installation is completely non-interactive — from booting the USB to a finished system, **no manual commands are required**.

---

## Repository Structure

```
arch-auto-install/
├── README.md                # This file
├── setup.sh                 # Fully automated installation script
├── packages.txt             # List of official Arch packages to install
├── aur-packages.txt         # List of AUR packages to install via yay
├── config/                  # Config files to copy automatically
│   ├── shell.json
│   ├── hyprland/
│   │   └── hypr-user.conf
│   └── wallpapers/
└── scripts/
    └── post-chroot.sh       # Optional additional commands run inside chroot
```

**Explanation:**

- `setup.sh` → runs on the live USB, partitions, installs base system, chroots, and calls `post-chroot.sh`.
- `post-chroot.sh` → installs user, sudo, bootloader, GUI packages, Hyprland, Caelestia shell, sets up configs.
- `packages.txt` → all official Arch packages you need (Hyprland, Wayland tools, QT, etc.).
- `aur-packages.txt` → all AUR packages (quickshell-git, caelestia-cli, fonts, etc.).
- `config/` → everything you want copied into the system (shell.json, wallpapers, Hyprland config, etc.)

---

## Features

- Fully unattended UEFI Arch installation
- Automatic disk partitioning and formatting
- Base system installation with sudo and networking enabled
- Automatic creation of user account with sudo privileges
- Bootloader installation with GRUB for UEFI
- Automatic installation of **Hyprland**, **Caelestia Shell**, and dependencies
- Copies pre-configured dotfiles and wallpapers
- Optional post-chroot customization via `post-chroot.sh`

---

## Requirements

- Arch Linux live USB
- Internet connection
- NVMe or SATA disk (the script defaults to `/dev/nvme0n1` — edit `setup.sh` if different)
- Optional: USB storage containing this repository (or integrated into a custom ISO)

---

## Usage

1. Boot your computer from the **Arch Linux USB**.
2. Make sure the ISO is booted in **UEFI mode**.
3. Mount or copy this repository to the live environment.
4. Open a terminal in the live environment and run:

```bash
bash /path/to/arch-auto-install/setup.sh
```

5. Sit back while the script installs Arch and sets up your desktop automatically.
6. After reboot, log in as your user — your system will already have Hyprland + Caelestia Shell installed.

---

## Configuration

- **Disk and user settings:** edit the variables at the top of `setup.sh`:

  ```bash
  DISK="/dev/nvme0n1"
  ROOT_PASS="rootpassword"
  USER="archuser"
  USER_PASS="userpassword"
  TIMEZONE="Europe/Berlin"
  LOCALE="en_US.UTF-8"
  ```

- **Pacman packages:** add/remove packages in `packages.txt`.
- **AUR packages:** add/remove in `aur-packages.txt`.
- **Dotfiles / configs:** add to `config/` — they will be copied to the user’s home directory automatically.

---

## Notes

- This installer **will overwrite the target disk**, so ensure you have backups if needed.
- For dual-boot setups, modify `setup.sh` carefully to **avoid wiping EFI partitions**.
- After installation, the system will boot directly into Arch Linux with no GRUB menu delay.
- You can customize the desktop further by editing files in `~/.config/caelestia/` and `~/.config/hyprland/`.

---

## Future Improvements

- Embed the script in a **custom Arch ISO** for truly plug-and-play installation.
- Add optional Btrfs subvolume setup for snapshots and rollback.
- Preconfigure network, Bluetooth, or other services as needed.
- Automate wallpaper and theme installation from your personal collection.
