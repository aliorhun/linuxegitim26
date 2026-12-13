#!/bin/bash
# Modül 12 laboratuvarı: bilinçli yük ve izlenecek veri üretir.
#   lab12-hesap   bir çekirdeği %100 kullanan süreç          (Görev 2)
#   lab12-bellek  ~300 MB bellek tutan süreç                   (Görev 3)
#   lab12-yazici  sürekli diske yazan süreç                    (Görev 3)
#   lab12-kayit   silinmiş ama açık tutulan ~300 MB dosya      (Görev 4)
#   lab12-servis  127.0.0.1:9123'te dinleyen küçük web servisi (Görev 5)
#   /srv/lab12/loglar  erişim logu (+ döndürülmüş .gz), uygulama logu, journal kayıtları (Görev 6)
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
[ -d /run/lab12 ] && { echo "Laboratuvar zaten çalışıyor: önce temizle.sh"; exit 1; }
PY=$(command -v python3) || { echo "eksik: python3"; exit 1; }

# araçlar
if command -v apt-get >/dev/null; then
  P="sysstat lsof pciutils usbutils psmisc"
  E=$(for p in $P; do dpkg -s "$p" >/dev/null 2>&1 || echo "$p"; done)
  [ -n "$E" ] && { apt-get update -q; DEBIAN_FRONTEND=noninteractive apt-get install -y -q $E; }
elif command -v dnf >/dev/null; then
  P="sysstat lsof pciutils usbutils psmisc"
  E=$(for p in $P; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
  [ -n "$E" ] && dnf install -y -q $E
fi

L=/srv/lab12; T=/var/tmp/lab12
mkdir -p "$L"/{bin,loglar} "$T" /run/lab12

# --- yük üreten küçük programlar (ad = süreç adı: ps/top'ta böyle görünür)
cat > "$L/bin/lab12-hesap" <<'S'
#!/bin/bash
while :; do :; done
S
cat > "$L/bin/lab12-yazici" <<'S'
#!/bin/bash
while :; do
  dd if=/dev/zero of=/var/tmp/lab12/yazici.dat bs=1M count=64 conv=fsync status=none
  rm -f /var/tmp/lab12/yazici.dat
  sleep 1
done
S
cat > "$L/bin/lab12-kayit" <<'S'
#!/bin/bash
# büyük bir log açar, sonra "yer açmak için" siler; ama dosyayı açık tutmaya devam eder
exec 3>>/var/tmp/lab12/kayit.log
dd if=/dev/zero bs=1M count=300 status=none >&3
rm -f /var/tmp/lab12/kayit.log
while sleep 5 3>&-; do echo "$(date '+%F %T') hâlâ yazıyorum" >&3; done
S
cat > "$L/bin/lab12-bellek" <<S
#!$PY
import time
mb = min(300, int(open('/proc/meminfo').read().split()[1]) // 1024 // 10)
blok = bytearray(mb * 1024 * 1024)
for i in range(0, len(blok), 4096):
    blok[i] = 1
while True:
    time.sleep(60)
S
cat > "$L/bin/lab12-servis" <<S
#!$PY
import http.server, functools, logging
logging.basicConfig(filename='/srv/lab12/loglar/servis.log', level=logging.INFO)
logging.info('lab12-servis başladı')
h = functools.partial(http.server.SimpleHTTPRequestHandler, directory='/srv/lab12')
http.server.ThreadingHTTPServer(('127.0.0.1', 9123), h).serve_forever()
S
chmod 755 "$L"/bin/*

for p in lab12-hesap lab12-yazici lab12-kayit lab12-bellek lab12-servis; do
  setsid nohup "$L/bin/$p" >/dev/null 2>&1 < /dev/null &
  echo $! >> /run/lab12/pids
done

# --- loglar: python ile belirlenimli (her seferinde aynı cevaplar)
"$PY" - "$L/loglar" <<'PYEOF'
import random, gzip, sys, os
d = sys.argv[1]; r = random.Random(12)
ipler = ['10.0.0.7']*30 + ['10.0.0.12']*18 + ['192.168.5.40']*12 + ['10.0.3.%d' % i for i in range(1, 41)]
yollar = ['/', '/api/siparis', '/api/urun', '/giris', '/static/app.js', '/api/odeme']
def satirlar(gun, adet, saatler):
    out = []
    for n in range(adet):
        saat = r.choice(saatler); dk = r.randrange(60); sn = r.randrange(60)
        ip = r.choice(ipler); yol = r.choice(yollar)
        kod = r.choices([200, 304, 404, 500, 503], [80, 8, 6, 2, 4])[0]
        if yol == '/api/odeme' and r.random() < 0.35: kod = 503
        boy = 0 if kod == 304 else r.randrange(150, 40000)
        out.append(((saat, dk, sn), '%s - - [%s/Dec/2026:%02d:%02d:%02d +0300] "GET %s HTTP/1.1" %d %d "-" "curl/8.5.0"'
                    % (ip, gun, saat, dk, sn, yol, kod, boy)))
    return [s for _, s in sorted(out)]
saatler = [8]*2 + [9]*4 + [10]*9 + [11]*5 + [12]*3 + [13]*2
open(os.path.join(d, 'access.log'), 'w').write('\n'.join(satirlar(13, 4000, saatler)) + '\n')
with gzip.open(os.path.join(d, 'access.log.1.gz'), 'wt') as f:
    f.write('\n'.join(satirlar(12, 3000, saatler)) + '\n')
app = []
for dk in range(0, 60):
    for s in range(0, 60, 15):
        sev = 'INFO'
        if dk == 42 and s < 60: sev = 'ERROR'
        elif r.random() < 0.03: sev = r.choice(['WARN', 'ERROR'])
        msg = 'veritabanı bağlantısı zaman aşımı' if sev == 'ERROR' else 'istek işlendi'
        app.append('2026-12-13T10:%02d:%02d %s %s' % (dk, s, sev, msg))
        if dk == 42:
            for k in range(30):
                app.append('2026-12-13T10:42:%02d ERROR veritabanı bağlantısı zaman aşımı' % (s + k % 15))
open(os.path.join(d, 'app.log'), 'w').write('\n'.join(app) + '\n')
PYEOF

# journal'a kayıt (journald/syslog yoksa sessizce geç)
for i in $(seq 1 25); do logger -t lab12-uygulama -p user.err "veritabanı bağlantısı zaman aşımı ($i)" 2>/dev/null || true; done
for i in $(seq 1 10); do logger -t lab12-uygulama -p user.warning "kuyruk uzunluğu yüksek ($i)" 2>/dev/null || true; done
logger -t lab12-uygulama -p user.info "lab12 laboratuvarı hazırlandı" 2>/dev/null || true

sleep 2
cat <<MSG
Laboratuvar hazır. Çalışan yük süreçleri: $(tr '\n' ' ' < /run/lab12/pids)
Veri: /srv/lab12/loglar (access.log, access.log.1.gz, app.log)  ·  journalctl -t lab12-uygulama
Bu süreçler sistemi bilerek yorar. Bitince MUTLAKA: sudo bash temizle.sh
MSG
