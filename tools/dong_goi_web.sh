# dong_goi_web.sh: tao ban web trong server/web va goi dist/VienDongBang-may-chu.zip de dua len VPS
# Can tools/godot/web_nothreads_release.zip (lay tu bo export templates chinh thuc cua Godot 4.8)
D="$(cd "$(dirname "$0")/.." && pwd)"; W="$(cygpath -m "$D")"; G="$D/tools/godot/Godot_v4.8-stable_win64"; Z="$D/tools/godot/web_nothreads_release.zip"; O="$D/server/web"
[ -f "$Z" ] || { echo "Thieu $Z"; exit 1; }
bash "$D/tools/check.sh" | grep -q SACH || { echo "Ma con loi, khong dong goi"; exit 1; }
mkdir -p "$O" "$D/dist"; timeout 50 "${G}_console.exe" --headless --path "$W/project" -s "$W/tools/goi.gd" -- "$W/server/web/game.pck" 2>&1 | grep -i "^pck\|loi"
python -I - "$W" <<'P'
import sys,zipfile,os,shutil,json
from PIL import Image
w=sys.argv[1]; o=w+'/server/web/'
z=zipfile.ZipFile(w+'/tools/godot/web_nothreads_release.zip')
for n in z.namelist():
    if 'service.worker' in n or '/' in n or '..' in n or not n.endswith(('.js','.wasm')): continue
    open(o+n,'wb').write(z.read(n)); print(n,os.path.getsize(o+n)//1024,'KB')
for n in ['index.html','app.webmanifest']: shutil.copy(w+'/server/khuon/'+n,o+n)
a=Image.open(w+'/project/assets/art_bang.jpg').convert('RGB'); a.resize((1280,int(a.height*1280/a.width))).save(o+'bia.jpg',quality=80); s=min(a.size); c=a.crop(((a.width-s)//2,(a.height-s)//2,(a.width+s)//2,(a.height+s)//2))
for k in (192,512): c.resize((k,k),Image.LANCZOS).save(o+f'icon-{k}.png')
h=open(o+'index.html',encoding='utf8').read(); co={n:os.path.getsize(o+n) for n in ['godot.wasm','game.pck']}
open(o+'index.html','w',encoding='utf8',newline='\n').write(h.replace('<script src="godot.js">','<script>window.CO=%s</script>\n<script src="godot.js">'%json.dumps(co)))
P
cd "$O"; for f in godot.wasm game.pck godot.js index.html; do node -e '
const z=require("zlib"),fs=require("fs"),f=process.argv[1],b=fs.readFileSync(f);const r=z.brotliCompressSync(b,{params:{[z.constants.BROTLI_PARAM_QUALITY]:process.env.NHANH?2:9,[z.constants.BROTLI_PARAM_LGWIN]:24,[z.constants.BROTLI_PARAM_SIZE_HINT]:b.length}});fs.writeFileSync(f+".br",r);const g=z.gzipSync(b,{level:8});fs.writeFileSync(f+".gz",g);console.log(f,(b.length/1e6).toFixed(1),"MB, br",(r.length/1e6).toFixed(1),"gz",(g.length/1e6).toFixed(1))' $f & done; wait
[ -n "$NHANH" ] && { echo 'ban nhanh, khong tao goi may chu'; exit 0; }
python -I - "$W" <<'P'
import sys,zipfile,os
w=sys.argv[1]; z=zipfile.ZipFile(w+'/dist/VienDongBang-may-chu.zip','w',zipfile.ZIP_STORED)
for f in ['may_chu.js','thu.js','cai_dat.sh','HUONG-DAN-VPS.md']+['web/'+x for x in sorted(os.listdir(w+'/server/web'))]: z.write(w+'/server/'+f,'viendongbang/'+f)
z.close(); print('goi may chu %.1f MB'%(os.path.getsize(w+'/dist/VienDongBang-may-chu.zip')/1e6))
P
