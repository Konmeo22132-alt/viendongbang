# rec.sh so_canh : quay mot canh ra trailer/sN.avi (cam tieng ra loa, ngoai man hinh)
cd "$(dirname "$0")/testproj"; mkdir -p ../../trailer/raw; O=../../trailer/raw; export AUTO=trailer SC=$1
grep -q movie_writer project.godot || printf '\n[editor]\nmovie_writer/mjpeg_quality=0.96\nmovie_writer/video_quality=0.96\n' >> project.godot
cp project.godot project.bak; trap 'mv -f project.bak project.godot' EXIT
sed -i 's/viewport_width=1280/viewport_width=1920/; s/viewport_height=720/viewport_height=1080/' project.godot
timeout ${T:-110} ../godot/Godot_v4.8-stable_win64_console.exe --audio-driver Dummy --path . --position -6000,-6000 --resolution ${R:-1920x1080} --write-movie $(cygpath -m $(realpath $O))/s$1.avi --fixed-fps 30 > $O/s$1.log 2>&1
grep -a "recording movie\|SEG\|SCRIPT ERROR\|Parse\|at: .*res\|btr\|cuu\|trong nha" $O/s$1.log | head -12
