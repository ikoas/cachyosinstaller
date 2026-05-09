#!/bin/bash

# CACHYOS CALAMARES USER STEPS
#
# ?. Welcome (welcome_online)
# 1. Set locale (locale)
# 2. Set keyboard (keyboard)
# 3. Choose bootloader (packagechooser_bootloader)
# 4. Set partitions (partition)
# 5. Choose desktop (packagechooser_desktop)
# 6. netinstall
# 7. Set users (users)
# ?. summary
# 8. execute

# ?. Welcome (welcome_online)
# ?.1. Requirements
#
# Required Storage: 8 GiB
# Required Availabe RAM: 2.5 GiB
# Check Internet Connection (Check for HTTP code 200 as response): https://wiki.cachyos.org/
# Check Power
# Check Root Priviledges
# Check Screen?

# TODO Check Power
# TODO Check Root Privileges
# TODO Check Screen?
function check_requirements {
  local -i exit_status=0

  # Check available storage
  local storage_required="8GiB"
  local storage_result=$(lsblk -Q "SIZE>=$storage_required" -o NAME)

  # Check amount of physical RAM
  # Bytes can only be integers
  local ram_required="2.5GiB"
  
  local ram_result_unit
  case "${ram_required##*[0-9]}" in
    B  | K* | kB  ) ram_result_unit="b" ;;
         Mi | MiB ) ram_result_unit="k" ;;
         M  | MB  ) ram_result_unit="-kilo" ;;
         Gi | GiB ) ram_result_unit="m" ;;
         G  | GB  ) ram_result_unit="-mega" ;;
         Ti | TiB ) ram_result_unit="g" ;;
         T  | TB  ) ram_result_unit="-giga" ;;
         Pi | PiB ) ram_result_unit="-tebi" ;;
         P  | PB  ) ram_result_unit="-tera" ;;
  esac

  local ram_required_amount=0
  case "${ram_required##*[0-9]}" in
    B   ) ram_required_amount=${ram_required%%[A-z]*} ;;
    *iB ) ram_required_amount=$(awk "BEGIN {print ${ram_required%%[A-z]*} * 1024}") ;;
    *   ) ram_required_amount=$(awk "BEGIN {print ${ram_required%%[A-z]*} * 1000}") ;;
  esac
  ram_required_amount=${ram_required_amount%%.*}

  local ram_result=$(free -$ram_result_unit | grep -i Mem | cut -w -f 2)

  # Check connection to CachyOS Wiki
  local cachyos_address="https://wiki.cachyos.org/"
  local -i network_result=$(curl -sLI -w "%{http_code}\n" -o /dev/null $cachyos_address)

  # Set return flags in exit status.
  # 001 Storage flag
  # 010 RAM flag
  # 100 Connection flag
  [[ -z "$storage_result" ]]                 && exit_status+=1
  [[ $ram_result -lt $ram_required_amount ]] && exit_status+=2
  [[ $network_result != 200 ]]               && exit_status+=4

  # Print out errors
  if [[ $1 == "-v" ]]; then
    (($exit_status & 1)) && echo "NOT ENOUGH STORAGE. Could not find a storage device bigger than $storage_required."
    (($exit_status & 2)) && echo "NOT ENOUGH RAM. RAM is smaller than $ram_required."
    (($exit_status & 4)) && echo "CONNECTION TO $cachyos_address FAILED."
  fi

  return $exit_status
}

# 1. Set locale (locale)
#
# Set Region
# Set Zone
# Set locale.gen file
#
# Check for /etc/locale.gen and uncomment selected locale
# OR
# Check the following (In this order), for locales and create /etc/locale.gen
# with the wanted locales:
#   - /usr/share/i18n/SUPPORTED
#   - $localeGenPath
#   - locale -a
# 
# Run command locale-gen
# Create /etc/locale.conf :
#     LANG=[Here goes the selected locale]
#
# Check Timezones in /usr/share/zoneinfo
#   - There are directories inside for Areas and inside those are timezone
#     files for specific locations
# OR
# Check Timezone using GeoIP with the command:
#     curl https://geoip.kde.org/v1/calamares
# 
# Set Timezone by creating a symlink using the command:
#     ln -sf /usr/share/zoneinfo/[Area]/[Location] /etc/localtime
# Generate /etc/adjtime using the command (This assumes the hardware clock is
# set to UTC):
#     hwclock --systohc
# Set a NTP service to prevent clock drift

declare -a locales
for (( i=1; i<=$(wc -l /usr/share/i18n/SUPPORTED | cut -w -f 1); i++ )); do
  locales+=("$(sed -n "${i}p" /usr/share/i18n/SUPPORTED)")
done
readonly locales

declare -a selected_locales

# TODO Edit selected locales
# TODO Choose locales
# TODO Select multiple locales using ranges(-) and commas(,)
function choose_locales {
  
}

for i in "${locales[@]}"; do
  echo "$i"
done


# 2. Set keyboard (keyboard)
#
# File to write X11 keyboard settings: /etc/X11/xorg.conf.d/00-keyboard.conf
# Path to search for kbd keymaps: /lib/kbd/keymaps/xkb
#
# List keymaps with command localectl list-keymaps --no-pager
# Set temp keymap with command loadkeys [Here goes the name of the keymap]
# Set keymap by creating /etc/vconsole.conf:
#     KEYMAP=[Here goes the name of the keymap]

# 3. Choose bootloader (packagechooser_bootloader)
#
# Default bootloader: limine
# Availible bootloaders:
#   - grub (GRUB)
#   - refind (rEFInd); EFI ONLY
#   - refind-ai (rEFInd + AI SDK); EFI ONLY
#   - systemd-boot; EFI ONLY
#   - limine (Limine)

# 4. Set partitions (partition)
#
# EFI partition path: /boot; /boot/efi (if bootlader is grub)
# EFI partition size: 2048M; 4192M (if bootloader is limine); 512M (if bootlader is grub)
# Swap options:
#   - none (no swap); ONLY OPTION AVAILIBLE BY DEFAULT
#   - small (Up to 4GB)
#   - suspend (At least same size as RAM; Main memory)
#   - reuse (Re use existing swap partition or file); DO NOT USE. UNSUPPORTED.
#   - file (swapfile)
# LUKS Generation used: luks2
# Allow ZFS Encryption: YES (if bootloader is limine); NO (if bootlader is grub)
# Default File System: btrfs
# Default Partition Table Type: gpt
# Available File Systems:
#   - btrfs
#   - xfs
#   - ext4
#   - f2fs
#   - zfs
# Install Options:
#   - none; DEFAULT
#   - nochoice; SAME AS "none"
#   - alongside
#   - erase
#   - replace
#   - manual

# 5. Choose desktop (packagechooser_desktop)
#
# Default Desktop: KDE-Desktop
# Available Desktops:
#   - No Desktop
#   - KDE-Desktop (Plasma Desktop)
#   - GNOME-Desktop (GNOME)
#   - Xfce4
#   - bspwm
#   - Budgie-Desktop (Budgie)
#   - Cinnamon
#   - Cosmic
#   - i3-Window-Manager
#   - Hyprland
#   - Niri
#   - LXDE-Desktop
#   - LXQT-Desktop
#   - MATE-Desktop
#   - Openbox
#   - Qtile
#   - Sway
#   - UKUI
#   - Wayfire

# 6. netinstall
#
# Package Groups: tps://raw.githubusercontent.com/CachyOS/cachyos-calamares/cachyos-dev/src/modules/netinstall/netinstall.yaml
#
# CachyOS Required; CRITICAL:
packages_cachyos_required=(
  cachyos-hooks
  cachyos-keyring
  cachyos-mirrorlist
  cachyos-v3-mirrorlist
  cachyos-v4-mirrorlist
  cachyos-rate-mirrors
  linux-cachyos
  linux-cachyos-headers
  linux-cachyos-lts
  linux-cachyos-lts-headers
  chwd
)
# CachyOS Packages; CRITICAL:
packages_cachyos=(
  cachyos-hello
  cachyos-kernel-manager
  cachyos-packageinstaller
  cachyos-settings
  cachyos-micro-settings
  cachyos-wallpapers
)
# CachyOS Shell Configuration; SELECTED:
packages_cachyos_shell_config=(
  cachyos-fish-config
  cachyos-zsh-config
)
# Base-devel + Common Packages; CRITICAL:
packages_common=(
  packages_common_network[@]
  packages_common_firewall[@]
  packages_common_bluetooth[@]
  packages_common_package_management[@]
  packages_common_desktop_integration[@]
  packages_common_filesystem[@]
  packages_common_fonts[@]
  packages_common_audio[@]
  packages_common_hardware[@]
  packages_common_power[@]
  packages_common_misc[@]
)
packages_common_network=(
  dnsmasq
  dnsutils
  ethtool
  iwd
  modemmanager
  networkmanager
  networkmanager-openvpn
  nss-mdns
  usb_modeswitch
  wpa_supplicant
  wireless-regdb
  xl2tpd
)
packages_common_firewall=(
  ufw
)
packages_common_bluetooth=(
  bluez
  bluez-hid2hci
  bluez-libs
  bluez-utils
  bluez-obex
)
packages_common_package_management=(
  pacman-contrib
  pkgfile
  rebuild-detector
  reflector
  paru
  octopi
)
packages_common_desktop_integration=(
  accountsservice
  bash-completion
  ffmpegthumbnailer
  gst-libav
  gst-plugin-pipewire
  gst-plugins-bad
  gst-plugins-ugly
  libdvdcss
  libgsf
  libopenraw
  plocate
  poppler-glib
  vlc-plugins-all
  xdg-user-dirs
  xdg-utils
)
packages_common_filesystem=(
  efitools
  nfs-utils
  nilfs-utils
  smartmontools
  unrar
  unzip
)
packages_common_fonts=(
  awesome-terminal-fonts
  noto-fonts-emoji
  cantarell-fonts
  noto-fonts
  ttf-bitstream-vera
  ttf-dejavu
  ttf-liberation
  ttf-opensans
  ttf-meslo-nerd
  noto-fonts-cjk
)
packages_common_audio=(
  alsa-firmware
  alsa-plugins
  alsa-utils
  pavucontrol
  pipewire-pulse
  wireplumber
  pipewire-alsa
)
packages_common_hardware=(
  dmidecode
  dmraid
  hdparm
  hwdetect
  linux-firmware
  lsscsi
  mesa-utils
  mtools
  sg3_utils
  sof-firmware
)
packages_common_power=(
  cpupower
  power-profiles-daemon
  upower
)
packages_common_misc=(
  alacritty
  btop
  duf
  fsarchiver
  git
  glances
  hwinfo
  meld
  nano-syntax-highlighting
  fastfetch
  pv
  python-defusedxml
  python-packaging
  rsync
  wget
  ripgrep
  micro
  nano
  vim
  openssh
)

packages_desktops=(
  packages_desktop_kde
  packages_desktop_gnome
  packages_desktop_gnome_optional_apps
  packages_desktop_xfce4
  packages_desktop_bspwm
  packages_desktop_budgie
  packages_desktop_cinnamon
  packages_desktop_cosmic
  packages_desktop_i3wm
  packages_desktop_hyprland
  packages_desktop_niri
  packages_desktop_lxde
  packages_desktop_lxqt
  packages_desktop_mate
  packages_desktop_openbox
  packages_desktop_qtile
  packages_desktop_sway
  packages_desktop_ukui
  packages_desktop_wayfire
)

# KDE-Desktop; OPTIONAL; DESKTOP:
packages_desktop_kde=(
  ark
  bluedevil
  breeze-gtk
  cachyos-emerald-kde-theme-git
  cachyos-iridescent-kde
  cachyos-kde-settings
  cachyos-nord-kde-theme-git
  cachyos-themes-sddm
  char-white
  dolphin
  ffmpegthumbs
  filelight
  fwupd
  gwenview
  haruna
  kate
  kcalc
  kde-gtk-config
  kdeconnect
  kdegraphics-thumbnailers
  kdeplasma-addons
  kdialog
  kinfocenter
  kio-admin
  konsole
  kscreen
  kwallet-pam
  kwalletmanager
  partitionmanager
  phonon-qt6-vlc
  plasma-browser-integration
  plasma-desktop
  plasma-firewall
  plasma-nm
  plasma-pa
  plasma-systemmonitor
  plasma-thunderbolt
  plymouth-kcm
  powerdevil
  plasma-login-manager
  spectacle
  xsettingsd
)
# GNOME-Desktop; OPTIONAL; DESKTOP:
packages_desktop_gnome=(
  fwupd
  gdm
  gedit
  gnome-backgrounds
  gnome-console
  gnome-control-center
  gnome-keyring
  gnome-shell
  gnome-tweaks
  libnma
  sushi
)
#   - GNOME-APPS; OPTIONAL:
packages_desktop_gnome_optional_apps=(
  papers
  loupe
  file-roller
  simple-scan
  gnome-disk-utility
  gnome-power-manager
  gnome-calculator
  gnome-nettool
  gnome-usage
  malcontent
  showtime
  gvfs-afc
  gvfs-nfs
  gvfs-smb
  gvfs-gphoto2
  gvfs-mtp
)
# Xfce4; OPTIONAL; DESKTOP:
packages_desktop_xfce4=(
  blueman
  file-roller
  galculator
  gvfs
  gvfs-afc
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  lightdm
  lightdm-gtk-greeter
  lightdm-gtk-greeter-settings
  network-manager-applet
  parole
  ristretto
  thunar-archive-plugin
  thunar-media-tags-plugin
  xdg-user-dirs-gtk
  xed
  xfce4
  xfce4-battery-plugin
  xfce4-datetime-plugin
  xfce4-mount-plugin
  xfce4-netload-plugin
  xfce4-notifyd
  xfce4-pulseaudio-plugin
  xfce4-screensaver
  xfce4-screenshooter
  xfce4-taskmanager
  xfce4-wavelan-plugin
  xfce4-weather-plugin
  xfce4-whiskermenu-plugin
  xfce4-xkb-plugin
)
# bspwm; OPTIONAL; DESKTOP:
packages_desktop_bspwm=(
  cachyos-picom-config
  bspwm
  sxhkd
  polybar
  ly
  alacritty
  openssh
  xorg-server
  xorg-xinit
  xorg-xrandr
)
# Budgie-Desktop; OPTIONAL; DESKTOP:
packages_desktop_budgie=(
  budgie-control-center
  budgie-desktop
  budgie-desktop-view
  budgie-extras
  eog
  evince
  file-roller
  gedit
  gnome-keyring
  gnome-screenshot
  gnome-terminal
  gvfs
  gvfs-afc
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  lightdm
  lightdm-slick-greeter
  nemo
  nemo-fileroller
  network-manager-applet
  sushi
  totem
  xdg-user-dirs-gtk
)
# Cinnamon; OPTIONAL; DESKTOP:
packages_desktop_cinnamon=(
  cinnamon
  cinnamon-translations
  system-config-printer
  gnome-keyring
  gnome-terminal
  metacity
  lightdm
  lightdm-gtk-greeter
)
# Cosmic; OPTIONAL; DESKTOP:
packages_desktop_cosmic=(
  cosmic-app-library
  cosmic-applets
  cosmic-bg
  cosmic-comp
  cosmic-files
  cosmic-greeter
  cosmic-icon-theme
  cosmic-launcher
  cosmic-notifications
  cosmic-osd
  cosmic-panel
  cosmic-player
  cosmic-randr
  cosmic-screenshot
  cosmic-session
  cosmic-settings
  cosmic-settings-daemon
  cosmic-terminal
  cosmic-text-editor
  cosmic-wallpapers
  cosmic-workspaces
  notification-daemon
  cosmic-greeter
  xdg-desktop-portal-cosmic
  xorg-xwayland
)
# i3-Window-Manager; OPTIONAL; DESKTOP:
packages_desktop_i3wm=(
  cachyos-i3wm-settings
  cachyos-picom-config
  i3-wm
  i3blocks
  i3lock-color
  i3status
  rofi
  polybar
  ly
  dunst
  xorg-server
  xorg-xinit
  xorg-xrandr
)
# Hyprland; OPTIONAL; DESKTOP:
packages_desktop_hyprland=(
  hyprland
  sddm
  xdg-desktop-portal-hyprland
  playerctl
  wofi
  dolphin
  kitty
  uwsm
  wl-clipboard
  polkit-kde-agent
  xorg-xwayland
)
# Niri; OPTIONAL; DESKTOP:
packages_desktop_niri=(
  cachyos-niri-noctalia
  sddm
)
# LXDE-Desktop; OPTIONAL; DESKTOP:
packages_desktop_lxde=(
  celluloid
  file-roller
  galculator
  gnome-screenshot
  gpicview
  gvfs
  gvfs-afc
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  lxappearance
  obconf-qt
  lxde
  lxde-icon-theme
  lxterminal
  lightdm
  lightdm-slick-greeter
  notification-daemon
  openbox
  pcmanfm
  lxmusic
  network-manager-applet
  xdg-user-dirs-gtk
  xed
)
# LXQT-Desktop; OPTIONAL; DESKTOP:
packages_desktop_lxqt=(
  audiocd-kio
  baka-mplayer
  breeze
  breeze-gtk
  featherpad
  gvfs
  gvfs-mtp
  kio-fuse
  libstatgrab
  libsysstat
  lm_sensors
  lxqt
  lxqt-archiver
  network-manager-applet
  oxygen-icons
  pavucontrol-qt
  print-manager
  qt5-translations
  sddm
  xdg-utils
  xscreensaver
  xsettingsd
)
# MATE-Desktop; OPTIONAL; DESKTOP:
packages_desktop_mate=(
  celluloid
  gvfs
  gvfs-afc
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  lightdm
  lightdm-slick-greeter
  mate
  mate-extra
  network-manager-applet
  xdg-user-dirs-gtk
)
# Openbox; OPTIONAL; DESKTOP:
packages_desktop_openbox=(
  obconf-qt
  libwnck3
  acpi
  arandr
  archlinux-xdg-menu
  dex
  dmenu
  dunst
  feh
  gvfs
  gvfs-afc
  gvfs-gphoto2
  gvfs-mtp
  gvfs-nfs
  gvfs-smb
  jgmenu
  jq
  lightdm
  lightdm-slick-greeter
  lxappearance
  mpv
  network-manager-applet
  openbox
  pasystray
  picom
  polkit-gnome
  rofi
  scrot
  slock
  sysstat
  thunar
  thunar-archive-plugin
  thunar-media-tags-plugin
  thunar-volman
  tint2
  ttf-nerd-fonts-symbols
  tumbler
  xbindkeys
  xcursor-neutral
  xdg-user-dirs-gtk
  xed
  xfce4-terminal
)
# Qtile; OPTIONAL; DESKTOP:
packages_desktop_qtile=(
  cachyos-qtile-settings
  ttf-nerd-fonts-symbols
  qtile
  ttf-cascadia-code
  wired
  rofi
  thunar
  polkit-gnome
  qt5ct
  xorg-server
  xorg-xinit
  xorg-xrandr
  noto-fonts
  flameshot
  gnome-themes-extra
  ttf-jetbrains-mono
  ttf-font-awesome
  picom
  ly
)
# Sway; OPTIONAL; DESKTOP:
packages_desktop_sway=(
  sway
  waybar
  wl-clipboard
  egl-wayland
  wayland-protocols
  wofi
  foot
  wmenu
  ly
  xorg-xwayland
  xdg-desktop-portal
  xdg-desktop-portal-wlr
)
# UKUI; OPTIONAL; DESKTOP:
packages_desktop_ukui=(
  sddm
  thunar
  thunar-archive-plugin
  thunar-volman
  peony
  xfce4-terminal
  qt5-ukui-platformtheme
  ukui-biometric-auth
  ukui-control-center
  ukui-interface
  ukui-media
  ukui-menu
  ukui-menus
  ukui-notebook
  ukui-panel
  ukui-power-manager
  ukui-screensaver
  ukui-session-manager
  ukui-settings-daemon
  ukui-sidebar
  ukui-system-monitor
  ukui-themes
  ukui-wallpapers
  ukui-window-switch
  mate-terminal
  mate-system-monitor
  mate-control-center
  redshift
  gnome-screenshot
  accountsservice
  gvfs
  qt5-quickcontrols
)
# Wayfire; OPTIONAL; DESKTOP:
packages_desktop_wayfire=(
  cachyos-wayfire-settings
  wayfire-desktop-git
  egl-wayland
  wayland-protocols
  wofi
  ly
  xorg-xhost
  xorg-xwayland
)
# CPU Specific Microcode; SELECTED:
packages_microcode=(
  amd-ucode
  intel-ucode
)
# Firefox and Language Package; SELECTED:
packages_firefox=(
  firefox
  firefox-i18n-$LOCALE
)
# Printing Support; OPTIONAL:
packages_printing=(
  cups
  cups-filters
  cups-pdf
  foomatic-db
  foomatic-db-engine
  foomatic-db-gutenprint-ppds
  foomatic-db-nonfree
  foomatic-db-nonfree-ppds
  foomatic-db-ppds
  ghostscript
  gsfonts
  gutenprint
  splix
  system-config-printer
)
# Support for HP Printers and Scanners; OPTIONAL:
packages_printing_hp=(
  hplip
  python-pyqt5
  python-reportlab
  cups
  cups-filters
  cups-pdf
)
# Accessibility Tools; OPTIONAL:
packages_accessibitilty=(
  espeak-ng
  mousetweaks
  orca
)

# for i in "${packages_common[@]}"; do
#   echo "${!i}"
# done
 
# 7. Set users (users)
#
# Default Groups:
#   - wheel
#   - rfkill
#   - sys
#   - users
#   - lp
#   - video
#   - network
#   - storage
#   - audio
#   - nopasswdlogin
# sudoers Group: wheel
# Autologin: false
# Root Password
# Reuse Root Password: true
# Password Requirements:
#   - Must not be empty
#   - Minimum Length: 4
# Allow Weak Passwords: false
# User Shell: bash
# Forbiden names for User: root
# Permitions for User's Home: 700
# Group for User with autologin: nopasswdlogin
# Location for Hostname: File in /etc
# Template for Hostname: "cachyos-${cpu}"
# Forbiden names for hostname: localhost



# CACHYOS CALAMARES EXEC
#
# 1. Set partitions (partition)
# 2. Set ZFS (zfs)
# 3. Mount (mount)
# 4. Shell process -> Modify MK hook (shellprocess_mkdify_mk_hook)
# 5. Shell process -> Initialize pacman (shellprocess_initialize_pacman)
# 6. Shell process -> Before online (shellprocess_before_online)
# 7. pacstrap
# 8. machineid
# 9. locale
# 10. keyboard
# 11. localecfg
# 12. chwd
# 13. packages -> online (packages_online)
# 14. luksbootkeyfile
# 15. luksopenswaphookcfg
# 16. fstab
# 17. plymouthcfg
# 18. zfshostid
# 19. initcpiocfg
# 20. initcpio
# 21. users
# 22. networkcfg
# 23. displaymanager
# 24. hwclock
# 25. Shell process -> removeucode (shellprocess_removeucode)
# 26. grubcfg
# 27. bootloader
# 28. Shell process -> reset mk hook (shellprocess_reset_mk_hook)
# 29. services-systemd
# 30. shellprocess
# 31. Shell process -> enable ufw (shellprocess_enable_ufw)
# 32. umount

# 1. Set partitions (partition)
# 
