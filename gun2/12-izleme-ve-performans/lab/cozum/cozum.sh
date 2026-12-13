#!/bin/bash
# Modül 12 laboratuvarının örnek çözümü (eğitmen ve kontrol için). Önce hazirla.sh çalışmış olmalı.
# Görev 4'te silinmiş dosyayı boşaltarak alanı geri kazanır; diğer adımlar yalnızca okur.
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın"; exit 1; }
[ -d /run/lab12 ] || { echo "önce hazirla.sh"; exit 1; }
LOG=/srv/lab12/loglar
var() { command -v "$1" >/dev/null; }

echo "== Görev 1: envanter"
lscpu | grep -E '^(Model name|CPU\(s\)|Thread|Socket|Hypervisor vendor|Virtualization)' || true
echo "çekirdek sayısı (/proc): $(grep -c ^processor /proc/cpuinfo)"
var lspci && { lspci | head -5; lspci -k 2>/dev/null | grep -A2 -iE 'ethernet|network' | head -3; } || echo "(lspci yok ya da PCI veri yolu görünmüyor)"
var lsusb && { lsusb -t 2>/dev/null | head -4 || true; }
lsblk -d -o NAME,SIZE,ROTA,TYPE,MODEL 2>/dev/null | head -5
dmidecode -t system 2>/dev/null | grep -E 'Manufacturer|Product Name' || echo "(dmidecode verisi yok)"

echo "== Görev 2: yük ve CPU"
echo "uptime: $(cut -d' ' -f1-3 /proc/loadavg) · nproc: $(nproc)"
vmstat -w 1 3
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -4
[ -r /proc/pressure/cpu ] && echo "PSI cpu: $(head -1 /proc/pressure/cpu)"
var pidstat && pidstat -u 1 1 | grep -E 'lab12|Average' | head -4

echo "== Görev 3: bellek ve disk G/Ç"
free -h
echo "en çok RSS:"; ps -eo pid,comm,rss --sort=-rss | head -3
grep -E 'VmRSS' "/proc/$(pgrep -o -f lab12-bellek)/status"
var iostat && iostat -dxz 1 2 | awk '/^Device/{n++} n==2 && NF' | awk '{printf "%-8s %8s %10s %8s %7s %6s\n", $1, $8, $9, $12, $(NF-1), $NF}'
var pidstat && pidstat -d 1 2 | grep -E 'dd|lab12' | tail -3
echo "yazıcının alt süreci:"; ps -o pid,ppid,comm,args --ppid "$(pgrep -o -f lab12-yazici)" 2>/dev/null | head -3

echo "== Görev 4: df ile du anlaşamıyor"
once=$(df --output=used -BM /var/tmp | tail -1)
df -h /var/tmp | tail -1
du -sh /var/tmp/lab12 2>/dev/null
lsof +L1 2>/dev/null | grep -E 'COMMAND|lab12' | head -3
P=$(pgrep -o -f lab12-kayit)
FD=$(find "/proc/$P/fd" -lname '*kayit.log (deleted)' -printf '%f\n' | head -1)
echo "süreç $P, fd $FD → boşaltılıyor"
: > "/proc/$P/fd/$FD"
sleep 1
lsof +L1 2>/dev/null | grep lab12 | awk '{print $1, $2, $4, $7, $NF}' || true
echo "kullanılan alan: önce $once, sonra $(df --output=used -BM /var/tmp | tail -1)"

echo "== Görev 5: lsof"
lsof -nP -i :9123
ss -ltnp | grep 9123
lsof -p "$(pgrep -o -f lab12-servis)" 2>/dev/null | awk '$4 ~ /^[0-9]+[rwu]$/ {print $4, $5, $NF}' | head -5
curl -s --noproxy '*' -o /dev/null -w 'servis yanıtı: %{http_code}\n' http://127.0.0.1:9123/ 2>/dev/null || true

echo "== Görev 6: log analizi"
cd "$LOG" || exit 1
echo "-- en çok istek yapan 3 IP:"; awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -3
echo "-- durum kodları:"; awk '{print $9}' access.log | sort | uniq -c | sort -rn
echo "-- en çok 5xx veren adres:"; awk '$9 ~ /^5/ {print $7}' access.log | sort | uniq -c | sort -rn | head -1
echo "-- en yoğun saat:"; awk '{print substr($4,14,2)}' access.log | sort | uniq -c | sort -rn | head -1
echo "-- 10:00–10:30 arası istek:"; awk '$4 >= "[13/Dec/2026:10:00" && $4 < "[13/Dec/2026:10:30"' access.log | wc -l
echo "-- toplam trafik:"; awk '{s+=$10} END {printf "%.1f MB\n", s/1048576}' access.log
echo "-- iki gün, 404 en çok:"; zcat -f access.log* | awk '$9==404 {print $7}' | sort | uniq -c | sort -rn | head -1
echo "-- app.log: hata patlaması hangi dakikada?"; grep ' ERROR ' app.log | cut -c1-16 | uniq -c | sort -rn | head -1
echo "-- journal (lab12-uygulama, err):"
if journalctl -t lab12-uygulama -n 1 --no-pager >/dev/null 2>&1 && [ -n "$(journalctl -t lab12-uygulama -o cat -q 2>/dev/null)" ]; then
  journalctl -t lab12-uygulama -p err -o cat -q | wc -l
  journalctl -t lab12-uygulama -p err -o cat -q | sed 's/ ([0-9]*)$//' | sort | uniq -c
else
  echo "(journal kaydı yok: journald çalışmıyor olabilir)"
fi
