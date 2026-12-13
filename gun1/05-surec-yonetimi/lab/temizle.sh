#!/bin/bash
# Modül 5 laboratuvarının başlattığı süreçleri sonlandırır ve geçici dizini siler.
D=/tmp/lab5
[ -d "$D" ] || { echo "Temizlenecek bir şey yok."; exit 0; }
for f in "$D"/*.pid; do
  [ -e "$f" ] && kill "$(cat "$f")" 2>/dev/null
done
rm -rf "$D"
echo "Temizlendi."
