#!/bin/bash
# Modül 8 laboratuvarının örnek çözümü: görevleri sırayla uygular.
# Önce hazirla.sh çalışmış olmalı. Öğrenciler önce kendileri denesin; bu betik eğitmen ve kontrol içindir.
set -euo pipefail
. /run/lab8/aygitlar
bekle() { if command -v udevadm >/dev/null; then udevadm settle; else sleep 1; fi; }
echo "== Görev 1: keşif"
lsblk -o NAME,SIZE,TYPE,ROTA,MOUNTPOINTS "$DISK1" "$DISK2" "$DISK3"

echo "== Görev 2: GPT, iki bölüm, ext4"
parted -s "$DISK1" mklabel gpt
parted -s -a optimal "$DISK1" mkpart veri ext4 1MiB 1GiB
parted -s -a optimal "$DISK1" mkpart lvm 1GiB 100%
parted -s "$DISK1" set 2 lvm on
partprobe "$DISK1" 2>/dev/null || partx -u "$DISK1"; bekle
mkfs.ext4 -q -L lab8veri "${DISK1}p1"
blkid "${DISK1}p1"

echo "== Görev 3: bağlama noktası bir kapıdır"
ls /mnt/lab8
mount "${DISK1}p1" /mnt/lab8
mkdir -p /mnt/lab8/raporlar && echo ocak > /mnt/lab8/raporlar/ocak.txt
ls /mnt/lab8
findmnt -T /mnt/lab8/raporlar/ocak.txt
umount /mnt/lab8 && ls /mnt/lab8

echo "== Görev 4: fstab (UUID, nofail)"
U=$(blkid -s UUID -o value "${DISK1}p1")
echo "UUID=$U /mnt/lab8 ext4 defaults,noatime,nofail,x-systemd.device-timeout=5s 0 2  # lab8" >> /etc/fstab
findmnt --verify --tab-file /etc/fstab 2>&1 | tail -2 || true
systemctl daemon-reload 2>/dev/null || true
mount -a && findmnt /mnt/lab8

echo "== Görev 5: LVM oluştur, genişlet, anlık görüntü"
pvcreate -q "${DISK1}p2" "$DISK2"
vgcreate -q vg_lab8 "${DISK1}p2" "$DISK2"
lvcreate -q -y -n arsiv -L 1G vg_lab8
mkfs.xfs -q /dev/vg_lab8/arsiv
mkdir -p /srv/lab8/arsiv && mount /dev/vg_lab8/arsiv /srv/lab8/arsiv
echo onemli > /srv/lab8/arsiv/kayit.txt
pvcreate -q "$DISK3" && vgextend -q vg_lab8 "$DISK3"
lvextend -q -r -L +512M /dev/vg_lab8/arsiv
df -h /srv/lab8/arsiv
lvcreate -q -s -L 256M -n arsiv_once /dev/vg_lab8/arsiv
rm /srv/lab8/arsiv/kayit.txt
umount /srv/lab8/arsiv
lvconvert -q --merge /dev/vg_lab8/arsiv_once
mount /dev/vg_lab8/arsiv /srv/lab8/arsiv
cat /srv/lab8/arsiv/kayit.txt      # anlık görüntüden geri geldi
vgs vg_lab8; lvs vg_lab8

echo "== Görev 6: swap dosyası"
fallocate -l 256M /var/lib/lab8/swapfile 2>/dev/null || dd if=/dev/zero of=/var/lib/lab8/swapfile bs=1M count=256 status=none
chmod 600 /var/lib/lab8/swapfile
mkswap -q /var/lib/lab8/swapfile
swapon /var/lib/lab8/swapfile && swapon --show
echo "Tamamlandı. Temizlemek için: sudo bash temizle.sh"
