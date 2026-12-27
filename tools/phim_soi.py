"""phim_soi.py ra canh1 .. : trich khung tu ban quay 1080p de soi. SO=so khung moi canh"""
import sys,os,subprocess
from PIL import Image
S=os.environ['SP']; R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../trailer/raw2/'); D=dict(a1=4.8,a2=4.8,b1=4.8,b2=4.8,b6=4.8,c1=7.2,e1=6,e2=6,e3=7.2,d1=1.8,d2=1.8,d5=1.8,d7=1.8,d8=1.8); n=int(os.environ.get('SO','3')); L=[]
for c in sys.argv[2:]:
    for i in range(n): p=f'{S}/soi.png'; subprocess.run(['ffmpeg','-y','-v','error','-ss',f'{D.get(c,2.4)*(i+.5)/n:.3f}','-i',R+c+'.mkv','-frames:v','1','-vf','scale=960:-1,crop=960:402',p]); L.append(Image.open(p).copy())
a=Image.new('RGB',(960*2,402*((len(L)+1)//2)))
for i,m in enumerate(L): a.paste(m,(i%2*960,i//2*402))
a.save(f'{S}/{sys.argv[1]}.jpg',quality=88)
