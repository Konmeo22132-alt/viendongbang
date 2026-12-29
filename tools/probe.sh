# probe.sh "xay,hao,xe,phao,quan" -> thu tinh nang khong can man hinh (chay song song duoc). HEAD="" de co hinh
cd "$(dirname "$0")/testproj"; export AUTO=${A:-ft} PLAN="$1" SHOTD=${SP:-C:/Users/Admin/AppData/Local/Temp/viendong}
timeout -k 5 ${T:-75} nice -n 5 ../godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --path . 2>&1 | grep -v "^$\|^Godot\|BUG: Unref\|string_name\|leaked\|RID alloc\|at: ~\|at: _free\|instances were" | cut -c1-${C:-330} | uniq -c | head -${N:-50}
