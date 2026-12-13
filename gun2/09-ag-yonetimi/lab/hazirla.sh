#!/bin/bash
# Modül 9 laboratuvarı: gerçek ağa dokunmadan, bir ağ ad alanı (network namespace) içinde
# ikinci bir "sunucu" kurar: 10.99.0.2 adresinde web (8080), yalnız yerelde dinleyen
# gizli servis (127.0.0.1:9000) ve SSH (2222). Bu makine 10.99.0.1 adresini alır.
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
SSHD=$(command -v sshd || echo /usr/sbin/sshd)
for k in ip python3 ssh ssh-keygen nc rsync; do
  command -v "$k" >/dev/null || { echo "eksik araç: $k"; exit 1; }
done
[ -x "$SSHD" ] || { echo "eksik: sshd (openssh-server)"; exit 1; }
ip netns list | grep -qw lab9 && { echo "Laboratuvar zaten hazır: önce temizle.sh"; exit 1; }

mkdir -p /etc/lab9/authorized_keys /srv/lab9/web /srv/lab9/gizli /run/lab9 /run/sshd
echo "<h1>lab9 web sunucusu</h1>" > /srv/lab9/web/index.html
echo "gizli servis: buraya yalnizca SSH tuneliyle ulasilir" > /srv/lab9/gizli/index.html

# ağ: veth çifti, bir ucu ad alanında
ip netns add lab9
ip link add lab9-h type veth peer name lab9-n
ip link set lab9-n netns lab9
ip addr add 10.99.0.1/24 dev lab9-h && ip link set lab9-h up
ip netns exec lab9 ip addr add 10.99.0.2/24 dev lab9-n
ip netns exec lab9 ip link set lab9-n up
ip netns exec lab9 ip link set lo up

# laboratuvar kullanıcısı: parolayla girilemez, yalnız anahtarla
id lab9 >/dev/null 2>&1 || useradd -m -s /bin/bash lab9
usermod -p '*' lab9
: > /etc/lab9/authorized_keys/lab9
chmod 755 /etc/lab9/authorized_keys && chmod 644 /etc/lab9/authorized_keys/lab9

ssh-keygen -q -t ed25519 -N '' -f /etc/lab9/ssh_host_ed25519_key
cat > /etc/lab9/sshd_config <<CFG
# Modül 9 laboratuvarı SSH sunucusu (yalnız lab9 ad alanında)
Port 2222
ListenAddress 10.99.0.2
HostKey /etc/lab9/ssh_host_ed25519_key
PidFile /run/lab9/sshd.pid
AuthorizedKeysFile /etc/lab9/authorized_keys/%u
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
UsePAM no
AllowUsers lab9
AllowTcpForwarding yes
X11Forwarding no
Subsystem sftp internal-sftp      # scp ve sftp bunu kullanır (OpenSSH 9.0+)
CFG
"$SSHD" -t -f /etc/lab9/sshd_config

# servisler ad alanının içinde
cd /srv/lab9/web
ip netns exec lab9 setsid python3 -m http.server 8080 --bind 10.99.0.2 >/run/lab9/web.log 2>&1 &
echo $! > /run/lab9/web.pid
cd /srv/lab9/gizli
ip netns exec lab9 setsid python3 -m http.server 9000 --bind 127.0.0.1 >/run/lab9/gizli.log 2>&1 &
echo $! > /run/lab9/gizli.pid
ip netns exec lab9 "$SSHD" -f /etc/lab9/sshd_config
sleep 1

echo "Hazır."
echo "  Bu makine : 10.99.0.1 (arayüz lab9-h)"
echo "  Sunucu    : 10.99.0.2 — web :8080, SSH :2222, gizli servis yalnız 127.0.0.1:9000"
echo "  Sunucunun içine bakmak için: sudo ip netns exec lab9 <komut>   (ör. ss -tlnp)"
echo "  SSH kullanıcısı: lab9 (yalnız anahtarla). Yetki dosyası: /etc/lab9/authorized_keys/lab9"
