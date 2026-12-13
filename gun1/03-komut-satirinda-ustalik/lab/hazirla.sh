#!/bin/sh
# Görev 4 için eski tarihli log dosyaları üretir. Kullanım: sh hazirla.sh
set -eu
cd "$(dirname "$0")"
mkdir -p eski
for g in 1 3 5 8 10 15 20 30; do
  f="eski/app-$g-gun-once.log"
  seq 1 2000 | sed "s/^/satir /" > "$f"
  touch -d "$g days ago" "$f"
done
echo "eski/ altında $(ls eski | wc -l) dosya oluşturuldu."
