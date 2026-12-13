#!/bin/bash
# Modül 13 laboratuvarının örnek çözümü: önce kanıtı gösterir, sonra düzeltir.
# Kullanım: sudo bash cozum.sh <1|2|3|4>   (eğitmen ve kontrol için)
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
L=/srv/lab13; R=/run/lab13
adim() { echo; echo "== $*"; }

case "${1:-}" in
1)
  adim "Belirti: hangi dosya sistemi dolu?"
  df -h --output=source,size,used,avail,pcent,target "$L/veri"
  adim "Suçlu: yukarıdan aşağı (gizli dizinler dahil)"
  du -xah --max-depth=2 "$L/veri" 2>/dev/null | sort -h | tail -6
  adim "df ile du farkı: silinmiş ama açık dosya"
  lsof +L1 2>/dev/null | grep -E 'COMMAND|lab13' | awk '{print $1, $2, $4, $7, $(NF-1), $NF}'
  adim "Düzeltme"
  : > "$L/veri/log/app.log"                   && echo "app.log boşaltıldı (rm değil: uygulama açık tutuyor)"
  rm -f "$L/veri/log/app.log".[0-9]           && echo "eski döndürülmüş loglar silindi"
  rm -rf "$L/veri/tmp/.onbellek"              && echo "gizli önbellek silindi"
  P=$(cat "$R/uygulama.pid")
  for fd in /proc/"$P"/fd/*; do
    [[ $(readlink "$fd") == *'(deleted)' ]] && : > "$fd" && echo "silinmiş açık dosya boşaltıldı: $fd"
  done
  echo "eski-dokum.sql bilinçli olarak SİLİNMEDİ: önce sahibine sorulur, gerekirse başka diske taşınır"
  df -h --output=pcent,target "$L/veri" | tail -1
  ;;
2)
  adim "Belirti"
  systemctl status lab13-web --no-pager -n 0 | sed -n '1,6p'
  adim "Hata 1: User= hesabı yok (217/USER) → hesabı oluştur"
  id lab13web >/dev/null 2>&1 || useradd -r -s /usr/sbin/nologin -d /nonexistent lab13web
  adim "Hata 2: çalıştırma izni yok (203/EXEC)"
  ls -l "$L/lab13-web"; chmod 755 "$L/lab13-web"
  adim "Hata 3: port meşgul"
  systemctl reset-failed lab13-web; systemctl restart lab13-web; sleep 2
  journalctl -u lab13-web -n 3 --no-pager -o cat
  ss -ltnp 'sport = :8813'
  echo "Seçenek: işgalci süreç gereksizse durdurulur; gerekliyse lab13-web başka porta alınır."
  sed -i 's/^PORT=.*/PORT=8814/' "$L/web.conf" && echo "web.conf: PORT=8814"
  systemctl restart lab13-web; sleep 2; systemctl is-active lab13-web
  curl -s --noproxy '*' http://127.0.0.1:8814/
  ;;
3)
  O=$(cat "$R/ogrenci")
  adim "İstemci: ssh -v"
  ssh -v -i "$O/ali_anahtar" -p 2213 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
      lab13-ali@127.0.0.1 true 2>&1 | grep -E 'Connection established|Offering|Authentications that|Permission denied|closed' | head -5
  adim "Sunucu logu"
  tail -3 /var/log/lab13-sshd.log
  adim "Hata 1: AllowUsers"
  sed -i 's/^AllowUsers .*/AllowUsers lab13-ayse lab13-ali/' /etc/lab13/sshd_config
  SSHD=$(command -v sshd || echo /usr/sbin/sshd)
  "$SSHD" -t -f /etc/lab13/sshd_config && kill -HUP "$(cat "$R/sshd.pid")" && sleep 1
  ssh -i "$O/ali_anahtar" -p 2213 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null lab13-ali@127.0.0.1 true 2>&1 | tail -1
  grep -E "refused|not allowed|Failed" /var/log/lab13-sshd.log | tail -2
  adim "Hata 2: StrictModes, authorized_keys izni"
  stat -c '%a %U %n' /home/lab13-ali /home/lab13-ali/.ssh /home/lab13-ali/.ssh/authorized_keys
  chmod 600 /home/lab13-ali/.ssh/authorized_keys
  ssh -i "$O/ali_anahtar" -p 2213 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null lab13-ali@127.0.0.1 true 2>&1 | tail -1
  adim "Hata 3: kabuk nologin"
  getent passwd lab13-ali | cut -d: -f7
  usermod -s /bin/bash lab13-ali
  ssh -i "$O/ali_anahtar" -p 2213 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null lab13-ali@127.0.0.1 'echo "girdim: $(whoami)"'
  ;;
4)
  adim "Yeniden başlatmadan önce yakalanabilirdi"
  findmnt --verify 2>&1 | grep -B1 -A2 lab13 | head -6
  adim "Emergency mode'da (konsoldan) yapılanlar"
  cat <<'T'
  journalctl -xb -p err | head          # "Timed out waiting for device /dev/disk/by-uuid/0000aaaa-…"
  mount -o remount,rw /
  vi /etc/fstab                         # lab13 satırını sil ya da nofail ekle
  findmnt --verify
  systemctl daemon-reload ; systemctl default
  Ubuntu'da root kilitliyse: GRUB'da e → linux satırına init=/bin/bash → mount -o remount,rw / → düzelt → exec /sbin/init
T
  adim "Düzeltme (burada, çalışan sistemde)"
  sed -i '/# lab13$/s/defaults/defaults,nofail/' /etc/fstab && grep '# lab13$' /etc/fstab
  [ -d /run/systemd/system ] && systemctl daemon-reload
  echo "Not: findmnt --verify bulunamayan kaynağı nofail'li satırda da [E] olarak işaretler;"
  echo "     fark, nofail'in açılışı emergency mode'a düşürmemesidir. Kalıcı çözüm satırı düzeltmek ya da silmektir."
  ;;
*) echo "Kullanım: sudo bash $0 <1|2|3|4>"; exit 2 ;;
esac
