#!/bin/bash
# Mac betiklerinin ortak port seçimi (source edilir). 3000'i başka bir uygulama kullanıyorsa boş bir port seçer
# ve data/port dosyasında hatırlar; böylece araç hep aynı adreste açılır.
# Sonuç: PORT değişkeni ve şu fonksiyonlar: is_ours <port>, in_use <port>

is_ours() { curl -fs --max-time 2 "http://localhost:$1/api/competitions" 2>/dev/null | grep -q '"competitions"'; }
in_use() {
  if command -v lsof >/dev/null 2>&1 && lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1; then return 0; fi
  curl -s -o /dev/null --max-time 1 "http://localhost:$1/" 2>/dev/null
}

pick_port() {
  mkdir -p data
  local saved=""
  [ -f data/port ] && saved="$(tr -dc '0-9' < data/port)"
  PORT="${PORT:-${saved:-3000}}"
  if is_ours "$PORT"; then return 0; fi          # araç bu portta zaten çalışıyor
  if in_use "$PORT"; then                         # port başka bir uygulamada
    local other="$PORT" p
    for p in $(seq 3210 3299); do
      if is_ours "$p"; then PORT="$p"; echo "$PORT" > data/port; return 0; fi
      if ! in_use "$p"; then PORT="$p"; break; fi
    done
    echo "ℹ $other portunu başka bir uygulama kullanıyor; araç $PORT portunda açılacak (http://localhost:$PORT)."
  fi
  echo "$PORT" > data/port
}
