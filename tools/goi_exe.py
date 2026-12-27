# goi_exe.py engine.exe game.pck thu_muc_ra: noi engine + goi thanh Salient.exe, tao Salient.zip, Salient.pck va ban.json cho tu cap nhat
import sys,struct,zipfile,os,re,json,hashlib
w=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); eng,pck,out=sys.argv[1:4]
e=open(eng,'rb').read(); p=open(pck,'rb').read(); assert p[:4]==b'GDPC'
e+=b'\0'*(-len(e)%16); p+=b'\0'*(-(len(p)+12)%16); d=out+'/Salient/'; os.makedirs(d,exist_ok=True)
open(d+'Salient.exe','wb').write(e+p+struct.pack('<Q',len(p))+b'GDPC')
open(d+'DOC TRUOC.txt','w',encoding='utf-8-sig',newline='\r\n').write(open(w+'/tools/doc_truoc.txt',encoding='utf8').read())
with zipfile.ZipFile(out+'/Salient.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for f in ('DOC TRUOC.txt','Salient.exe'): z.write(d+f,'Salient/'+f)
ver=re.search(r'const N:="([\d.]+)"',open(w+'/project/scripts/upd.gd',encoding='utf8').read()).group(1)
open(out+'/Salient.pck','wb').write(p)
json.dump({'ver':ver,'eng':'4.8-stable','size':len(p),'sha256':hashlib.sha256(p).hexdigest()},open(out+'/ban.json','w'))
print('ban %s: pck %.1f MB, exe %.1f MB, zip %.1f MB'%((ver,)+tuple(x/1e6 for x in (len(p),os.path.getsize(d+'Salient.exe'),os.path.getsize(out+'/Salient.zip')))))
