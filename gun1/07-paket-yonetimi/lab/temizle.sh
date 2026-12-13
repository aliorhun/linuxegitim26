#!/bin/bash
# Modül 7 laboratuvarının eklediği depo tanımlarını, sabitlemeyi ve dizini kaldırır.
# Laboratuvarda kurulan tree paketi kaldırılmaz.
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
if command -v apt-get >/dev/null; then
  rm -f /etc/apt/sources.list.d/lab7-riskli.sources /etc/apt/sources.list.d/lab7-offline.sources
  apt-mark unhold curl >/dev/null 2>&1
elif command -v dnf >/dev/null; then
  rm -f /etc/yum.repos.d/lab7-riskli.repo /etc/yum.repos.d/lab7-offline.repo
  dnf versionlock delete curl >/dev/null 2>&1
fi
rm -rf /srv/lab7
echo "Temizlendi."
