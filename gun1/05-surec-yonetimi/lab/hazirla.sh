#!/bin/bash
# Modül 5 laboratuvarı: incelenecek süreçleri başlatır.
# Kullanım: bash hazirla.sh   ·   Temizlik: bash temizle.sh
# Yalnızca test sanal makinesinde çalıştırın.
set -eu
D=/tmp/lab5
mkdir -p "$D"
cd "$D"

# Görev 1: 8080 portunu dinleyen bir web sunucusu
nohup python3 -m http.server 8080 --bind 127.0.0.1 >/dev/null 2>&1 &
echo $! > web.pid

# Görev 2: CPU tüketen bir süreç
nohup sh -c 'while :; do :; done' >/dev/null 2>&1 &
echo $! > cpu.pid

# Görev 3: çocuğunu toplamayan (wait etmeyen) bir ebeveyn -> zombi
nohup python3 -c 'import os, time
if os.fork() == 0:
    os._exit(0)
time.sleep(10**6)' >/dev/null 2>&1 &
echo $! > zombi-ebeveyn.pid

# Görev 4: silinmiş ama açık tutulan 200 MB'lık dosya
dd if=/dev/zero of=buyuk.log bs=1M count=200 status=none
nohup sh -c 'exec 3<buyuk.log; rm -f buyuk.log; exec sleep 1000000' >/dev/null 2>&1 &
echo $! > tutucu.pid

sleep 1
echo "Laboratuvar hazır. Süreçler: $(cat ./*.pid | tr '\n' ' ')"
