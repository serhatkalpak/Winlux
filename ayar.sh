#!/bin/bash
# Winlux Kurulum ve Ayarlar ekrani
export DISPLAY=:1
S=$(yad --form --title="Winlux Kurulum" --center --width=520 --borders=24 \
  --text="<span size='xx-large' weight='bold'>Winlux'a hoş geldin</span>\nGörünümünü seç.\n" \
  --field="Arayüz:CB" "macOS!Windows" \
  --field="Duvar kağıdı:CB" "Gece Mavisi!Gün Batımı!Orman!Aurora" \
  --field="Tema:CB" "Açık!Koyu" \
  --button="Uygula:0") || exit 0
IFS='|' read -r ARAYUZ DUVAR TEMA _ <<< "$S"

case "$DUVAR" in
  "Gün Batımı") R=gunbatimi ;; Orman) R=orman ;; Aurora) R=aurora ;; *) R=gece ;;
esac
W=/usr/share/backgrounds/winlux/$R.svg
P=$(xfconf-query -c xfce4-desktop -l | grep 'last-image$')
for p in ${P:-/backdrop/screen0/monitorVNC-0/workspace0/last-image}; do
  xfconf-query -c xfce4-desktop -p "$p" -n -t string -s "$W"
done

ayarla() { xfconf-query -c "$1" -p "$2" -n -t string -s "$3"; }
if [ "$ARAYUZ" = macOS ]; then
  GTK=Arc; IKON=Papirus; WM=Arc; DUGME="CHM|"; KONUM="p=6;x=0;y=0"; BOY=30; MOD=mac
else
  GTK=Windows-10; IKON=Windows-10; WM=Windows-10; DUGME="|HMC"; KONUM="p=8;x=0;y=0"; BOY=40; MOD=win
fi
if [ "$TEMA" = Koyu ]; then GTK=Arc-Dark; WM=Arc-Dark; IKON=Papirus-Dark; fi
if [ $MOD = mac ]; then
  V=Light; [ "$TEMA" = Koyu ] && V=Dark
  [ -d /usr/share/themes/WhiteSur-$V ] && GTK=WhiteSur-$V && WM=WhiteSur-$V
  I=WhiteSur; [ "$TEMA" = Koyu ] && I=WhiteSur-dark
  [ -d /usr/share/icons/$I ] && IKON=$I
fi
ayarla xsettings /Net/ThemeName "$GTK"
ayarla xsettings /Net/IconThemeName "$IKON"
ayarla xfwm4 /general/theme "$WM"
ayarla xfwm4 /general/button_layout "$DUGME"
ayarla xfce4-panel /panels/panel-1/position "$KONUM"
xfconf-query -c xfce4-panel -p /panels/panel-1/size -n -t uint -s $BOY

mkdir -p ~/.config/winlux; echo $MOD > ~/.config/winlux/mod
[ $MOD = win ] && pkill -x plank
xfce4-panel -r
