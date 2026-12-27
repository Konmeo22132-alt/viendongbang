#!/bin/sh
# Cai may chu Salient thanh dich vu tu chay tren Debian/Ubuntu. Dung: sudo sh cai_dat.sh 20123
# So sau cung la cong ben TRONG VPS. Dung lai lan nua de cap nhat ban moi hoac doi cong.
set -e
CONG="${1:-8080}"; case "$CONG" in *[!0-9]*|'') echo "Cong phai la so"; exit 1;; esac
[ "$(id -u)" = 0 ] || { echo "Hay chay bang sudo"; exit 1; }
N="$(command -v node || true)"; [ -n "$N" ] || { echo "Chua co Node.js. Cai bang: apt install nodejs"; exit 1; }
[ "$("$N" -p 'parseInt(process.versions.node)')" -ge 18 ] || { echo "Can Node.js 18 tro len, dang co $("$N" -v)"; exit 1; }
D=/opt/salient; cd "$(dirname "$0")"; [ -f web/index.html ] || { echo "Thieu thu muc web"; exit 1; }
id salient >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin salient
mkdir -p $D/web; cp may_chu.js $D/; cp web/* $D/web/; chown -R root:root $D; chmod -R a+rX $D
systemctl disable --now viendongbang >/dev/null 2>&1 || true # ten cu cua game, tranh giu cong
cat > /etc/systemd/system/salient.service <<U
[Unit]
Description=Salient
After=network.target
[Service]
User=salient
Environment=CONG=$CONG
Environment=SAU_PROXY=${SAU_PROXY:-0}
Environment=DIA_CHI=${DIA_CHI:-0.0.0.0}
ExecStart=$N $D/may_chu.js
Restart=always
RestartSec=2
MemoryMax=1G
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
[Install]
WantedBy=multi-user.target
U
systemctl daemon-reload; systemctl enable salient >/dev/null 2>&1; systemctl restart salient; sleep 1
systemctl is-active salient && echo "Xong. Thu tren VPS: curl http://127.0.0.1:$CONG/tinh-trang"
