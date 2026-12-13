#!/bin/bash
# Modül 8 laboratuvarı: gerçek disklere dokunmadan çalışmak için üç sanal disk (loop) hazırlar.
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
for k in losetup parted mkfs.ext4 mkfs.xfs pvcreate; do
  command -v "$k" >/dev/null || { echo "eksik araç: $k (paketler: util-linux parted e2fsprogs xfsprogs lvm2)"; exit 1; }
done
[ -e /run/lab8/aygitlar ] && { echo "Laboratuvar zaten hazır: önce temizle.sh"; exit 1; }

mkdir -p /var/lib/lab8 /run/lab8 /mnt/lab8
truncate -s 2G /var/lib/lab8/disk1.img     # seyrek dosyalar: yer kaplamaz
truncate -s 1G /var/lib/lab8/disk2.img
truncate -s 1G /var/lib/lab8/disk3.img
: > /run/lab8/aygitlar
for i in 1 2 3; do
  D=$(losetup -fP --show /var/lib/lab8/disk$i.img)
  echo "DISK$i=$D" >> /run/lab8/aygitlar
done
touch /mnt/lab8/BURADAYIM                    # Görev 3: bağlama noktasının altında kalan dosya

echo "Hazır. Laboratuvar diskleri:"
cat /run/lab8/aygitlar
echo "Bu adları her komutta dikkatle kullanın; sistem diskiyle karıştırmayın (lsblk)."
echo "Not: loop diskler yeniden başlatmada kaybolur; fstab satırlarında nofail kullanın."
