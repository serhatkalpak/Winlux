#!/data/data/com.termux/files/usr/bin/bash
# Termux: Ubuntu + XFCE (Windows gorunumu) + xrdp + ngrok
set -e

pkg update -y && pkg install -y proot-distro
proot-distro login ubuntu -- true 2>/dev/null || proot-distro install ubuntu

proot-distro login ubuntu -- bash -c '
set -e
export DEBIAN_FRONTEND=noninteractive
apt update
apt install -y xfce4 xfce4-terminal xrdp tigervnc-standalone-server dbus-x11 curl gnupg
sed -i "s/^port=3389/port=3390/; s/^autorun=.*/autorun=Xvnc/" /etc/xrdp/xrdp.ini
curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc > /etc/apt/trusted.gpg.d/ngrok.asc
echo "deb https://ngrok-agent.s3.amazonaws.com bookworm main" > /etc/apt/sources.list.d/ngrok.list
apt update && apt install -y ngrok
'

read -rp "Kullanici adi (kucuk harf): " KUL
proot-distro login ubuntu -- bash -c "id $KUL >/dev/null 2>&1 || useradd -m -s /bin/bash $KUL; echo 'dbus-launch --exit-with-session startxfce4' > /home/$KUL/.xsession; chown $KUL: /home/$KUL/.xsession"
proot-distro login ubuntu -- bash -s "$KUL" < "$(dirname "$0")/windows-tema.sh"
echo "Guclu bir sifre belirle (en az 12 karakter):"
proot-distro login ubuntu -- passwd "$KUL"

read -rp "ngrok authtoken: " TOKEN
proot-distro login ubuntu -- ngrok config add-authtoken "$TOKEN"

cat > "$PREFIX/bin/vds" <<'RUN'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
proot-distro login ubuntu -- bash -c '
rm -f /var/run/xrdp/*.pid
xrdp-sesman
xrdp
ngrok tcp 3390
'
termux-wake-unlock
RUN
chmod +x "$PREFIX/bin/vds"
echo "Kurulum bitti. Baslatmak icin: vds"
