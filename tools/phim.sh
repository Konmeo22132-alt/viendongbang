# phim.sh thu "canh1 canh2" : chup nhanh vai khung | phim.sh quay "canh1 ..." : quay 1080p60 ra trailer/raw2/CANH.mkv (cam tieng ra loa, ngoai man hinh)
# ban do cua tung canh nam o MAP trong tools/phim_kich.py
D="$(cd "$(dirname "$0")/.." && pwd)"; cd "$D/tools/testproj"; O="$D/trailer/raw2"; W="$(cygpath -m "$O")"; mkdir -p "$O"; export AUTO=phim SHOTD=${SP:-$W}; G=../godot/Godot_v4.8-stable_win64_console.exe
if [ "$1" != thu ]; then
grep -q movie_writer project.godot || printf '\n[editor]\nmovie_writer/mjpeg_quality=0.96\nmovie_writer/video_quality=0.96\n' >> project.godot
cp project.godot project.bak; trap 'mv -f project.bak project.godot' EXIT; sed -i 's/viewport_width=1280/viewport_width=1920/; s/viewport_height=720/viewport_height=1080/' project.godot; fi
for c in $2; do export SC=$c CF="$(python "$D/tools/phim_kich.py" map $c)"
if [ "$1" = thu ]; then export THU=1 FPS=${FPS:-24} KS=${KS:-.1,.5,.9}
timeout ${T:-60} $G --audio-driver Dummy --path . --position -6000,-6000 --resolution ${R:-960x540} --fixed-fps $FPS 2>&1 | grep -a "SCRIPT ERROR\|Parse\|SHADER\|at: .*res\|SEG" | cut -c1-220 | head -${N:-8}
else export FPS=60; t0=$(date +%s)
timeout ${T:-900} $G --audio-driver Dummy --path . --position -6000,-6000 --resolution 1920x1080 --write-movie "$W/$c.avi" --fixed-fps 60 > "$O/$c.log" 2>&1
set -- "$1" "$2" $(grep -a "^SEG" "$O/$c.log" | head -1); [ -z "$4" ] && { echo "$c HONG"; continue; }
A=$(awk "BEGIN{printf \"%.4f\",$4/60}"); L=$(awk "BEGIN{printf \"%.4f\",$5/60}")
ffmpeg -v error -y -ss $A -i "$W/$c.avi" -t $L -c:v libx264 -crf 12 -preset ultrafast -pix_fmt yuv420p -c:a pcm_s16le "$W/$c.mkv" && rm -f "$O/$c.avi"; echo "$c $5 khung, $(( $(date +%s)-t0 )) giay, $(grep -ac 'SCRIPT ERROR' "$O/$c.log") loi"; fi; done
