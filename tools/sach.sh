# sach.sh "nhin,chon" : quay hinh dong cho sach huong dan vao project/assets/sach (cua so ngoai man hinh, khong tieng)
cd "$(dirname "$0")/testproj"; export SHOTD=${SP:-C:/Users/Admin/AppData/Local/Temp/viendong} AUTO=quay PLAN="$1" CF='{"mode":"net_"}'
timeout ${T:-85} ../godot/Godot_v4.8-stable_win64_console.exe --audio-driver Dummy --path . --position -6000,-6000 --resolution 832x468 --fixed-fps 20 2>&1 | grep "quay \|kho:\|ERROR\|gd:" | grep -v Paged | sort | uniq -c | head -20
cd ../..; python - "$SHOTD" <<'P'
import sys,glob,os
from PIL import Image
for f in glob.glob(sys.argv[1]+'/sach_*.webp'): o='project/assets/sach/'+os.path.basename(f); Image.open(f).save(o,quality=42,method=4); os.remove(f); print(os.path.basename(o),os.path.getsize(o)//1024,'KB')
P
