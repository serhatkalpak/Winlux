#!/data/data/com.termux/files/usr/bin/bash
# Winlux sunucusu: coken parcayi yeniden baslatir
termux-wake-lock
trap 'trap - INT TERM EXIT; termux-wake-unlock; kill 0' INT TERM EXIT

while true; do
  proot-distro login ubuntu --user __KUL__ -- bash /usr/local/bin/winlux-oturum
  echo "$(date +%T) masaustu kapandi, yeniden aciliyor"; sleep 5
done &

sleep 8
echo "Winlux acik: RDP 127.0.0.1:3390  (kapatmak: Ctrl+C)"
while true; do
  proot-distro login ubuntu -- bash -c 'rm -f /var/run/xrdp/*.pid; exec xrdp --nodaemon'
  echo "$(date +%T) xrdp kapandi, yeniden aciliyor"; sleep 5
done
