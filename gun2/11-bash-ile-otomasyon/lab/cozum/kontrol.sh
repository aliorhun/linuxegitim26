#!/bin/bash
# kontrol.sh — disk doluluğu ve sertifika süresi kontrolü (Görev 6, timer ile çalışır)
# Sorun yoksa 0, sorun varsa 1 döner; systemd bu kodla OnFailure= birimini tetikler.
# Ayarlar ortam değişkeniyle: ESIK (%), GUN (sertifika uyarı günü), SERT_DIZIN
set -euo pipefail
esik=${ESIK:-85}
gun=${GUN:-21}
sert_dizin=${SERT_DIZIN:-/srv/lab11/sertifikalar}
sorun=0
log() { logger -t kontrol -- "$*" 2>/dev/null || true; echo "$*"; }

while read -r yuzde nokta; do
  yuzde=${yuzde%\%}
  if (( yuzde >= esik )); then
    log "DİSK: $nokta %$yuzde dolu (eşik %$esik)"
    sorun=1
  fi
done < <(df --output=pcent,target -x tmpfs -x devtmpfs -x overlay -x squashfs 2>/dev/null | tail -n +2)

for c in "$sert_dizin"/*.crt; do
  [[ -e $c ]] || continue
  if ! openssl x509 -in "$c" -noout -checkend $(( gun * 86400 )) >/dev/null; then
    bitis=$(openssl x509 -in "$c" -noout -enddate | cut -d= -f2)
    log "SERTİFİKA: ${c##*/} $gun günden önce doluyor ($bitis)"
    sorun=1
  fi
done

(( sorun == 0 )) && log "kontrol: sorun yok"
exit "$sorun"
