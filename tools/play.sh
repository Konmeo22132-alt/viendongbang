# play.sh kieu(ai|me|inp) "ke hoach": tu danh, chup anh. Khong tieng, cua so ngoai man hinh, khong nhan focus, khong dung chuot that
cd "$(dirname "$0")/testproj"; export SHOTD=C:/Users/Admin/AppData/Local/Temp/claude/s/379820487021/scratchpad AUTO=$1 PLAN="$2"
timeout ${T:-80} ../godot/Godot_v4.8-stable_win64_console.exe --audio-driver Dummy --path . --position -6000,-6000 --resolution 1280x720 $X 2>&1 | grep -v "^$\|^Godot\|^OpenGL\|BUG: Unref\|string_name\|leaked\|RID alloc\|at: ~\|at: _free\|instances were" | cut -c1-420 | sort | uniq -c | sort -rn | head -${N:-16}
