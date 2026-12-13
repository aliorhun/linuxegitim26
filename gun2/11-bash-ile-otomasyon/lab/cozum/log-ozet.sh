#!/bin/bash
# Görev 2 · for döngüsü, koşullar, exit code
# Kullanım: log-ozet.sh [ESİK]  — toplam ERROR sayısı ESİK’i aşarsa 1 döner (varsayılan 10)
set -euo pipefail
esik=${1:-10}
[[ $esik =~ ^[0-9]+$ ]] || { echo "ESİK sayı olmalı: $esik" >&2; exit 2; }
toplam=0

printf '%-12s %6s %6s\n' DOSYA ERROR WARN
for f in /srv/lab11/loglar/*.log; do
  [[ -e $f ]] || continue
  if [[ ! -s $f ]]; then
    printf '%-12s %13s\n' "${f##*/}" "(boş)"
    continue
  fi
  e=$(grep -c ' ERROR ' "$f" || true)
  w=$(grep -c ' WARN ' "$f" || true)
  printf '%-12s %6d %6d\n' "${f##*/}" "$e" "$w"
  toplam=$(( toplam + e ))
done
echo "Toplam ERROR: $toplam (eşik $esik)"
if (( toplam > esik )); then
  exit 1
fi
