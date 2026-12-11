#!/data/data/com.termux/files/usr/bin/bash
# Winlux 2: kurulum ve guncelleme (tekrar calistirilabilir)
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

pkg install -y proot-distro
proot-distro login ubuntu -- true 2>/dev/null || proot-distro install ubuntu

read -rp "Kullanici adi [user1]: " KUL
KUL="${KUL:-user1}"

proot-distro login ubuntu -- bash -s "$KUL" < "$DIR/windows-tema.sh"

if ! proot-distro login ubuntu --user "$KUL" -- test -f "/home/$KUL/.vncpass"; then
  echo "VNC sifresi belirle (6-8 karakter):"
  proot-distro login ubuntu --user "$KUL" -- vncpasswd "/home/$KUL/.vncpass"
fi

cat > "$PREFIX/bin/vds" <<RUN
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
echo "Winlux acik: AVNC > 127.0.0.1:5901  (kapatmak: Ctrl+C)"
proot-distro login ubuntu --user $KUL -- bash -c '
export LANG=tr_TR.UTF-8 MOZ_FAKE_NO_SANDBOX=1
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
Xtigervnc :1 -geometry \${COZUNURLUK:-1280x720} -localhost=1 -SecurityTypes VncAuth -PasswordFile /home/$KUL/.vncpass >/tmp/vnc.log 2>&1 &
X=\$!
sleep 3
DISPLAY=:1 dbus-launch --exit-with-session startxfce4 >/tmp/xfce.log 2>&1
kill \$X
'
termux-wake-unlock
RUN
chmod +x "$PREFIX/bin/vds"
echo "Hazir. Baslatmak icin: vds"
