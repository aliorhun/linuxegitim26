#!/bin/bash
# Modül 11 laboratuvarının örnek çözümü (eğitmen ve kontrol için). Önce hazirla.sh çalışmış olmalı.
# Betikleri /srv/lab11/bin altına kopyalar, her görevi çalıştırıp sonucunu gösterir.
# cron ve timer adımları yalnızca ilgili servis varsa kurulur.
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
[ -d /srv/lab11 ] || { echo "önce hazirla.sh"; exit 1; }
BURASI=$(cd "$(dirname "$0")" && pwd)
B=/srv/lab11/bin
install -m 755 "$BURASI"/{sunucu-bilgi,log-ozet,kullanici-ekle,yedekle,kontrol}.sh "$B/"
kod() { echo "   → exit $1"; }

echo "== Görev 1: değişkenler ve parametreler"
"$B/sunucu-bilgi.sh"; kod $?
"$B/sunucu-bilgi.sh" /yok/dizin; kod $?

echo "== Görev 2: döngü ve exit code"
"$B/log-ozet.sh" 10; kod $?
"$B/log-ozet.sh" 100; kod $?
"$B/log-ozet.sh" on; kod $?

echo "== Görev 3: while read ile toplu kullanıcı (iki kez: ikincisinde değişiklik yok)"
"$B/kullanici-ekle.sh"; kod $?
"$B/kullanici-ekle.sh" | tail -1
getent passwd lab11-ayse lab11-servis | cut -d: -f1,7

echo "== Görev 4: hata yönetimi"
"$B/yedekle.sh" /srv/lab11/veri; kod $?
ls -la /var/backups/lab11/
tar -tzf /var/backups/lab11/veri-*.tar.gz | head -4
"$B/yedekle.sh"; kod $?                       # parametre yok → 1 (${1:?})
"$B/yedekle.sh" /yok; kod $?                   # kaynak yok → 2
( flock 9; sleep 3 ) 9>/run/lock/yedekle.sh.lock & sleep 0.5
"$B/yedekle.sh" /srv/lab11/veri; kod $?        # kilit tutuluyor → 4
wait
touch -d '10 days ago' /var/backups/lab11/veri-2026-01-01_000000.tar.gz
"$B/yedekle.sh" /srv/lab11/veri /var/backups/lab11 7; kod $?   # eski arşiv silinir
find /var/backups/lab11 -maxdepth 1 -name 'veri-*.tar.gz' | wc -l     # 2: eski olan silindi
find /var/backups/lab11 -maxdepth 1 -name '.yedek.*' | wc -l        # geride geçici dosya yok: 0
bash -n "$B/yedekle.sh" && echo "   sözdizimi tamam"
command -v shellcheck >/dev/null && shellcheck "$B"/*.sh && echo "   shellcheck temiz"

echo "== Görev 5: cron"
if command -v crontab >/dev/null && [ -d /etc/cron.d ]; then
  install -m 644 "$BURASI/lab11.cron" /etc/cron.d/lab11
  echo "   /etc/cron.d/lab11 kuruldu; 2 dakika sonra: tail /var/log/lab11-yedek.log ve journalctl -t yedekle.sh"
else
  echo "   cron yok (container?): lab11.cron dosyasını /etc/cron.d/lab11 olarak koyun"
fi

echo "== Görev 6: timer + OnFailure"
ESIK=99 GUN=21 "$B/kontrol.sh"; kod $?       # 10 günlük sertifika → 1
ESIK=99 GUN=5  "$B/kontrol.sh"; kod $?       # 5 gün eşiğinde sorun yok → 0
if [ -d /run/systemd/system ]; then
  install -m 644 "$BURASI"/lab11-kontrol.{service,timer} "$BURASI/lab11-bildir@.service" /etc/systemd/system/
  systemd-analyze verify /etc/systemd/system/lab11-kontrol.service 2>&1 | grep -v '^$' || true
  systemctl daemon-reload
  systemctl enable --now lab11-kontrol.timer
  systemctl list-timers lab11-kontrol.timer --no-pager
  systemctl start lab11-kontrol.service; kod $?
  sleep 1
  journalctl -t lab11-bildir -n 2 --no-pager
  systemd-analyze calendar '*:0/5' --iterations=2
else
  echo "   systemd yok (container?): birim dosyalarını /etc/systemd/system altına kopyalayın"
fi
