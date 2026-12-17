#!/bin/bash
# Mac açılınca (oturum açınca) aracı arka planda otomatik başlatır (launchd).
cd "$(dirname "$0")" || exit 1
APP_DIR="$(pwd)"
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
launchctl bootstrap "gui/$(id -u)" "$PLIST" || launchctl load -w "$PLIST"
sleep 3
if curl -s -o /dev/null --max-time 3 "http://localhost:3000/api/competitions"; then
  echo "✓ Tamam: araç şimdi arka planda çalışıyor ve Mac her açıldığında kendiliğinden başlayacak."
  echo "  Panel: http://localhost:3000   ·   Kayıtlar: $APP_DIR/data/server.log"
  open "http://localhost:3000"
else
  echo "Araç başlatıldı ama henüz cevap vermiyor. Birkaç saniye sonra http://localhost:3000 adresini aç."
  echo "Sorun olursa kayıt dosyasına bak: $APP_DIR/data/server.log"
fi
echo "Kaldırmak için: otomatik-baslat-kaldir.command"
read -r -p "Kapatmak için Enter'a bas..." _
