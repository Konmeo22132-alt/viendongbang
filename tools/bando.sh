# bando.sh: dung thu 25 ban do khong man hinh (hai luong), in loi duong di, ghep so do vao $SP/bando.png
cd "$(dirname "$0")/testproj"; export SHOTD=${SP:-C:/Users/Admin/AppData/Local/Temp/viendong}
r(){ IDS="$1" timeout ${T:-110} ../godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --path . res://kiem.tscn 2>&1 | grep "^[0-9]\|ERROR\|   at" | cut -c1-700 | head -40; }
A=${1:-0,1,2,3,4,5,6,7,8,9,10,11}; B=${2:-12,13,14,15,16,17,18,19,20,21,22,23,24}
r "$A" > "$SHOTD/bd1" & r "$B" > "$SHOTD/bd2" & wait; cat "$SHOTD/bd1" "$SHOTD/bd2"
python -c "
from PIL import Image,ImageDraw; import os
S=os.environ['SHOTD']; o=Image.new('RGB',(5*330,5*330))
for i in range(25):
    p=f'{S}/map{i:02d}.png'
    if os.path.exists(p): o.paste(Image.open(p),(i%5*330,i//5*330)); ImageDraw.Draw(o).text((i%5*330+4,i//5*330+4),str(i),fill=(255,255,255))
o.save(S+'/bando.png')"
