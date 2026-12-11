#!/bin/bash
export DISPLAY=:1 LANG=tr_TR.UTF-8 MOZ_FAKE_NO_SANDBOX=1
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
Xtigervnc :1 -geometry 1280x720 -localhost=1 -SecurityTypes VncAuth -PasswordFile "$HOME/.vncpass" >/tmp/vnc.log 2>&1 &
export XPID=$!
sleep 3
dbus-run-session -- bash -c '
tut() { while kill -0 $XPID 2>/dev/null; do "$@"; sleep 3; done & }
tut xfsettingsd --no-daemon
tut xfwm4 --compositor=off
tut xfdesktop
tut xfce4-panel
tut bash -c "grep -qx mac ~/.config/winlux/mod 2>/dev/null && ! pgrep -x plank >/dev/null && exec plank"
sleep 5
k() { xfconf-query -c xfce4-keyboard-shortcuts -p "$1" -n -t string -s "$2"; }
k "/commands/custom/<Super>e" thunar
k "/commands/custom/<Primary><Shift>Escape" xfce4-taskmanager
k "/xfwm4/custom/<Super>d" show_desktop_key
for f in "$HOME"/Desktop/*.desktop; do
  gio set "$f" metadata::xfce-exe-checksum "$(sha256sum "$f" | cut -d" " -f1)"
done
[ -f ~/.config/winlux/mod ] || winlux-ayar &
wait
' >/tmp/xfce.log 2>&1 &
D=$!
wait $XPID
kill $D 2>/dev/null
