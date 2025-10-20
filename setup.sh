#!/bin/bash
set -e

# ==== CONFIG SECTION ====
DISK="/dev/nvme0n1"
ROOT_PASS="rootpassword"
USER="archuser"
USER_PASS="userpassword"
TIMEZONE="Europe/Berlin"
LOCALE="en_US.UTF-8"
EFI_SIZE="512MiB"

# ==== 0. NETWORK SETUP ====
echo "Checking for wired connection..."
ETH_IF=$(ip link | grep -E "enp|eth" | awk -F: '{print $2}' | tr -d ' ' | head -n1)

if [ -n "$ETH_IF" ]; then
    echo "Wired interface $ETH_IF found. Starting DHCP..."
    dhcpcd $ETH_IF
else
    echo "No wired interface detected. Scanning for Wi-Fi networks..."
    WIFI_IF=$(ip link | grep -E "wl" | awk -F: '{print $2}' | tr -d ' ' | head -n1)
    if [ -z "$WIFI_IF" ]; then
        echo "No Wi-Fi interface found. Cannot continue."
        exit 1
    fi

    # Start iwd
    systemctl start iwd

    # List available networks
    echo "Available Wi-Fi networks:"
    iwctl station $WIFI_IF scan
    sleep 2
    iwctl station $WIFI_IF get-networks

    # Prompt user
    read -p "Enter SSID to connect: " WIFI_SSID
    read -s -p "Enter Wi-Fi password: " WIFI_PASS
    echo ""
    iwctl station $WIFI_IF connect "$WIFI_SSID"
    echo "Waiting for connection..."
    sleep 5
fi

# ==== 1. PARTITIONING ====
echo "Partitioning $DISK..."
parted $DISK mklabel gpt
parted $DISK mkpart ESP fat32 1MiB $EFI_SIZE
parted $DISK set 1 boot on
parted $DISK mkpart primary ext4 $EFI_SIZE 100%

# ==== 2. FORMAT ====
mkfs.fat -F32 ${DISK}p1
mkfs.ext4 -F ${DISK}p2

# ==== 3. MOUNT ====
mount ${DISK}p2 /mnt
mkdir /mnt/boot
mount ${DISK}p1 /mnt/boot

# ==== 4. BASE SYSTEM INSTALL ====
pacstrap /mnt base linux linux-firmware sudo vim git networkmanager dhcpcd

# ==== 5. GENERATE FSTAB ====
genfstab -U /mnt >> /mnt/etc/fstab

# ==== 6. COPY REPO FILES ====
mkdir -p /mnt/root/arch-auto-install
cp -r . /mnt/root/arch-auto-install

# ==== 7. CHROOT CONFIGURATION ====
arch-chroot /mnt /bin/bash <<EOF
# Root password
echo "root:$ROOT_PASS" | chpasswd

# Create user
useradd -mG wheel $USER
echo "$USER:$USER_PASS" | chpasswd

# Sudoers
sed -i 's/# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

# Timezone
ln -sf /usr/share/zoneinfo/$TIMEZONE /etc/localtime
hwclock --systohc

# Locale
echo "LANG=$LOCALE" > /etc/locale.conf
sed -i "s/#$LOCALE UTF-8/$LOCALE UTF-8/" /etc/locale.gen
locale-gen

# Install bootloader
pacman -S --noconfirm grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg

# Enable network
systemctl enable NetworkManager

# Install packages
pacman -S --noconfirm $(cat /root/arch-auto-install/packages.txt)

# Install AUR helper and AUR packages
git clone https://aur.archlinux.org/yay.git /tmp/yay
cd /tmp/yay
makepkg -si --noconfirm
yay -S --noconfirm $(cat /root/arch-auto-install/aur-packages.txt)

# Copy configs
cp -r /root/arch-auto-install/config/* /home/$USER/.config/
chown -R $USER:$USER /home/$USER/.config/

EOF

# ==== 8. FINISH ====
umount -R /mnt
echo "Installation complete! Rebooting..."
reboot
