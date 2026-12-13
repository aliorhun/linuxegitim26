#!/bin/bash
# Modül 10 laboratuvarının örnek çözümü (eğitmen ve kontrol için). Önce hazirla.sh çalışmış olmalı.
# Root olarak çalıştırılır. Güvenlik duvarı adımı yalnızca LAB10_FW=1 verilirse uygulanır:
#   sudo LAB10_FW=1 bash cozum.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
[ -e /etc/lab10/ogrenci-dizini ] || { echo "önce hazirla.sh"; exit 1; }
BURASI=$(cd "$(dirname "$0")" && pwd)
OGR=$(cat /etc/lab10/ogrenci-dizini); NGUSER=$(cat /etc/lab10/nginx-kullanicisi)
C(){ curl -s --noproxy '*' --cacert "$OGR/ca.crt" "$@"; }
kod(){ C -o /dev/null -w '%{http_code}' "$@"; }
yenile(){ nginx -t 2>&1 | tail -1
  if [ -d /run/systemd/system ]; then systemctl reload nginx; else nginx -s reload; fi; sleep 1; }

echo "== Görev 1: güvenlik duvarı (önce SSH!)"
if command -v ufw >/dev/null; then
  KOMUT="ufw allow OpenSSH && ufw allow 8443/tcp && ufw --force enable && ufw status verbose && nft list ruleset | grep -n 8443"
elif command -v firewall-cmd >/dev/null; then
  KOMUT="firewall-cmd --add-port=8443/tcp && firewall-cmd --runtime-to-permanent && firewall-cmd --list-all && nft list table inet firewalld | grep -n 8443"
else
  KOMUT="echo 'ufw ya da firewalld yok'"
fi
echo "   $KOMUT"
if [ "${LAB10_FW:-0}" = 1 ]; then bash -c "$KOMUT"; else echo "   (uygulanmadı: LAB10_FW=1 ile çalıştırın)"; fi

echo "== Görev 2: site açılıyor mu? Zorunlu erişim denetimi"
echo "   ana sayfa: $(kod https://lab10.local:8443/)"
if command -v getenforce >/dev/null && [ "$(getenforce)" = Enforcing ]; then
  ls -Zd /srv/lab10/site
  ausearch -m AVC -ts recent -c nginx 2>/dev/null | tail -2
  semanage fcontext -a -t httpd_sys_content_t '/srv/lab10(/.*)?'
  restorecon -Rv /srv/lab10 | tail -2
  echo "   düzeltmeden sonra: $(kod https://lab10.local:8443/)"
elif command -v aa-status >/dev/null && aa-status --enabled 2>/dev/null; then
  aa-status 2>/dev/null | grep -E 'profiles are (loaded|in enforce)'
  P=$(pgrep -o -x nginx); echo "   nginx ana süreci ($P): $(cat /proc/$P/attr/current 2>/dev/null)"
  echo "   → nginx için profil yok: unconfined. Ubuntu'da AppArmor profili isteğe bağlıdır (apparmor-profiles-extra)."
else
  echo "   SELinux ve AppArmor etkin değil (container ya da kapatılmış sistem)"
fi

echo "== Görev 3: TLS ve HTTP sıkılaştırma"
echo "-- önce:"; curl -sI --noproxy '*' http://lab10.local:8008/ | grep -iE '^(HTTP|server)'
C -sI https://lab10.local:8443/ | grep -iE '^(server|strict)'
cp /etc/nginx/conf.d/lab10.conf /etc/lab10/lab10.conf.ilk
cp "$BURASI/lab10-sikilastirilmis.conf" /etc/nginx/conf.d/lab10.conf
yenile
echo "-- sonra:"; curl -sI --noproxy '*' http://lab10.local:8008/ | grep -iE '^(HTTP|server|location)'
C -sI https://lab10.local:8443/ | grep -iE '^(server|strict)'
echo | openssl s_client -connect 127.0.0.1:8443 -servername lab10.local -CAfile "$OGR/ca.crt" -brief 2>&1 | grep -E 'Protocol|Verification'
# istemcinin kendisi de TLS 1.1'i reddeder; sunucuyu sınamak için istemcide güvenlik seviyesini düşür
T11=$(echo | openssl s_client -connect 127.0.0.1:8443 -servername lab10.local -tls1_1 -cipher 'DEFAULT@SECLEVEL=0' 2>&1 || true)
echo "$T11" | grep -m1 -iE 'alert|error|no protocols' | cut -c1-120
echo "$T11" | grep -qE 'Cipher is \(NONE\)|alert protocol version|no protocols' && echo "   TLS 1.1 reddedildi" || echo "   UYARI: TLS 1.1 kabul edildi"
openssl x509 -in /etc/lab10/pki/sunucu.crt -noout -subject -issuer -enddate -ext subjectAltName

echo "== Görev 4: basic auth"
echo "   parola dosyası yokken, parolasız: $(kod https://lab10.local:8443/yonetim/)"
echo "   parola dosyası yokken, parolayla: $(kod -u ayse:deneme https://lab10.local:8443/yonetim/)   (403: dosya açılamadı → error.log)"
htpasswd -c -B -b /etc/nginx/lab10.htpasswd ayse 'Lab10-Parola!' 2>&1
chown root:"$NGUSER" /etc/nginx/lab10.htpasswd && chmod 640 /etc/nginx/lab10.htpasswd
ls -l /etc/nginx/lab10.htpasswd; cut -c1-12 /etc/nginx/lab10.htpasswd
echo "   parolasız: $(kod https://lab10.local:8443/yonetim/)"
echo "   yanlış parola: $(kod -u ayse:yanlis https://lab10.local:8443/yonetim/)"
echo "   doğru parola: $(kod -u 'ayse:Lab10-Parola!' https://lab10.local:8443/yonetim/)"
tail -2 /var/log/nginx/error.log 2>/dev/null | cut -c1-140

echo "== Görev 5: mTLS"
openssl x509 -in "$OGR/istemci.crt" -noout -subject -ext extendedKeyUsage
echo "   sertifikasız: $(kod https://lab10.local:8443/mtls/)"
echo "   sertifikayla: $(kod --cert "$OGR/istemci.crt" --key "$OGR/istemci.key" https://lab10.local:8443/mtls/)"
C --cert "$OGR/istemci.crt" --key "$OGR/istemci.key" https://lab10.local:8443/mtls/

echo "== Görev 6: hızlı denetim"
echo "-- dinleyen portlar:"; ss -tlnp | awk 'NR==1||/nginx|sshd/' | cut -c1-110
echo "-- SUID dosyalar ($(find / -xdev -perm /6000 -type f 2>/dev/null | wc -l) adet), ilk 5:"
find / -xdev -perm /6000 -type f 2>/dev/null | sort | head -5
if command -v sshd >/dev/null; then echo "-- sshd geçerli değerler:"; sshd -T 2>/dev/null | grep -E '^(permitrootlogin|passwordauthentication|x11forwarding|maxauthtries) ' || echo "   (sshd -T çalışmadı)"; fi
[ -d /run/systemd/system ] && systemd-analyze security nginx --no-pager 2>/dev/null | tail -1
openssl x509 -in /etc/lab10/pki/sunucu.crt -noout -checkend 604800 && echo "   sunucu sertifikası 7 günden uzun geçerli"
command -v lynis >/dev/null && lynis audit system --quick --no-colors 2>/dev/null | grep -m1 'Hardening index' || echo "   (lynis kurulu değil: apt/dnf install lynis)"
