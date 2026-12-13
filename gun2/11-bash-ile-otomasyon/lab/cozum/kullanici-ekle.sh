#!/bin/bash
# Görev 3 · while read, IFS, tekrar çalıştırılabilirlik
# Kullanım: kullanici-ekle.sh [CSV]   (varsayılan /srv/lab11/kullanicilar.csv)
set -euo pipefail
csv=${1:-/srv/lab11/kullanicilar.csv}
[[ -r $csv ]] || { echo "okunamıyor: $csv" >&2; exit 2; }
eklenen=0

while IFS=, read -r ad grup kabuk; do
  [[ -z $ad || $ad == \#* ]] && continue
  if id "$ad" &>/dev/null; then
    echo "zaten var : $ad"
    continue
  fi
  groupadd -f "$grup"
  useradd -m -g "$grup" -s "${kabuk:-/bin/bash}" "$ad"
  echo "eklendi   : $ad ($grup)"
  eklenen=$(( eklenen + 1 ))
done < "$csv"
echo "Bu çalıştırmada eklenen: $eklenen"
