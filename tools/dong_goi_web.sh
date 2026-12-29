# dong_goi_web.sh: tao ban web trong server/web va dist/Salient-may-chu.tar.gz de dua len VPS. NHANH=1: chi de thu
# Can tools/godot/web_nothreads_release.zip (lay tu bo export templates chinh thuc cua Godot 4.8)
D="$(cd "$(dirname "$0")/.." && pwd)"; W="$(cygpath -m "$D")"; G="$D/tools/godot/Godot_v4.8-stable_win64"; Z="$W/tools/godot/web_nothreads_release.zip"
[ -f "$Z" ] || { echo "Thieu $Z"; exit 1; }
bash "$D/tools/check.sh" | grep -q SACH || { echo "Ma con loi, khong dong goi"; exit 1; }
mkdir -p "$D/server/web" "$D/dist"
timeout 50 "${G}_console.exe" --headless --path "$W/project" -s "$W/tools/goi.gd" -- "$W/server/web/game.pck" khong-sach 2>&1 | grep -i "^pck\|loi"
timeout 50 "${G}_console.exe" --headless --path "$W/project" -s "$W/tools/goi.gd" -- "$W/server/web/sach.pck" sach 2>&1 | grep -i "^pck\|loi"
PYTHONUTF8=1 python "$W/tools/goi_web.py" "$Z" "$W/dist"
