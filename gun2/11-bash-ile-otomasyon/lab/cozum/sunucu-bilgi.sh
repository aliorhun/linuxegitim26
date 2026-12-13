#!/bin/bash
# Görev 1 · değişkenler ve parametreler
# Kullanım: sunucu-bilgi.sh [DİZİN]   (varsayılan /srv/lab11/veri)
set -euo pipefail
dizin=${1:-/srv/lab11/veri}
[[ -d $dizin ]] || { echo "dizin yok: $dizin" >&2; exit 2; }

sunucu=$(hostname)
dosya_sayisi=$(find "$dizin" -type f | wc -l)
boyut=$(du -sh -- "$dizin" | cut -f1)

echo "Sunucu      : $sunucu"
echo "Betik       : ${0##*/} (PID $$), $# argüman"
echo "Dizin       : $dizin"
echo "Dosya sayısı: $dosya_sayisi"
echo "Toplam boyut: $boyut"
