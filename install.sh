#!/data/data/com.termux/files/usr/bin/bash
# Winlux 5: kurulum ve guncelleme (tekrar calistirilabilir)
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
pkg install -y proot-distro
proot-distro login ubuntu -- true 2>/dev/null || proot-distro install ubuntu

read -rp "Kullanici adi [user1]: " KUL
KUL="${KUL:-user1}"
read -rp "Office (Word/Excel benzeri, ~600 MB) kurulsun mu? [e/H]: " OFIS

proot-distro login ubuntu -- bash -s "$KUL" "$OFIS" < "$DIR/windows-tema.sh"
proot-distro login ubuntu -- bash -c 'cat > /usr/local/bin/winlux-oturum' < "$DIR/oturum.sh"
proot-distro login ubuntu -- bash -c 'cat > /usr/local/bin/winlux-ayar' < "$DIR/ayar.sh"
proot-distro login ubuntu -- chmod 755 /usr/local/bin/winlux-ayar

if ! proot-distro login ubuntu --user "$KUL" -- test -f "/home/$KUL/.vncpass"; then
  echo "Sifre belirle (6-8 karakter, RDP girisinde sorulur):"
  proot-distro login ubuntu --user "$KUL" -- vncpasswd "/home/$KUL/.vncpass"
fi

sed "s/__KUL__/$KUL/g" "$DIR/vds.sh" > "$PREFIX/bin/vds"
chmod +x "$PREFIX/bin/vds"

# Telefon yeniden acilinca (Termux:Boot kuruluysa) otomatik baslat
mkdir -p ~/.termux/boot
printf '#!%s/bin/bash\n%s/bin/vds >> ~/winlux.log 2>&1\n' "$PREFIX" "$PREFIX" > ~/.termux/boot/winlux
chmod +x ~/.termux/boot/winlux
echo "Hazir. Baslatmak icin: vds"
