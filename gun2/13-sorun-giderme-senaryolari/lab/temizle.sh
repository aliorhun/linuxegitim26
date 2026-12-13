#!/bin/bash
# Modül 13 laboratuvarını tamamen kaldırır. YALNIZCA test sanal makinesinde: sudo bash temizle.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
R=/run/lab13
for f in "$R"/*.pid; do [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null; done
pkill -f '/srv/lab13/lab13-' 2>/dev/null; sleep 1; pkill -9 -f '/srv/lab13/lab13-' 2>/dev/null
# senaryo 2
if [ -d /run/systemd/system ] && [ -f /etc/systemd/system/lab13-web.service ]; then
  systemctl disable --now lab13-web.service 2>/dev/null
  rm -f /etc/systemd/system/lab13-web.service; systemctl daemon-reload; systemctl reset-failed lab13-web.service 2>/dev/null
fi
id lab13web >/dev/null 2>&1 && userdel lab13web
# senaryo 3
id lab13-ali >/dev/null 2>&1 && userdel -r lab13-ali 2>/dev/null
id lab13-ayse >/dev/null 2>&1 && userdel -r lab13-ayse 2>/dev/null
O=$(cat "$R/ogrenci" 2>/dev/null); [ -n "$O" ] && rm -rf "$O"
rm -rf /etc/lab13 /var/log/lab13-sshd.log
# senaryo 1
if mountpoint -q /srv/lab13/veri; then umount -l /srv/lab13/veri; fi
[ -f "$R/loop" ] && losetup -d "$(cat "$R/loop")" 2>/dev/null
# senaryo 4
if grep -q '# lab13$' /etc/fstab; then
  cp -a /etc/fstab /etc/fstab.lab13-temizle-oncesi
  sed -i '/# lab13$/d' /etc/fstab
  [ -d /run/systemd/system ] && systemctl daemon-reload
fi
rm -rf /srv/lab13 /var/lib/lab13 "$R"
echo "Laboratuvar kaldırıldı."
