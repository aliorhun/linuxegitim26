#!/bin/bash
# Modül 8 laboratuvarının oluşturduğu her şeyi kaldırır: swap, bağlamalar, LVM, loop diskler, fstab satırları.
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
swapoff /var/lib/lab8/swapfile 2>/dev/null
for m in $(findmnt -rn -o TARGET | grep -E '^/mnt/lab8|^/srv/lab8' | sort -r); do umount "$m"; done
if command -v vgs >/dev/null && vgs vg_lab8 >/dev/null 2>&1; then
  lvremove -y vg_lab8 >/dev/null; vgremove -y vg_lab8 >/dev/null
fi
if [ -f /run/lab8/aygitlar ]; then
  . /run/lab8/aygitlar
  for D in "$DISK1" "$DISK2" "$DISK3"; do
    for P in "$D" "${D}p1" "${D}p2"; do pvremove -y "$P" >/dev/null 2>&1 || true; done
    losetup -d "$D" 2>/dev/null
  done
fi
if grep -q 'lab8' /etc/fstab; then
  cp /etc/fstab /etc/fstab.lab8-yedek
  sed -i '/lab8/d' /etc/fstab
  systemctl daemon-reload 2>/dev/null
  echo "fstab'tan lab8 satırları silindi (yedek: /etc/fstab.lab8-yedek)"
fi
rm -rf /var/lib/lab8 /run/lab8 /mnt/lab8 /srv/lab8
echo "Temizlendi."
