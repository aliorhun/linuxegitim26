#!/bin/bash
# Modül 9 laboratuvarının örnek çözümü (eğitmen ve kontrol için). Önce hazirla.sh çalışmış olmalı.
# Root olarak çalıştırılır; SSH adımları için geçici bir anahtar üretir.
set -euo pipefail
NS="ip netns exec lab9"
echo "== Görev 1: bu makinenin kimliği"
ip -br addr; ip route | head -3
getent hosts localhost
command -v resolvectl >/dev/null && resolvectl status 2>/dev/null | grep -m2 -E 'DNS Servers|Current DNS' || true

echo "== Görev 2: laboratuvar ağı ve servisler"
ip route get 10.99.0.2
nc -zv -w 2 10.99.0.2 8080 2>&1 || true
nc -zv -w 2 10.99.0.2 9000 2>&1 || true       # refused: yalnız 127.0.0.1'de
nc -zv -w 2 10.99.0.2 2222 2>&1 || true
$NS ss -tlnp
curl -s --noproxy '*' http://10.99.0.2:8080/

echo "== Görev 3: nc ile istemci-sunucu"
( $NS timeout 3 nc -l 10.99.0.2 7000 > /tmp/lab9-nc.txt & ) ; sleep 1
echo "merhaba sunucu" | nc -w 1 10.99.0.2 7000 || true; sleep 1
echo "sunucunun aldığı: $(cat /tmp/lab9-nc.txt)"; rm -f /tmp/lab9-nc.txt

echo "== Görev 4: anahtar, yetkilendirme, giriş denemeleri"
K=/tmp/lab9_cozum_anahtar; rm -f $K $K.pub /tmp/lab9_known   # her hazirla.sh yeni host anahtarı üretir
ssh-keygen -q -t ed25519 -N '' -C 'lab9-cozum' -f $K
cat $K.pub >> /etc/lab9/authorized_keys/lab9
O="-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/tmp/lab9_known -o BatchMode=yes -p 2222"
ssh $O -i $K lab9@10.99.0.2 'echo "girdim: $(whoami)@$(hostname) $(ip -br addr show lab9-n)"'
ssh $O -o PubkeyAuthentication=no lab9@10.99.0.2 true 2>&1 | tail -1 || true   # parola kapalı
ssh $O -i $K root@10.99.0.2 true 2>&1 | tail -1 || true                         # root kapalı

echo "== Görev 5: yerel tünel ile gizli servise erişim"
ssh $O -i $K -f -N -o ExitOnForwardFailure=yes -L 19000:localhost:9000 lab9@10.99.0.2
sleep 1; curl -s --noproxy '*' http://localhost:19000/
pkill -f 'L 19000:localhost:9000' || true

echo "== Görev 6: rsync ve scp"
mkdir -p /tmp/lab9-kaynak && for i in 1 2 3; do echo "rapor $i" > /tmp/lab9-kaynak/r$i.txt; done
R="ssh $O -i $K"
rsync -avhn -e "$R" /tmp/lab9-kaynak/ lab9@10.99.0.2:yedek/ | tail -4
rsync -avh  -e "$R" /tmp/lab9-kaynak/ lab9@10.99.0.2:yedek/ | tail -2
echo "değişti" >> /tmp/lab9-kaynak/r2.txt
rsync -avh  -e "$R" /tmp/lab9-kaynak/ lab9@10.99.0.2:yedek/ | grep -E '^r[0-9]'   # yalnız r2 gider
scp -P 2222 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/tmp/lab9_known -o BatchMode=yes -i $K /etc/hostname lab9@10.99.0.2:
ls -l /home/lab9/yedek /home/lab9/hostname
rm -rf /tmp/lab9-kaynak /tmp/lab9_known $K $K.pub
echo "Tamamlandı. Temizlemek için: sudo bash temizle.sh"
