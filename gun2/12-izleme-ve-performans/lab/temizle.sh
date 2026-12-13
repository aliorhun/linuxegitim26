#!/bin/bash
# Modül 12 laboratuvarını durdurur ve kaldırır (kurulan sysstat, lsof gibi araçlar kalır).
# YALNIZCA test sanal makinesinde: sudo bash temizle.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
if [ -f /run/lab12/pids ]; then
  while read -r p; do kill "$p" 2>/dev/null; done < /run/lab12/pids
fi
pkill -f '/srv/lab12/bin/lab12-' 2>/dev/null
sleep 1
pkill -9 -f '/srv/lab12/bin/lab12-' 2>/dev/null
rm -rf /run/lab12 /srv/lab12 /var/tmp/lab12
echo "Laboratuvar kaldırıldı."
pgrep -fa 'lab12-' || true
