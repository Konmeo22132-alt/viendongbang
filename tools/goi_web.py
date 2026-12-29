# goi_web.py web_nothreads_release.zip dist : dung server/web (da co game.pck, sach.pck), nen san, tao dist/Salient-may-chu.tar.gz va ghi ma bam vao ban.json
import sys,zipfile,os,shutil,json,re,hashlib,subprocess,tarfile
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
w=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); mau,out=sys.argv[1:3]; o=w+'/server/web/'; nhanh=os.environ.get('NHANH')
z=zipfile.ZipFile(mau)
for n in ('godot.js','godot.wasm','godot.audio.worklet.js','godot.audio.position.worklet.js'): open(o+n,'wb').write(z.read(n))
shutil.copy(w+'/server/khuon/app.webmanifest',o)
a=Image.open(w+'/project/assets/art_bang.jpg').convert('RGB'); a.resize((1280,int(a.height*1280/a.width))).save(o+'bia.jpg',quality=80); s=min(a.size); c=a.crop(((a.width-s)//2,(a.height-s)//2,(a.width+s)//2,(a.height+s)//2))
for k in (192,512): c.resize((k,k),Image.LANCZOS).save(o+f'icon-{k}.png')
co={n:os.path.getsize(o+n) for n in ('godot.wasm','game.pck')}
h=open(w+'/server/khuon/index.html',encoding='utf8').read(); m='<script src="godot.js">'; assert h.count(m)==1
open(o+'index.html','w',encoding='utf8',newline='\n').write(h.replace(m,'<script>window.CO=%s</script>\n'%json.dumps(co)+m))
JS='''const z=require("zlib"),fs=require("fs"),f=process.argv[1],b=fs.readFileSync(f),C=z.constants;const r=z.brotliCompressSync(b,{params:{[C.BROTLI_PARAM_QUALITY]:process.env.NHANH?2:9,[C.BROTLI_PARAM_LGWIN]:24,[C.BROTLI_PARAM_SIZE_HINT]:b.length}});fs.writeFileSync(f+".br",r);const g=z.gzipSync(b,{level:process.env.NHANH?1:8});fs.writeFileSync(f+".gz",g);console.log(f,(b.length/1e6).toFixed(1),"MB, br",(r.length/1e6).toFixed(1),"gz",(g.length/1e6).toFixed(1))'''
with ThreadPoolExecutor(2) as ex: list(ex.map(lambda f: subprocess.run(['node','-e',JS,f],cwd=o,check=True),['godot.wasm','game.pck','godot.js','index.html']))
if nhanh: print('ban nhanh, khong tao goi may chu'); sys.exit()
ver=re.search(r'const N:="([\d.]+)"',open(w+'/project/scripts/upd.gd',encoding='utf8').read()).group(1)
t=out+'/Salient-may-chu.tar.gz'
with tarfile.open(t,'w:gz',compresslevel=5) as q:
    open(w+'/server/web/../phien-ban','w').write(ver)
    for f in ['phien-ban','may_chu.js','chay.js','cai_dat.sh','HUONG-DAN-VPS.md']+['web/'+x for x in sorted(os.listdir(o))]: q.add(w+'/server/'+f,'salient/'+f)
j=out+'/ban.json'; b=json.load(open(j)) if os.path.exists(j) else {'ver':ver}
if b['ver']!=ver: b={'ver':ver}
b['web_sha256']=hashlib.sha256(open(t,'rb').read()).hexdigest(); json.dump(b,open(j,'w')); print('goi may chu %s: %.1f MB'%(ver,os.path.getsize(t)/1e6))
