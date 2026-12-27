# dong_goi.sh: tao dist/Salient/Salient.exe + zip de gui ban be, kem Salient.pck va ban.json cho tu cap nhat
D="$(cd "$(dirname "$0")/.." && pwd)"; W="$(cygpath -m "$D")"; G="$D/tools/godot/Godot_v4.8-stable_win64"; mkdir -p "$D/dist"
bash "$D/tools/check.sh" | tee /dev/stderr | grep -q SACH || { echo "Ma con loi, khong dong goi"; exit 1; }
timeout 50 "${G}_console.exe" --headless --path "$W/project" -s "$W/tools/goi.gd" -- "$W/dist/game.pck" 2>&1 | grep -i "pck\|loi\|error"
PYTHONUTF8=1 python "$W/tools/goi_exe.py" "$W/tools/godot/Godot_v4.8-stable_win64.exe" "$W/dist/game.pck" "$W/dist"
rm -f "$D/dist/game.pck"
