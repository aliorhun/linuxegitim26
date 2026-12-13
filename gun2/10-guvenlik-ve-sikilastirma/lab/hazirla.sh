#!/bin/bash
# Modül 10 laboratuvarı: bir laboratuvar CA'sı, sunucu ve istemci sertifikası üretir; nginx'e
# 8008 (HTTP) ve 8443 (HTTPS) portlarında, bilerek eksik sıkılaştırılmış bir site kurar:
#   /         herkese açık          /yonetim/  basic auth (parola dosyası henüz yok)
#   /mtls/    istemci sertifikası ister
# İçerik /srv/lab10 altındadır: RHEL ailesinde SELinux bu yüzden 403 verir (Görev 2).
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
[ -e /etc/nginx/conf.d/lab10.conf ] && { echo "Laboratuvar zaten hazır: önce temizle.sh"; exit 1; }

# paketler: nginx, openssl, curl, htpasswd
if command -v apt-get >/dev/null; then
  PAKETLER="nginx openssl curl apache2-utils"
  EKSIK=$(for p in $PAKETLER; do dpkg -s "$p" >/dev/null 2>&1 || echo "$p"; done)
  [ -n "$EKSIK" ] && { apt-get update -q; DEBIAN_FRONTEND=noninteractive apt-get install -y -q $EKSIK; }
elif command -v dnf >/dev/null; then
  PAKETLER="nginx openssl curl httpd-tools policycoreutils-python-utils"
  EKSIK=$(for p in $PAKETLER; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
  [ -n "$EKSIK" ] && dnf install -y -q $EKSIK
else
  echo "apt-get ya da dnf bulunamadı"; exit 1
fi
mkdir -p /etc/lab10
echo "${EKSIK:-}" > /etc/lab10/kurulan-paketler

# nginx işçi kullanıcısı: Debian ailesinde www-data, RHEL ailesinde nginx
NGUSER=$(id -u www-data >/dev/null 2>&1 && echo www-data || echo nginx)
echo "$NGUSER" > /etc/lab10/nginx-kullanicisi

# öğrencinin dosyaları: sudo'yu çağıran kullanıcının evinde ~/lab10
HEDEF_KUL=${SUDO_USER:-root}
EV=$(getent passwd "$HEDEF_KUL" | cut -d: -f6)
OGR="$EV/lab10"; mkdir -p "$OGR"
echo "$OGR" > /etc/lab10/ogrenci-dizini

# PKI: laboratuvar CA'sı → sunucu sertifikası (SAN) + istemci sertifikası (clientAuth)
PKI=/etc/lab10/pki; mkdir -p "$PKI"; cd "$PKI"
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
  -keyout ca.key -out ca.crt -subj "/CN=Lab10 Egitim CA" \
  -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" 2>/dev/null
openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
  -keyout sunucu.key -out sunucu.csr -subj "/CN=lab10.local" 2>/dev/null
openssl x509 -req -in sunucu.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 30 -out sunucu.crt \
  -extfile <(printf "subjectAltName=DNS:lab10.local,IP:127.0.0.1\nextendedKeyUsage=serverAuth\n") 2>/dev/null
openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
  -keyout istemci.key -out istemci.csr -subj "/CN=ayse/O=Lab10" 2>/dev/null
openssl x509 -req -in istemci.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 30 -out istemci.crt \
  -extfile <(printf "extendedKeyUsage=clientAuth\n") 2>/dev/null
cat sunucu.crt ca.crt > fullchain.pem      # laboratuvarda zincir: sunucu + CA
chmod 600 ca.key sunucu.key istemci.key
rm -f ./*.csr
cp ca.crt istemci.crt istemci.key "$OGR/"
chown -R "$HEDEF_KUL": "$OGR"; chmod 600 "$OGR/istemci.key"

# içerik
mkdir -p /srv/lab10/site/yonetim /srv/lab10/site/mtls
echo "<h1>lab10: herkese açık sayfa</h1>" > /srv/lab10/site/index.html
echo "<h1>lab10: yönetim paneli (basic auth)</h1>" > /srv/lab10/site/yonetim/index.html
echo "<h1>lab10: mTLS ile korunan alan</h1>" > /srv/lab10/site/mtls/index.html
chmod -R a+rX /srv/lab10

# bilerek eksik sıkılaştırılmış nginx yapılandırması
cat > /etc/nginx/conf.d/lab10.conf <<'CFG'
# Modül 10 laboratuvarı: bilerek EKSİK sıkılaştırılmış site. Görevlerde düzelteceksiniz.
server {
    listen 8008;
    server_name lab10.local;
    root /srv/lab10/site;          # HTTP de içerik veriyor: yönlendirme yok
}
server {
    listen 8443 ssl;
    server_name lab10.local;
    ssl_certificate     /etc/lab10/pki/fullchain.pem;
    ssl_certificate_key /etc/lab10/pki/sunucu.key;
    ssl_client_certificate /etc/lab10/pki/ca.crt;
    ssl_verify_client optional;
    root /srv/lab10/site;
    # server_tokens açık, HSTS yok, ssl_protocols belirtilmemiş

    location /yonetim/ {
        auth_basic "Lab10 Yonetim";
        auth_basic_user_file /etc/nginx/lab10.htpasswd;   # dosya henüz YOK
    }
    location /mtls/ {
        if ($ssl_client_verify != SUCCESS) { return 403; }
    }
}
CFG

grep -q 'lab10.local' /etc/hosts || echo "127.0.0.1 lab10.local  # lab10" >> /etc/hosts

nginx -t
if [ -d /run/systemd/system ]; then
  systemctl enable -q --now nginx && systemctl reload nginx
else
  nginx -s reload 2>/dev/null || nginx      # systemd olmayan ortamlar (container) için
fi

cat <<MSG

Laboratuvar hazır.
  Site:        http://lab10.local:8008/   https://lab10.local:8443/
  Dosyalarınız: $OGR  (ca.crt, istemci.crt, istemci.key)
  nginx yapılandırması: /etc/nginx/conf.d/lab10.conf
Görevleri slayttan izleyin. Bitince: sudo bash temizle.sh
MSG
