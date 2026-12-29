#!/bin/sh
# Cai may chu Salient. Dung: sudo sh cai_dat.sh 20123   (cong ben TRONG VPS). Chay lai de doi cong hoac cap nhat tay.
# Co systemd thi thanh dich vu tu chay; khong co (container) thi chay nen. May chu tu len ban moi tu GitHub, TU_CAP_NHAT=0 de tat.
set -e
CONG="${1:-8080}"; case "$CONG" in *[!0-9]*|'') echo "Cong phai la so"; exit 1;; esac
[ "$(id -u)" = 0 ] || { echo "Hay chay bang sudo"; exit 1; }
N="$(command -v node || true)"; [ -n "$N" ] || { echo "Chua co Node.js 18 tro len"; exit 1; }
[ "$("$N" -p 'parseInt(process.versions.node)')" -ge 18 ] || { echo "Can Node.js 18 tro len, dang co $("$N" -v)"; exit 1; }
D=/opt/salient; cd "$(dirname "$0")"; [ -f web/index.html ] || { echo "Thieu thu muc web"; exit 1; }
V="$(cat phien-ban 2>/dev/null || true)"; [ -n "$V" ] || { echo "Thieu tep phien-ban"; exit 1; }
id salient >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin salient
mkdir -p "$D/ban/$V/web"; cp may_chu.js "$D/ban/$V/"; cp web/* "$D/ban/$V/web/"; cp chay.js "$D/"; echo "$V" > "$D/hien-tai"; chown -R salient: "$D"; chmod -R u+rwX,a+rX "$D"
if [ -d /run/systemd/system ]; then
systemctl disable --now viendongbang >/dev/null 2>&1 || true # ten cu cua game, tranh giu cong
cat > /etc/systemd/system/salient.service <<U
[Unit]
Description=Salient
After=network-online.target
Wants=network-online.target
[Service]
User=salient
Environment=CONG=$CONG
Environment=SAU_PROXY=${SAU_PROXY:-0}
Environment=DIA_CHI=${DIA_CHI:-0.0.0.0}
Environment=TU_CAP_NHAT=${TU_CAP_NHAT:-1}
ExecStart=$N $D/chay.js
Restart=always
RestartSec=2
MemoryMax=1G
NoNewPrivileges=true
ProtectSystem=strict
ReadWritePaths=$D
ProtectHome=true
PrivateTmp=true
[Install]
WantedBy=multi-user.target
U
systemctl daemon-reload; systemctl enable salient >/dev/null 2>&1; systemctl restart salient
else
[ -f "$D/pid" ] && kill "$(cat "$D/pid")" 2>/dev/null && sleep 1 || true
printf '#!/bin/sh\ncd %s\nexport CONG=%s SAU_PROXY=%s DIA_CHI=%s TU_CAP_NHAT=%s\n[ "$(id -u)" = 0 ] && exec setpriv --reuid=salient --regid=salient --clear-groups %s chay.js\nexec %s chay.js\n' "$D" "$CONG" "${SAU_PROXY:-0}" "${DIA_CHI:-0.0.0.0}" "${TU_CAP_NHAT:-1}" "$N" "$N" > "$D/mo.sh"
setsid sh "$D/mo.sh" >> /var/log/salient.log 2>&1 < /dev/null & echo $! > "$D/pid"
echo "Khong co systemd: dang chay nen, nhat ky o /var/log/salient.log. VPS khoi dong lai thi chay: setsid sh $D/mo.sh &"
fi
sleep 3; curl -fsS "http://127.0.0.1:$CONG/tinh-trang" && echo " Xong."
