#!/bin/bash
# Bir paketi tüm bağımlılık ağacıyla indirip düz bir yerel apt deposu üretir.
# Kullanım: bash offline-deb.sh PAKET HEDEF_DIZIN
# Hedef sunucuyla AYNI dağıtım, sürüm ve mimaride çalıştırın (en iyisi temiz bir container).
set -euo pipefail
PAKET=${1:?paket adı}; HEDEF=${2:?hedef dizin}
command -v dpkg-scanpackages >/dev/null || apt-get install -y dpkg-dev
mkdir -p "$HEDEF" && cd "$HEDEF"
apt-get update -qq
LISTE=$(apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts \
        --no-breaks --no-replaces --no-enhances "$PAKET" | grep '^\w' | sort -u)
apt-get download $LISTE
dpkg-scanpackages . /dev/null > Packages 2>/dev/null
sha256sum ./*.deb > SHA256SUMS
echo "$(ls ./*.deb | wc -l) paket indirildi: $HEDEF"
cat <<SRC
--- hedefte /etc/apt/sources.list.d/lab7-offline.sources ---
Types: deb
URIs: file://$HEDEF
Suites: ./
Trusted: yes
--- doğrula ve kur ---
cd $HEDEF && sha256sum -c --quiet SHA256SUMS && apt-get update && apt-get install $PAKET
SRC
