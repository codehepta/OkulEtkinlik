#!/bin/bash
# Kullanım (depo kökünden): docs/deneme/uret.sh <önizleme_klasörü>
# PDF'leri docs/deneme/ altına, sayfa PNG'lerini önizleme klasörüne yazar. Önizleme klasörü deponun dışında olmalı.
set -euo pipefail
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
DIR="$(cd "$(dirname "$0")" && pwd)"; OUT="$1"; mkdir -p "$OUT"
pdf() { "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf="$2" "$1" 2>/dev/null; }
for spec in kagit:11 formlar:3; do
  kisa="${spec%%:*}"; n="${spec##*:}"; html="$DIR/bulmaca-koyu-$kisa.html"
  [ -f "$html" ] || continue
  pdf "file://$html" "$DIR/bulmaca-koyu-$kisa.pdf"
  for i in $(seq 1 "$n"); do
    p=$(printf "%02d" "$i")
    pdf "file://$html#s$i" "$OUT/$kisa-s$p.pdf"
    sips -s format png --resampleHeight 2339 "$OUT/$kisa-s$p.pdf" --out "$OUT/$kisa-s$p.png" >/dev/null
  done
done
