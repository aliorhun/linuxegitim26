#!/bin/bash
# yedekle.sh — bir dizini tarih damgalı arşive alır, eski arşivleri temizler (Görev 4)
# Kullanım: yedekle.sh KAYNAK [HEDEF] [SAKLA_GUN]
# Çıkış kodları: 0 tamam · 2 yanlış kullanım · 3 arşiv boş · 4 başka kopya çalışıyor
set -euo pipefail

readonly AD=${0##*/}
kaynak=${1:?"Kullanım: $AD KAYNAK [HEDEF] [SAKLA_GUN]"}
hedef=${2:-/var/backups/lab11}
sakla=${3:-7}

log()  { logger -t "$AD" -- "$*" 2>/dev/null || true; printf '%s %s\n' "$(date '+%F %T')" "$*" >&2; }
hata() { local kod=$1; shift; log "HATA: $*"; exit "$kod"; }

gecici=""
temizle() { if [[ -n $gecici ]]; then rm -f -- "$gecici"; fi; }
trap temizle EXIT
trap 'log "HATA: satır $LINENO: $BASH_COMMAND"' ERR

# aynı anda tek kopya
exec 9>"/run/lock/$AD.lock"
flock -n 9 || hata 4 "başka bir kopya çalışıyor"

main() {
  [[ -d $kaynak ]] || hata 2 "kaynak dizin yok: $kaynak"
  [[ $sakla =~ ^[0-9]+$ ]] || hata 2 "SAKLA_GUN sayı olmalı: $sakla"
  mkdir -p -- "$hedef"

  local ad arsiv
  ad=$(basename -- "$kaynak")
  arsiv="$hedef/${ad}-$(date +%F_%H%M%S).tar.gz"

  gecici=$(mktemp "$hedef/.yedek.XXXXXX")
  tar -czf "$gecici" -C "$(dirname -- "$kaynak")" -- "$ad"
  [[ -s $gecici ]] || hata 3 "arşiv boş: $gecici"
  mv -- "$gecici" "$arsiv"
  gecici=""
  log "tamam: $arsiv ($(du -h -- "$arsiv" | cut -f1))"

  while read -r eski; do
    log "silindi (>$sakla gün): $eski"
  done < <(find "$hedef" -maxdepth 1 -name "${ad}-*.tar.gz" -mtime +"$sakla" -print -delete)
}

main "$@"
