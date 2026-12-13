#!/bin/bash
# Modül 9 laboratuvarının oluşturduğu ad alanını, servisleri, kullanıcıyı ve dosyaları kaldırır.
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
for f in /run/lab9/*.pid; do [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null; done
if ip netns list 2>/dev/null | grep -qw lab9; then
  for p in $(ip netns pids lab9 2>/dev/null); do kill "$p" 2>/dev/null; done
  sleep 1
  ip netns del lab9
fi
ip link del lab9-h 2>/dev/null
id lab9 >/dev/null 2>&1 && userdel -r lab9 2>/dev/null
rm -rf /etc/lab9 /srv/lab9 /run/lab9
echo "Temizlendi. (Kendi ~/.ssh/config dosyanıza eklediğiniz 'Host lab9' bloğunu elle silebilirsiniz.)"
