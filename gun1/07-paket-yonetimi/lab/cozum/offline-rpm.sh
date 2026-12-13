#!/bin/bash
# Bir paketi tüm bağımlılıklarıyla indirip yerel bir dnf deposu üretir.
# Kullanım: bash offline-rpm.sh PAKET HEDEF_DIZIN
# Hedef sunucuyla AYNI dağıtım ve küçük sürümde çalıştırın.
set -euo pipefail
PAKET=${1:?paket adı}; HEDEF=${2:?hedef dizin}
command -v createrepo_c >/dev/null || dnf install -y createrepo_c
dnf download --help >/dev/null 2>&1 || dnf install -y dnf-plugins-core
mkdir -p "$HEDEF"
dnf download --resolve --alldeps --destdir "$HEDEF" "$PAKET"
createrepo_c "$HEDEF"
( cd "$HEDEF" && sha256sum ./*.rpm > SHA256SUMS )
echo "$(ls "$HEDEF"/*.rpm | wc -l) paket indirildi: $HEDEF"
cat <<REPO
--- hedefte /etc/yum.repos.d/lab7-offline.repo ---
[lab7-offline]
name=Lab7 cevrimdisi depo
baseurl=file://$HEDEF
enabled=1
gpgcheck=1
--- doğrula ve kur ---
cd $HEDEF && sha256sum -c --quiet SHA256SUMS && dnf --disablerepo='*' --enablerepo=lab7-offline install $PAKET
REPO
