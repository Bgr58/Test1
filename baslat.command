#!/bin/bash
# Maç Tahmin Shorts — Mac başlatıcı (çift tıkla)
cd "$(dirname "$0")" || exit 1
source ./mac-port.sh

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js bulunamadı. https://nodejs.org adresinden LTS sürümünü (macOS Installer) kurup tekrar dene."
  read -r -p "Kapatmak için Enter'a bas..." _; exit 1
fi

# Port seç: 3000'i başka bir uygulama (ör. başka bir yerel uygulama) kullanıyorsa boş bir porta geç
pick_port
# Zaten çalışıyorsa (ör. otomatik başlatma açıksa) sadece paneli aç
if is_ours "$PORT"; then
  echo "Araç zaten çalışıyor, panel açılıyor: http://localhost:$PORT"
  open "http://localhost:$PORT"
  exit 0
fi

# İlk kurulum: arka plan video üreticisi
if [ ! -d "node_modules/playwright-core" ]; then
  echo "İlk kurulum: arka plan video üreticisi kuruluyor, biraz bekle..."
  npm install --no-audit --no-fund || echo "UYARI: npm install başarısız. Tek video çalışır, otomatik kuyruk çalışmayabilir."
fi

# Arka plan üretimi için tarayıcı: Chrome/Edge yoksa ücretsiz Chromium indir (bir kerelik, ~150 MB)
if [ ! -d "/Applications/Google Chrome.app" ] && [ ! -d "$HOME/Applications/Google Chrome.app" ] \
   && [ ! -d "/Applications/Microsoft Edge.app" ] && [ ! -d "$HOME/Library/Caches/ms-playwright" ]; then
  echo "Chrome bulunamadı: arka plan video üretimi için Chromium indiriliyor (bir kerelik)..."
  npx --yes playwright-core install chromium || echo "UYARI: Chromium indirilemedi. Google Chrome kurarsan da olur."
fi

echo ""
echo "Maç Tahmin aracı çalışıyor. Bu pencereyi KAPATMA (küçültebilirsin)."
echo "Otomatik kuyruk bu pencere açık olduğu sürece işlenir."
echo ""
echo "Panel: http://localhost:$PORT"
( for i in 1 2 3 4 5 6 7 8 9 10; do sleep 1; is_ours "$PORT" && break; done; open "http://localhost:$PORT" ) &
PORT="$PORT" exec node server.js
