# dong_goi.sh: tao dist/VienDongBang/VienDongBang.exe + zip de gui ban be
D="$(cd "$(dirname "$0")/.." && pwd)"; W="$(cygpath -m "$D")"; G="$D/tools/godot/Godot_v4.8-stable_win64"; O="$D/dist/VienDongBang"; mkdir -p "$O"
bash "$D/tools/check.sh" | tee /dev/stderr | grep -q SACH || { echo "Ma con loi, khong dong goi"; exit 1; }
timeout 50 "${G}_console.exe" --headless --path "$W/project" -s "$W/tools/goi.gd" -- "$W/dist/game.pck" 2>&1 | grep -i "pck\|loi\|error"
python - "$W" <<'P'
import sys,struct,zipfile,os
w=sys.argv[1]; e=open(w+'/tools/godot/Godot_v4.8-stable_win64.exe','rb').read(); p=open(w+'/dist/game.pck','rb').read(); e+=b'\0'*(-len(e)%16); p+=b'\0'*(-(len(p)+12)%16)
o=w+'/dist/VienDongBang/'; open(o+'VienDongBang.exe','wb').write(e+p+struct.pack('<Q',len(p))+b'GDPC')
open(o+'DOC TRUOC.txt','w',encoding='utf-8-sig',newline='\r\n').write(open(w+'/tools/doc_truoc.txt',encoding='utf8').read())
z=zipfile.ZipFile(w+'/dist/VienDongBang.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6)
for f in sorted(os.listdir(o)): z.write(o+f,'VienDongBang/'+f)
z.close(); print('pck %.1f MB, exe %.1f MB, zip %.1f MB'%tuple(x/1e6 for x in (len(p),os.path.getsize(o+'VienDongBang.exe'),os.path.getsize(w+'/dist/VienDongBang.zip'))))
P
rm -f "$D/dist/game.pck"
