#!/bin/bash
# Modül 13 laboratuvarı: senaryonun düzeltilip düzeltilmediğini denetler.
# Kullanım: sudo bash kontrol.sh <1|2|3|4>
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
L=/srv/lab13; R=/run/lab13; hata=0
iyi()  { echo "  TAMAM        $*"; }
kotu() { echo "  HENÜZ DEĞİL  $*"; hata=1; }

case "${1:-}" in
1)
  mountpoint -q "$L/veri" || { echo "Senaryo 1 kurulu değil"; exit 2; }
  y=$(df --output=pcent "$L/veri" | tail -1 | tr -dc 0-9)
  (( y < 80 )) && iyi "doluluk %$y" || kotu "doluluk %$y (hedef < %80)"
  [ -e "$L/veri/log/app.log" ] && iyi "app.log yerinde" || kotu "app.log silinmiş: uygulama hâlâ eski dosyaya yazıyor olabilir"
  n=$(find /proc/[0-9]*/fd -lname "$L/veri/*(deleted)" 2>/dev/null | while read -r f; do s=$(stat -Lc %s "$f" 2>/dev/null || echo 0); (( s > 1048576 )) && echo "$f"; done | wc -l)
  (( n == 0 )) && iyi "silinmiş ama açık büyük dosya yok" || kotu "$n silinmiş ama açık büyük dosya var (lsof +L1)"
  ;;
2)
  systemctl is-active -q lab13-web && iyi "lab13-web aktif" || kotu "lab13-web aktif değil: systemctl status lab13-web"
  p=$(sed -n 's/^PORT=//p' "$L/web.conf" 2>/dev/null)
  curl -s --noproxy '*' -m 3 "http://127.0.0.1:${p:-8813}/" | grep -q 'lab13-web' && iyi "127.0.0.1:${p:-8813} yanıt veriyor" || kotu "127.0.0.1:${p:-8813} yanıt vermiyor"
  u=$(systemctl show -p User --value lab13-web 2>/dev/null)
  [ "$u" != root ] && [ -n "$u" ] && iyi "servis root olmayan kullanıcıyla ($u)" || kotu "servis root ile ya da User= olmadan çalışıyor: bunu çözüm sayma"
  ;;
3)
  O=$(cat "$R/ogrenci" 2>/dev/null) || { echo "Senaryo 3 kurulu değil"; exit 2; }
  if ssh -i "$O/ali_anahtar" -p 2213 -o BatchMode=yes -o StrictHostKeyChecking=no \
       -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR lab13-ali@127.0.0.1 'echo merhaba' 2>/dev/null | grep -q merhaba; then
    iyi "lab13-ali anahtarla girip komut çalıştırabiliyor"
  else
    kotu "lab13-ali giriş yapamıyor: ssh -v ve /var/log/lab13-sshd.log"
  fi
  grep -q '^PasswordAuthentication no' /etc/lab13/sshd_config && iyi "parola girişi hâlâ kapalı" || kotu "parola girişi açılmış: bu çözüm değil"
  m=$(stat -c %a /home/lab13-ali/.ssh/authorized_keys 2>/dev/null)
  [[ $m =~ ^[0-7][0-4][0-4]$ ]] && iyi "authorized_keys izni $m" || kotu "authorized_keys izni $m"
  ;;
4)
  if grep -q '# lab13$' /etc/fstab; then
    grep '# lab13$' /etc/fstab | grep -q nofail && iyi "lab13 satırında nofail var" || kotu "lab13 satırı hâlâ açılışı kilitler (nofail yok)"
  else
    iyi "bozuk lab13 satırı kaldırılmış"
  fi
  findmnt --verify >/dev/null 2>&1 && iyi "findmnt --verify temiz" || echo "  BİLGİ        findmnt --verify uyarı veriyor (lab13 dışı satırlar olabilir): findmnt --verify"
  s=$(systemctl is-system-running 2>/dev/null)
  [[ $s == running || $s == degraded ]] && iyi "sistem normal açılmış ($s)" || kotu "sistem durumu: $s"
  ;;
*) echo "Kullanım: sudo bash $0 <1|2|3|4>"; exit 2 ;;
esac
(( hata == 0 )) && echo "Senaryo ${1} çözüldü." || echo "Devam edin."
exit $hata
