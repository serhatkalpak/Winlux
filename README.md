# Termux VDS (Windows görünümlü Ubuntu + RDP + ngrok)

`install.sh` ve `windows-tema.sh` aynı klasörde olmalı.

## Gerekenler
- F-Droid veya GitHub sürümü Termux
- Yaklaşık 4 GB boş alan
- ngrok hesabı (TCP tüneli için kart doğrulaması ister)

## Kurulum
    pkg install -y git
    git clone https://github.com/KULLANICI/REPO
    cd REPO
    bash install.sh

## Başlatma
    vds

Ekrandaki `tcp://X.tcp.ngrok.io:12345` adresinde `tcp://` sonrasını
Android'deki RDP uygulamasına (Windows App) yazın.

## Notlar
- Authtoken ve şifreyi repoya koymayın.
- Adres her başlatmada değişebilir.
- Android'de Termux için pil kısıtlamasını kapatın.
