#!/bin/bash
# Modül 7 laboratuvarı: denetlenecek riskli (kapalı) bir depo tanımı ve çalışma dizini hazırlar.
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
mkdir -p /srv/lab7

if command -v apt-get >/dev/null; then
  # Kapalı (Enabled: no) ama denetimde yakalanması gereken bir tanım:
  # imza doğrulaması kapalı, HTTP, sahibi belirsiz. .invalid alan adı hiçbir yere gitmez.
  cat > /etc/apt/sources.list.d/lab7-riskli.sources <<'SRC'
# "hızlı çözüm" diye eklenmiş bir depo
Types: deb
URIs: http://repo.ornek.invalid/debian
Suites: stable
Components: main
Trusted: yes
Enabled: no
SRC
  echo "Aile: Debian/Ubuntu · riskli tanım eklendi (kapalı)."
elif command -v dnf >/dev/null; then
  cat > /etc/yum.repos.d/lab7-riskli.repo <<'REPO'
# "hızlı çözüm" diye eklenmiş bir depo
[lab7-riskli]
name=Hizli cozum deposu
baseurl=http://repo.ornek.invalid/el/$releasever/$basearch/
enabled=0
gpgcheck=0
REPO
  echo "Aile: RHEL · riskli tanım eklendi (kapalı)."
else
  echo "apt veya dnf bulunamadı"; exit 1
fi
echo "Çalışma dizini: /srv/lab7 · Görev 2 için riskli depo tanımını bulun."
