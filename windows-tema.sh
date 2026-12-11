#!/bin/bash
# Ubuntu icinde calisir (install.sh cagirir)
set -e
export DEBIAN_FRONTEND=noninteractive
KUL="$1"
H=/home/$KUL
id "$KUL" >/dev/null 2>&1 || useradd -m -s /bin/bash "$KUL"

apt update
apt install -y xfce4 xfce4-terminal xfce4-whiskermenu-plugin xfce4-taskmanager \
  xfce4-screenshooter mousepad ristretto galculator xarchiver thunar-archive-plugin \
  tigervnc-standalone-server tigervnc-tools dbus-x11 git curl ca-certificates \
  gtk2-engines-murrine locales language-pack-tr
locale-gen tr_TR.UTF-8

# Internet: Mozilla'nin kendi deposundan Firefox (snap proot'ta calismaz)
mkdir -p /etc/apt/keyrings
curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg > /etc/apt/keyrings/mozilla.asc
echo "deb [signed-by=/etc/apt/keyrings/mozilla.asc] https://packages.mozilla.org/apt mozilla main" > /etc/apt/sources.list.d/mozilla.list
printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' > /etc/apt/preferences.d/mozilla
apt update && apt install -y --allow-downgrades firefox

[ -d /usr/share/themes/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Project/Windows-10 /usr/share/themes/Windows-10
[ -d /usr/share/icons/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Artwork/Windows-10 /usr/share/icons/Windows-10

cat > /usr/share/backgrounds/winlux.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720">
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0b1f4d"/><stop offset="1" stop-color="#1573d1"/></linearGradient></defs>
<rect width="1280" height="720" fill="url(#g)"/>
<circle cx="980" cy="620" r="420" fill="#35a7ff" opacity=".18"/>
<circle cx="1100" cy="700" r="260" fill="#7fd0ff" opacity=".18"/>
<text x="1240" y="640" text-anchor="end" font-family="sans-serif" font-size="30" fill="#fff" opacity=".6">Winlux</text>
</svg>
SVG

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
      <property name="last-image" type="string" value="/usr/share/backgrounds/winlux.svg"/>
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
        <value type="int" value="1"/><value type="int" value="2"/><value type="int" value="3"/>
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

kisayol() {
  printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\nIcon=%s\n' "$2" "$3" "$4" > "$H/Desktop/$1.desktop"
  chmod +x "$H/Desktop/$1.desktop"
}
kisayol bilgisayar "Bu Bilgisayar" "thunar /" computer
kisayol internet "İnternet" firefox firefox
kisayol notlar "Not Defteri" mousepad accessories-text-editor
kisayol terminal "Terminal" xfce4-terminal utilities-terminal
kisayol gorev "Görev Yöneticisi" xfce4-taskmanager utilities-system-monitor

# Masaustu kisayollarini guvenilir isaretle
cat > "$H/.config/autostart/winlux.desktop" <<'A'
[Desktop Entry]
Type=Application
Name=Winlux
Exec=sh -c 'for f in "$HOME"/Desktop/*.desktop; do gio set "$f" metadata::xfce-exe-checksum "$(sha256sum "$f" | cut -d" " -f1)"; done'
A
chown -R "$KUL:" "$H/.config" "$H/Desktop"
