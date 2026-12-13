#!/bin/bash
# Modül 10 laboratuvarını kaldırır. Kurulan paketleri ve güvenlik duvarı kurallarını kaldırmaz:
# ne yapılacağını ekrana yazar. YALNIZCA test sanal makinesinde: sudo bash temizle.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
OGR=$(cat /etc/lab10/ogrenci-dizini 2>/dev/null || true)
PAKET=$(cat /etc/lab10/kurulan-paketler 2>/dev/null || true)

rm -f /etc/nginx/conf.d/lab10.conf /etc/nginx/lab10.htpasswd
if command -v semanage >/dev/null && semanage fcontext -l -C 2>/dev/null | grep -q '/srv/lab10'; then
  semanage fcontext -d '/srv/lab10(/.*)?' 2>/dev/null || true
fi
rm -rf /srv/lab10 /etc/lab10
[ -n "$OGR" ] && [ -d "$OGR" ] && rm -rf "$OGR"
sed -i '/# lab10$/d' /etc/hosts

if nginx -t 2>/dev/null; then
  if [ -d /run/systemd/system ]; then systemctl reload nginx 2>/dev/null || true
  else nginx -s reload 2>/dev/null || true; fi
fi

echo "Laboratuvar kaldırıldı."
[ -n "$PAKET" ] && echo "hazirla.sh şu paketleri kurmuştu (isterseniz kaldırın): $PAKET"
cat <<'MSG'
Görev 1'de eklediğiniz güvenlik duvarı kuralını kendiniz kaldırın:
  Ubuntu:  ufw status numbered  →  ufw delete <no>   (8443/tcp kuralı)
  RHEL:    firewall-cmd --permanent --remove-port=8443/tcp && firewall-cmd --reload
SSH iznini KALDIRMAYIN.
MSG
