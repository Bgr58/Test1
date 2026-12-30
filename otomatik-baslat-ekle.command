#!/bin/bash
# Mac açılınca (oturum açınca) aracı arka planda otomatik başlatır (launchd).
cd "$(dirname "$0")" || exit 1
APP_DIR="$(pwd)"
source ./mac-port.sh
LABEL="com.mactahmin.server"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
NODE="$(command -v node)"

if [ -z "$NODE" ]; then echo "Node.js bulunamadı, önce kur."; read -r -p "Enter..." _; exit 1; fi
case "$APP_DIR" in
  "$HOME/Desktop"*|"$HOME/Documents"*|"$HOME/Downloads"*)
    echo "UYARI: Araç Masaüstü/Belgeler/İndirilenler içinde. macOS bu klasörlere arka plandan erişimi engelleyebilir."
    echo "Aracı ana klasörüne taşıman önerilir (ör. $HOME/mac-tahmin), sonra bu dosyayı oradan tekrar çalıştır."
    read -r -p "Yine de devam etmek için Enter, iptal için Ctrl + C..." _ ;;
esac

mkdir -p "$HOME/Library/LaunchAgents" "$APP_DIR/data"
[ -d "node_modules/playwright-core" ] || npm install --no-audit --no-fund
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array><string>$NODE</string><string>server.js</string></array>
  <key>WorkingDirectory</key><string>$APP_DIR</string>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>$(dirname "$NODE"):/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
  <key>StandardOutPath</key><string>$APP_DIR/data/server.log</string>
  <key>StandardErrorPath</key><string>$APP_DIR/data/server.log</string>
</dict>
</plist>
PL

launchctl bootout "gui/$(id -u)/$LABEL" >/dev/null 2>&1
sleep 1
# baslat.command ile açık bir kopya varsa önce kapatılmalı (aynı portu ikisi birden kullanamaz)
SAVED_PORT="$( [ -f data/port ] && tr -dc '0-9' < data/port )"
if is_ours "${SAVED_PORT:-3000}"; then
  echo "Araç şu an bir Terminal penceresinde (baslat.command) açık. O pencerede Control + C ile kapatıp bu dosyayı tekrar çalıştır."
  rm -f "$PLIST"; read -r -p "Kapatmak için Enter'a bas..." _; exit 1
fi
PORT=""; pick_port   # eski kopya durdurulduktan sonra port seç
# plist'e portu yaz
/usr/bin/sed -i '' "s#<key>PATH</key>#<key>PORT</key><string>$PORT</string><key>PATH</key>#" "$PLIST" 2>/dev/null \
  || sed -i "s#<key>PATH</key>#<key>PORT</key><string>$PORT</string><key>PATH</key>#" "$PLIST"
launchctl bootstrap "gui/$(id -u)" "$PLIST" || launchctl load -w "$PLIST"
for i in 1 2 3 4 5 6 7 8; do sleep 1; is_ours "$PORT" && break; done
if is_ours "$PORT"; then
  echo "✓ Tamam: araç şimdi arka planda çalışıyor ve Mac her açıldığında kendiliğinden başlayacak."
  echo "  Panel: http://localhost:$PORT   ·   Kayıtlar: $APP_DIR/data/server.log"
  open "http://localhost:$PORT"
else
  echo "Araç başlatıldı ama henüz cevap vermiyor. Birkaç saniye sonra http://localhost:$PORT adresini aç."
  echo "Sorun olursa kayıt dosyasına bak: $APP_DIR/data/server.log"
fi
echo "Kaldırmak için: otomatik-baslat-kaldir.command"
read -r -p "Kapatmak için Enter'a bas..." _
