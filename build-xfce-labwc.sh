#!/bin/bash
# =====================================================================
# build-xfce-labwc.sh
# Comprehensive script to build an Arch Linux package: XFCE + Labwc (Wayland)
# Automatically creates all configuration files and the PKGBUILD
# =====================================================================

set -e

PKGDIR="xfce-labwc-session"

echo ">> Creating directory structure..."
mkdir -p "$PKGDIR/src/etc/skel/.config/labwc"
mkdir -p "$PKGDIR/src/etc/skel/.config/kanshi"
cd "$PKGDIR"

# ---------------------------------------------------------------
# 1. autostart file
# ---------------------------------------------------------------
echo ">> Creating autostart..."
cat << 'EOF' > src/etc/skel/.config/labwc/autostart
kanshi &
xfsettingsd &
/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &
xfce4-panel &
xfdesktop &
xfce4-power-manager &
/usr/lib/xfce4/notifyd/xfce4-notifyd &
pavucontrol --systray &

# Auto-lock screen on idle
swayidle -w \
    timeout 600 'swaylock -f -c 000000' \
    timeout 900 'wlopm --off \*' \
    resume 'wlopm --on \*' \
    before-sleep 'swaylock -f -c 000000' &

# Apply theme only once on first run
[ ! -f ~/.config/labwc/.theme-applied ] && ~/.config/labwc/theme-setup.sh && touch ~/.config/labwc/.theme-applied
EOF

# ---------------------------------------------------------------
# 2. environment file
# ---------------------------------------------------------------
echo ">> Creating environment..."
cat << 'EOF' > src/etc/skel/.config/labwc/environment
GDK_BACKEND=wayland,x11
QT_QPA_PLATFORM="wayland;xcb"
CLUTTER_BACKEND=wayland
SDL_VIDEODRIVER=wayland
XDG_CURRENT_DESKTOP=XFCE
XDG_MENU_PREFIX=xfce-
XCURSOR_THEME=Adwaita
XCURSOR_SIZE=24
EOF

# ---------------------------------------------------------------
# 3. kanshi file (Screen resolution and scaling)
# ---------------------------------------------------------------
echo ">> Creating kanshi config..."
cat << 'EOF' > src/etc/skel/.config/kanshi/config
profile {
    output "*" scale 1.25 position 0,0
}
EOF

# ---------------------------------------------------------------
# 4. rc.xml file (Labwc settings: keybindings and window borders)
# ---------------------------------------------------------------
echo ">> Creating rc.xml..."
cat << 'EOF' > src/etc/skel/.config/labwc/rc.xml
<?xml version="1.0"?>
<labwc_config>
  <theme>
    <name>Arc-Dark</name>
  </theme>
  <keyboard>
    <keybind key="A-Tab"><action name="NextWindow"/></keybind>
    <keybind key="W-d"><action name="ToggleDesktop"/></keybind>
    <keybind key="A-F4"><action name="Close"/></keybind>
    <keybind key="W-l"><action name="Execute" command="swaylock -f -c 000000"/></keybind>
  </keyboard>
  <windowRules>
    <windowRule identifier="*">
      <action name="Decorate" decoration="server"/>
    </windowRule>
  </windowRules>
</labwc_config>
EOF

# ---------------------------------------------------------------
# 5. theme-setup.sh (Called once from autostart)
# ---------------------------------------------------------------
echo ">> Creating theme-setup.sh..."
cat << 'EOF' > src/etc/skel/.config/labwc/theme-setup.sh
#!/bin/bash
xfconf-query -c xsettings -p /Net/ThemeName -s "Arc-Dark" 2>/dev/null
xfconf-query -c xsettings -p /Net/IconThemeName -s "Papirus-Dark" 2>/dev/null
xfconf-query -c xfwm4 -p /general/theme -s "Arc-Dark" 2>/dev/null
xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "Adwaita" 2>/dev/null
EOF
chmod +x src/etc/skel/.config/labwc/theme-setup.sh

# ---------------------------------------------------------------
# 6. PKGBUILD file (Arch packaging standards compliant)
# ---------------------------------------------------------------
echo ">> Creating PKGBUILD..."
cat << 'EOF' > PKGBUILD
pkgname=xfce-labwc-session
pkgver=1.0
pkgrel=1
pkgdesc="Custom Arch setup for XFCE running on Labwc (Wayland)"
arch=('any')
depends=('xfce4-session' 'xfce4-panel' 'xfdesktop' 'xfce4-settings' \
         'labwc' 'kanshi' 'wlr-randr' 'xorg-xwayland' \
         'qt5-wayland' 'qt6-wayland' 'pavucontrol' \
         'polkit-gnome' 'xfce4-power-manager' 'xfce4-screenshooter' \
         'swaylock' 'swayidle' 'wlopm' \
         'arc-gtk-theme' 'papirus-icon-theme' 'lxappearance')
source=("src")
sha256sums=('SKIP')

package() {
    mkdir -p "$pkgdir/etc"
    cp -r "$srcdir/src/etc/skel" "$pkgdir/etc/"
}
EOF

cd ..

echo ""
echo "=================================================="
echo " All files created successfully in: $PKGDIR"
echo "=================================================="
echo ""
echo "Next steps to install:"
echo "  cd $PKGDIR"
echo "  makepkg -si"
echo "  # To copy the configs to your current user instantly:"
echo "  cp -r src/etc/skel/.config/labwc ~/.config/"
echo "  cp -r src/etc/skel/.config/kanshi ~/.config/"
echo "  # Log out and choose 'Labwc' session from your login manager"
echo ""
