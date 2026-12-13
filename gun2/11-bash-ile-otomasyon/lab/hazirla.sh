#!/bin/bash
# Modül 11 laboratuvarı: /srv/lab11 altına betiklerin üzerinde çalışacağı veriyi kurar:
#   veri/          boşluklu adlar dahil örnek dosyalar (yedeklenecek)
#   loglar/        ERROR/WARN satırları olan uygulama günlükleri
#   kullanicilar.csv  toplu kullanıcı ekleme girdisi (yorum ve boş satır içerir)
#   sertifikalar/  biri 10, biri 60 gün sonra dolan iki sertifika
#   bin/           betiklerinizi buraya yazın (cron ve timer buradan çalıştırır)
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
[ -d /srv/lab11 ] && { echo "Laboratuvar zaten hazır: önce temizle.sh"; exit 1; }
command -v openssl >/dev/null || { echo "eksik araç: openssl"; exit 1; }

L=/srv/lab11
mkdir -p "$L"/{veri/raporlar,loglar,sertifikalar,bin}

# yedeklenecek veri
echo "sunucu envanteri" > "$L/veri/envanter.txt"
echo "aralık raporu"    > "$L/veri/raporlar/Aylık Rapor.txt"
echo "ayar=1"           > "$L/veri/uygulama.conf"
head -c 200000 /dev/urandom > "$L/veri/veri.bin"

# uygulama günlükleri
for g in web api odeme; do
  for i in $(seq 1 40); do
    case $(( (i * ${#g}) % 7 )) in
      0) s=ERROR ;; 1|2) s=WARN ;; *) s=INFO ;;
    esac
    printf '2026-12-13T10:%02d:00 %s %s istek %d\n' "$i" "$s" "$g" "$i"
  done > "$L/loglar/$g.log"
done
: > "$L/loglar/bos.log"

# toplu kullanıcı girdisi
cat > "$L/kullanicilar.csv" <<'CSV'
# ad,grup,kabuk
lab11-ayse,lab11-muhasebe,/bin/bash
lab11-mehmet,lab11-yazilim,/bin/bash

lab11-servis,lab11-yazilim,/usr/sbin/nologin
CSV

# sertifikalar: 10 gün ve 60 gün geçerli
for g in 10 60; do
  openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days "$g" \
    -keyout "$L/sertifikalar/servis-${g}gun.key" -out "$L/sertifikalar/servis-${g}gun.crt" \
    -subj "/CN=servis-${g}gun.lab11.local" 2>/dev/null
done
chmod 600 "$L"/sertifikalar/*.key

cat <<MSG
Laboratuvar hazır: $L
  veri/  loglar/  kullanicilar.csv  sertifikalar/  bin/ (betikleriniz)
Görevleri slayttan izleyin. Bitince: sudo bash temizle.sh
MSG
