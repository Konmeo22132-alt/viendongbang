# shot.sh ten "x,z,co[,khung no]" -> chup canh thu (khong tieng, ngoai man hinh)
cd "$(dirname "$0")/testproj"; S=C:/Users/Admin/AppData/Local/Temp/claude/s/379820487021/scratchpad
SHOT=$S/$1.png VIEW=$2 timeout ${T:-55} ../godot/Godot_v4.8-stable_win64_console.exe --audio-driver Dummy --position -6000,-6000 --path . res://${SC:-look}.tscn --resolution 1280x720 2>&1 | grep -i "error\|fps\|build\|   at" | sort | uniq -c | sort -rn | head -14
