#!/bin/bash
# Maç Tahmin Shorts — Mac güncelleyici (çift tıkla)
# Sadece aracın kendi dosyalarını yeniler: data/ (YouTube bağlantısı, kuyruk, karne), output/, music/, sounds/ korunur.
cd "$(dirname "$0")" || exit 1
APP_DIR="$(pwd)"
BRANCH="claude/sleepy-archimedes-mzmfp9"
URL="https://github.com/Bgr58/Test1/archive/refs/heads/${BRANCH}.zip"
TMP="$(mktemp -d)"

echo "Son sürüm indiriliyor..."
if ! curl -fsSL -o "$TMP/app.zip" "$URL"; then
  echo "İndirme başarısız (internet bağlantını kontrol et)."; rm -rf "$TMP"
  read -r -p "Kapatmak için Enter'a bas..." _; exit 1
fi
unzip -q "$TMP/app.zip" -d "$TMP" || { echo "Arşiv açılamadı."; rm -rf "$TMP"; exit 1; }
SRC="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -1)"

if [ -z "$SRC" ] || [ ! -f "$SRC/server.js" ]; then
  echo "İndirilen arşiv beklenen dosyaları içermiyor, güncelleme yapılmadı."; rm -rf "$TMP"
  read -r -p "Kapatmak için Enter'a bas..." _; exit 1
fi
# Arşivde data/, output/, node_modules/ ve kişisel müzik/ses dosyaları YOK; kopyalama sadece aracın kendi
# dosyalarını yeniler, kullanıcı verilerine dokunmaz.
if ! cp -R "$SRC/." "$APP_DIR/"; then
  echo "Dosyalar kopyalanamadı, güncelleme tamamlanmadı."; rm -rf "$TMP"
  read -r -p "Kapatmak için Enter'a bas..." _; exit 1
fi
rm -rf "$TMP"
chmod +x "$APP_DIR"/*.command 2>/dev/null
echo "Bağımlılıklar kontrol ediliyor..."
npm install --no-audit --no-fund >/dev/null 2>&1

# otomatik başlatma açıksa sunucuyu yeni sürümle yeniden başlat
if launchctl print "gui/$(id -u)/com.mactahmin.server" >/dev/null 2>&1; then
  launchctl kickstart -k "gui/$(id -u)/com.mactahmin.server" && echo "Arka plandaki araç yeni sürümle yeniden başlatıldı."
else
  echo "Araç açıksa Terminal penceresinde Ctrl + C ile kapatıp baslat.command ile yeniden aç."
fi
echo ""
echo "✓ Güncelleme tamam."
read -r -p "Kapatmak için Enter'a bas..." _
