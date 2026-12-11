#!/bin/bash
# Ubuntu icinde calisir (install.sh cagirir)
set -e
export DEBIAN_FRONTEND=noninteractive
KUL="$1"
H=/home/$KUL
id "$KUL" >/dev/null 2>&1 || useradd -m -s /bin/bash "$KUL"

apt update
apt install -y yad plank arc-theme papirus-icon-theme librsvg2-common xrdp vlc evince xfce4 xfce4-terminal xfce4-whiskermenu-plugin xfce4-taskmanager \
  xfce4-screenshooter mousepad ristretto galculator xarchiver thunar-archive-plugin \
  tigervnc-standalone-server tigervnc-tools dbus-x11 git curl ca-certificates \
  gtk2-engines-murrine locales language-pack-tr
locale-gen tr_TR.UTF-8
[ "$2" = "e" ] && apt install -y libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-l10n-tr libreoffice-gtk3

sed -i '/^\[Winlux\]/,$d' /etc/xrdp/xrdp.ini
sed -i 's/^port=3389/port=3390/; s/^autorun=.*/autorun=Winlux/' /etc/xrdp/xrdp.ini
printf '[Winlux]\nname=Winlux\nlib=libvnc.so\nip=127.0.0.1\nport=5901\nusername=na\npassword=ask\n' >> /etc/xrdp/xrdp.ini

# Internet: Mozilla'nin kendi deposundan Firefox (snap proot'ta calismaz)
mkdir -p /etc/apt/keyrings
curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg > /etc/apt/keyrings/mozilla.asc
echo "deb [signed-by=/etc/apt/keyrings/mozilla.asc] https://packages.mozilla.org/apt mozilla main" > /etc/apt/sources.list.d/mozilla.list
printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' > /etc/apt/preferences.d/mozilla
apt update && apt install -y --allow-downgrades firefox

[ -d /usr/share/themes/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Project/Windows-10 /usr/share/themes/Windows-10
[ -d /usr/share/icons/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Artwork/Windows-10 /usr/share/icons/Windows-10

mkdir -p /usr/share/backgrounds/winlux
duvar() {
cat > /usr/share/backgrounds/winlux/$1.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720">
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="$2"/><stop offset="1" stop-color="$3"/></linearGradient></defs>
<rect width="1280" height="720" fill="url(#g)"/>
<path d="M0 520 C320 380 640 660 1280 400 V720 H0Z" fill="$4" opacity=".35"/>
<path d="M0 620 C400 500 800 740 1280 560 V720 H0Z" fill="$4" opacity=".45"/>
</svg>
SVG
}
duvar gece "#081a42" "#1769c2" "#52c1ff"
duvar gunbatimi "#2b1055" "#ff7e5f" "#feb47b"
duvar orman "#0b2e26" "#2f8f6b" "#a8e6a1"
duvar aurora "#050b1f" "#14425c" "#7dffcb"

# macOS tarzi tema ve ikonlar (kurulamazsa Arc/Papirus kullanilir)
apt install -y sassc libglib2.0-dev-bin libxml2-utils
mac_kur() {
  [ -d "/opt/$1" ] || git clone --depth 1 "https://github.com/vinceliuice/$1" "/opt/$1"
  (cd "/opt/$1" && ./install.sh -d "$2")
}
mac_kur WhiteSur-gtk-theme /usr/share/themes || echo "UYARI: WhiteSur tema kurulamadi"
mac_kur WhiteSur-icon-theme /usr/share/icons || echo "UYARI: WhiteSur ikonlar kurulamadi"

D=$H/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p "$D" "$H/Desktop" "$H/.config/autostart"

cat > "$D/xsettings.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Windows-10"/>
    <property name="IconThemeName" type="string" value="Windows-10"/>
  </property>
</channel>
XML

cat > "$D/xfwm4.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Windows-10"/>
    <property name="button_layout" type="string" value="|HMC"/>
    <property name="title_alignment" type="string" value="left"/>
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
XML

cat > "$D/xfce4-desktop.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty"><property name="screen0" type="empty">
    <property name="monitorVNC-0" type="empty"><property name="workspace0" type="empty">
      <property name="last-image" type="string" value="/usr/share/backgrounds/winlux/gece.svg"/>
      <property name="image-style" type="int" value="5"/>
    </property></property>
  </property></property>
</channel>
XML

cat > "$D/xfce4-panel.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=8;x=0;y=0"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="length" type="uint" value="100"/>
      <property name="size" type="uint" value="40"/>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/><value type="int" value="7"/><value type="int" value="8"/><value type="int" value="2"/><value type="int" value="3"/>
        <value type="int" value="4"/><value type="int" value="5"/><value type="int" value="6"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="whiskermenu">
      <property name="button-title" type="string" value="Başlat"/>
      <property name="show-button-title" type="bool" value="true"/>
    </property>
    <property name="plugin-2" type="string" value="tasklist"/>
    <property name="plugin-7" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
    <property name="plugin-8" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
    <property name="plugin-3" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-4" type="string" value="systray"/>
    <property name="plugin-5" type="string" value="clock"/>
    <property name="plugin-6" type="string" value="showdesktop"/>
  </property>
</channel>
XML

sabitle() {
  mkdir -p "$H/.config/xfce4/panel/launcher-$1"
  printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\nIcon=%s\n' "$2" "$3" "$4" > "$H/.config/xfce4/panel/launcher-$1/a.desktop"
}
sabitle 7 "Dosya Gezgini" thunar system-file-manager
sabitle 8 "İnternet" firefox firefox

kisayol() {
  printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\nIcon=%s\n' "$2" "$3" "$4" > "$H/Desktop/$1.desktop"
  chmod +x "$H/Desktop/$1.desktop"
}
kisayol bilgisayar "Bu Bilgisayar" "thunar /" computer
kisayol ayarlar "Winlux Ayarlar" /usr/local/bin/winlux-ayar preferences-system
kisayol internet "İnternet" firefox firefox
kisayol notlar "Not Defteri" mousepad accessories-text-editor
kisayol terminal "Terminal" xfce4-terminal utilities-terminal
kisayol gorev "Görev Yöneticisi" xfce4-taskmanager utilities-system-monitor

rm -f "$H/.config/winlux/mod"
chown -R "$KUL:" "$H/.config" "$H/Desktop"
