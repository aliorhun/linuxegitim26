#!/bin/bash
# Modül 6 laboratuvarı: incelenecek ve servisleştirilecek dosyaları hazırlar.
# YALNIZCA test sanal makinesinde, root olarak çalıştırın: sudo bash hazirla.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "root olarak çalıştırın: sudo bash $0"; exit 1; }
command -v systemctl >/dev/null || { echo "systemd bulunamadı"; exit 1; }
command -v python3 >/dev/null || { echo "python3 gerekli"; exit 1; }
command -v curl >/dev/null || { echo "curl gerekli"; exit 1; }

D=/opt/lab6
mkdir -p "$D/raporcu" /run/lab6 /var/tmp/lab6-yedek

# 1) Servisleştirilecek uygulama: /health -> ok, /coz -> 3 koduyla çıkar
cat > "$D/siparis.py" <<'PY'
#!/usr/bin/env python3
"""Eğitim örneği: küçük bir HTTP API. /health sağlık, /coz bilerek çöker."""
import json, os, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("PORT", "8081"))
STATE = os.environ.get("STATE_DIRECTORY")  # StateDirectory= verilirse dolar

def sayac():
    if not STATE:
        return None
    yol = os.path.join(STATE.split(":")[0], "istek-sayisi")
    n = int(open(yol).read()) + 1 if os.path.exists(yol) else 1
    open(yol, "w").write(str(n))
    return n

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/coz":
            print("bilerek çöküyorum (çıkış kodu 3)", flush=True)
            os._exit(3)
        if self.path == "/health":
            govde = {"durum": "ok", "pid": os.getpid(), "istek": sayac()}
            veri = json.dumps(govde).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(veri)
            return
        self.send_response(404)
        self.end_headers()

    def log_message(self, fmt, *args):
        print("%s %s" % (self.address_string(), fmt % args), flush=True)

print(f"siparis dinliyor: 0.0.0.0:{PORT} uid={os.getuid()}", flush=True)
HTTPServer(("0.0.0.0", PORT), H).serve_forever()
PY

# 2) Zamanlanacak yedek betiği
cat > "$D/yedek.sh" <<'SH'
#!/bin/sh
# Eğitim örneği: küçük bir yedek alır, sonucu journal'a yazar.
set -e
HEDEF=/var/tmp/lab6-yedek
mkdir -p "$HEDEF"
DOSYA="$HEDEF/etc-$(date +%Y%m%d-%H%M%S).tgz"
tar czf "$DOSYA" /etc/hostname /etc/os-release 2>/dev/null
ls -1t "$HEDEF"/etc-*.tgz | tail -n +6 | xargs -r rm -f   # son 5 yedeği tut
echo "yedek tamam: $DOSYA"
SH

# 3) Ağa duyarlı senkron için yardımcılar
cat > "$D/erisim-var-mi" <<'SH'
#!/bin/sh
# 0: merkez erişilebilir · 1-254: erişilemez (ExecCondition için "atla")
# Varsayılan adres bilerek erişilemez bir belgeleme adresidir (192.0.2.0/24).
exec curl -fs -m 3 -o /dev/null "${MERKEZ_URL:-http://192.0.2.10/saglik}"
SH
cat > "$D/gonder" <<'SH'
#!/bin/sh
echo "rapor gönderildi: ${MERKEZ_URL:-http://192.0.2.10/saglik} $(date -Is)"
SH

chmod 644 "$D/siparis.py"
chmod 755 "$D/yedek.sh" "$D/erisim-var-mi" "$D/gonder"

# 4) "Unutulmuş" süreç: nohup ile başlatılmış, servis değil
cd "$D/raporcu"
nohup python3 -m http.server 8082 --bind 127.0.0.1 >> nohup.out 2>&1 &
echo $! > /run/lab6/raporcu.pid
sleep 1

echo "Hazır."
echo "  Uygulama : $D/siparis.py   (elle dene: PORT=8081 python3 $D/siparis.py)"
echo "  Yedek    : $D/yedek.sh"
echo "  Senkron  : $D/erisim-var-mi, $D/gonder"
echo "  Görev 1 için 8082 portunu dinleyen süreci bulun."
