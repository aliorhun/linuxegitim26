#!/bin/bash
# Modül 6 laboratuvarının oluşturduğu süreç, unit ve dosyaları kaldırır.
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }

UNITS="siparis.service yedek.timer yedek.service senkron.timer senkron.service"
for u in $UNITS; do systemctl disable --now "$u" 2>/dev/null; done

for f in siparis.service yedek.service yedek.timer senkron.service senkron.timer; do
  rm -f "/etc/systemd/system/$f"
done
rm -rf /etc/systemd/system/siparis.service.d /etc/systemd/system/senkron.service.d
systemctl daemon-reload
systemctl reset-failed $UNITS 2>/dev/null

if [ -f /run/lab6/raporcu.pid ]; then
  kill "$(cat /run/lab6/raporcu.pid)" 2>/dev/null
fi
rm -rf /run/lab6 /opt/lab6 /var/tmp/lab6-yedek
echo "Temizlendi."
