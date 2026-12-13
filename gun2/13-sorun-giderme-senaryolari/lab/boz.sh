#!/bin/bash
# Modül 13 laboratuvarı: senaryoyu BİLEREK bozar.  Kullanım: sudo bash boz.sh <1|2|3|4>
#   1 · disk doldu            (loop diskte, sistemin kendi diskine dokunmaz)
#   2 · servis başlamıyor     (systemd gerekir)
#   3 · SSH bağlanamıyor      (127.0.0.1:2213'te ayrı bir sshd; sistemin sshd'sine dokunmaz)
#   4 · sistem açılmıyor      (fstab'a bozuk satır ekler; ÖNCE ANLIK GÖRÜNTÜ AL)
# Bittiğinde: sudo bash kontrol.sh <N> · hepsini geri almak için: sudo bash temizle.sh
# YALNIZCA test sanal makinesinde, root olarak çalıştırın.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0 <senaryo>"; exit 1; }
S=${1:-}
L=/srv/lab13; R=/run/lab13
mkdir -p "$L" "$R" /var/lib/lab13
PY=$(command -v python3 || true)

senaryo1() {
  [ -f "$R/loop" ] && { echo "Senaryo 1 zaten kurulu"; exit 1; }
  command -v mkfs.ext4 >/dev/null || { echo "eksik: e2fsprogs"; exit 1; }
  truncate -s 300M /var/lib/lab13/veri.img
  mkfs.ext4 -q -F -L lab13veri /var/lib/lab13/veri.img
  LOOP=$(losetup -f --show /var/lib/lab13/veri.img); echo "$LOOP" > "$R/loop"
  mkdir -p "$L/veri"; mount "$LOOP" "$L/veri"
  mkdir -p "$L/veri"/{log,yedek,tmp/.onbellek}
  # uygulama logu: süreç açık tutuyor
  dd if=/dev/zero of="$L/veri/log/app.log" bs=1M count=90 status=none
  for i in 1 2 3; do dd if=/dev/zero of="$L/veri/log/app.log.$i" bs=1M count=20 status=none; done
  dd if=/dev/zero of="$L/veri/yedek/eski-dokum.sql" bs=1M count=40 status=none
  cat > "$L/lab13-uygulama" <<'S'
#!/bin/bash
# app.log'u açık tutar ve "geçici" bir dosyayı silip açık tutmaya devam eder
exec 3>>/srv/lab13/veri/log/app.log
exec 4>/srv/lab13/veri/tmp/gecici.dat
dd if=/dev/zero bs=1M count=40 status=none >&4
rm -f /srv/lab13/veri/tmp/gecici.dat
while sleep 5 3>&- 4>&-; do echo "$(date '+%F %T') istek işlendi" >&3 2>/dev/null; done
S
  chmod 755 "$L/lab13-uygulama"
  setsid nohup "$L/lab13-uygulama" >/dev/null 2>&1 < /dev/null &
  echo $! > "$R/uygulama.pid"
  sleep 2
  # kalan yeri gizli bir önbellek doldursun
  dd if=/dev/zero of="$L/veri/tmp/.onbellek/parca.bin" bs=1M status=none 2>/dev/null || true
  echo "Senaryo 1 hazır: $(df -h --output=pcent,target "$L/veri" | tail -1)"
  echo "Görev: yer aç (veri kaybetmeden), app.log yerinde kalsın. Kontrol: sudo bash kontrol.sh 1"
}

senaryo2() {
  [ -d /run/systemd/system ] || { echo "Senaryo 2 systemd ister (container'da çalışmaz)"; exit 1; }
  [ -n "$PY" ] || { echo "eksik: python3"; exit 1; }
  mkdir -p "$L/web"
  echo "<h1>lab13-web çalışıyor</h1>" > "$L/web/index.html"
  echo "PORT=8813" > "$L/web.conf"
  cat > "$L/lab13-web" <<S
#!$PY
import http.server, functools, sys
port = int(dict(l.strip().split('=', 1) for l in open('/srv/lab13/web.conf') if '=' in l)['PORT'])
h = functools.partial(http.server.SimpleHTTPRequestHandler, directory='/srv/lab13/web')
try:
    http.server.ThreadingHTTPServer(('127.0.0.1', port), h).serve_forever()
except OSError as e:
    print(f'lab13-web: 127.0.0.1:{port} dinlenemedi: {e}', file=sys.stderr); sys.exit(1)
S
  chmod 644 "$L/lab13-web"                                   # hata 1: çalıştırma izni yok
  cat > /etc/systemd/system/lab13-web.service <<'U'
[Unit]
Description=Lab13 web uygulaması
After=network-online.target
Wants=network-online.target

[Service]
User=lab13web
ExecStart=/srv/lab13/lab13-web
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
U
  # hata 2: User=lab13web diye bir hesap yok
  # hata 3: 8813'ü başka bir süreç tutuyor
  cat > "$L/lab13-isgalci" <<S
#!$PY
import socket, time
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', 8813)); s.listen(1)
while True: time.sleep(60)
S
  chmod 755 "$L/lab13-isgalci"
  setsid nohup "$L/lab13-isgalci" >/dev/null 2>&1 < /dev/null &
  echo $! > "$R/isgalci.pid"
  systemctl daemon-reload
  systemctl enable lab13-web.service >/dev/null 2>&1
  systemctl start lab13-web.service 2>/dev/null || true
  echo "Senaryo 2 hazır: systemctl status lab13-web"
  echo "Görev: servisi çalıştır, http://127.0.0.1:<port>/ yanıt versin. Kontrol: sudo bash kontrol.sh 2"
}

senaryo3() {
  SSHD=$(command -v sshd || echo /usr/sbin/sshd); [ -x "$SSHD" ] || { echo "eksik: openssh-server"; exit 1; }
  [ -f "$R/sshd.pid" ] && { echo "Senaryo 3 zaten kurulu"; exit 1; }
  mkdir -p /etc/lab13 /run/sshd
  id lab13-ali >/dev/null 2>&1 || useradd -m -s /usr/sbin/nologin lab13-ali   # hata 1: kabuk nologin
  usermod -p '*' lab13-ali
  OGR=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)/lab13; mkdir -p "$OGR"
  rm -f "$OGR/ali_anahtar" "$OGR/ali_anahtar.pub"
  ssh-keygen -q -t ed25519 -N '' -C lab13-ali -f "$OGR/ali_anahtar"
  chown -R "${SUDO_USER:-root}": "$OGR"; echo "$OGR" > "$R/ogrenci"
  H=/home/lab13-ali; install -d -m 700 -o lab13-ali -g lab13-ali "$H/.ssh"
  install -m 666 -o lab13-ali -g lab13-ali "$OGR/ali_anahtar.pub" "$H/.ssh/authorized_keys"  # hata 2: izin
  ssh-keygen -q -t ed25519 -N '' -f /etc/lab13/ssh_host_ed25519_key <<<y >/dev/null 2>&1 || true
  cat > /etc/lab13/sshd_config <<'C'
# Modül 13 laboratuvarı · ayrı sshd (127.0.0.1:2213)
Port 2213
ListenAddress 127.0.0.1
HostKey /etc/lab13/ssh_host_ed25519_key
PidFile /run/lab13/sshd.pid
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM no
StrictModes yes
AllowUsers lab13-ayse
LogLevel VERBOSE
C
  # hata 3: AllowUsers'ta lab13-ali yok
  "$SSHD" -f /etc/lab13/sshd_config -E /var/log/lab13-sshd.log
  sleep 1
  echo "Senaryo 3 hazır. Deneyin:"
  echo "  ssh -i $OGR/ali_anahtar -p 2213 lab13-ali@127.0.0.1"
  echo "Sunucu logu: /var/log/lab13-sshd.log · yapılandırma: /etc/lab13/sshd_config"
  echo "Kontrol: sudo bash kontrol.sh 3"
}

senaryo4() {
  if [ "${2:-}" != "--anlik-goruntu-aldim" ]; then
    echo "Bu senaryo yeniden başlatmada sistemi EMERGENCY MODE'a düşürür."
    echo "Önce sanal makinenin anlık görüntüsünü alın, konsol erişiminizi doğrulayın, sonra:"
    echo "  sudo bash $0 4 --anlik-goruntu-aldim"
    exit 1
  fi
  grep -q '# lab13$' /etc/fstab && { echo "Senaryo 4 zaten kurulu"; exit 1; }
  cp -a /etc/fstab /etc/fstab.lab13-yedek
  mkdir -p "$L/arsiv"
  echo "UUID=0000aaaa-13ab-4c13-8d13-000000000013  /srv/lab13/arsiv  ext4  defaults  0 2  # lab13" >> /etc/fstab
  systemctl daemon-reload 2>/dev/null || true
  echo "Senaryo 4 hazır. /etc/fstab'a var olmayan bir diski bağlayan satır eklendi (yedek: /etc/fstab.lab13-yedek)."
  echo "Şimdi deneyin: findmnt --verify   (hatayı yeniden başlatmadan önce yakalar)"
  echo "Sonra yeniden başlatın ve konsoldan kurtarın. Kontrol: sudo bash kontrol.sh 4"
}

case "$S" in
  1) senaryo1 ;;
  2) senaryo2 ;;
  3) senaryo3 ;;
  4) senaryo4 "$@" ;;
  *) echo "Kullanım: sudo bash $0 <1|2|3|4>"; exit 2 ;;
esac
