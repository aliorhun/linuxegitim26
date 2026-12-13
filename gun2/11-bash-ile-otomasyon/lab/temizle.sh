#!/bin/bash
# Modül 11 laboratuvarını kaldırır: cron dosyası, timer ve servis birimleri, lab11-* kullanıcı
# ve grupları, /srv/lab11, /var/backups/lab11. YALNIZCA test sanal makinesinde: sudo bash temizle.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }

rm -f /etc/cron.d/lab11
if [ -d /run/systemd/system ]; then
  systemctl disable --now lab11-kontrol.timer 2>/dev/null || true
  systemctl stop 'lab11-*.timer' 'lab11-*.service' 2>/dev/null || true
fi
rm -f /etc/systemd/system/lab11-kontrol.service /etc/systemd/system/lab11-kontrol.timer \
      /etc/systemd/system/lab11-bildir@.service
[ -d /run/systemd/system ] && systemctl daemon-reload

for k in $(getent passwd | cut -d: -f1 | grep '^lab11-' || true); do userdel -r "$k" 2>/dev/null; done
for g in $(getent group | cut -d: -f1 | grep '^lab11-' || true); do groupdel "$g" 2>/dev/null; done

rm -rf /srv/lab11 /var/backups/lab11
rm -f /run/lock/yedekle.sh.lock
echo "Laboratuvar kaldırıldı."
