#!/bin/bash
# Ubuntu icinde calisir: bash windows-tema.sh KULLANICI
set -e
export DEBIAN_FRONTEND=noninteractive
KUL="$1"
apt install -y git xfce4-whiskermenu-plugin gtk2-engines-murrine

[ -d /usr/share/themes/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Project/Windows-10 /usr/share/themes/Windows-10
[ -d /usr/share/icons/Windows-10 ] || git clone --depth 1 https://github.com/B00merang-Artwork/Windows-10 /usr/share/icons/Windows-10

D=/home/$KUL/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p "$D"

cat > "$D/xsettings.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Windows-10"/>
    <property name="IconThemeName" type="string" value="Windows-10"/>
  </property>
</channel>
XML

# Altta tek gorev cubugu: Baslat, pencereler, tepsi, saat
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
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="5"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="whiskermenu"/>
    <property name="plugin-2" type="string" value="tasklist"/>
    <property name="plugin-3" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-4" type="string" value="systray"/>
    <property name="plugin-5" type="string" value="clock"/>
  </property>
</channel>
XML
chown -R "$KUL:" "/home/$KUL/.config"
